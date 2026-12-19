import 'dart:convert';
import 'dart:io';

String _normalize(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r'\(.*?\)|\[.*?\]'), '') // enlève (Remastered), (From ...)
      .replaceAll(RegExp(r'\s*-\s*(remaster|radio edit|version|edit).*$'), '')
      .replaceAll(RegExp(r'\s+(feat|ft)\..*$'), '')
      .replaceAll(RegExp(r'[^a-z0-9àâäéèêëïîôöùûüç]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

Future<void> main() async {
  // [requête Deezer, label affiché, thème, limite max]
  final searches = <List<dynamic>>[
    // --- MUSIQUE (FR + classiques) ---
    ['top france hits', 'Hit France', 'Musique', 100],
    ['chanson francaise culte', 'Classique FR', 'Musique', 100],
    ['variete francaise', 'Variété FR', 'Musique', 100],
    ['rap francais classique', 'Rap Français', 'Musique', 100],
    ['rap francais', 'Rap Français', 'Musique', 100],
    ['rock francais', 'Rock Français', 'Musique', 40],
    ['pop francaise', 'Pop Française', 'Musique', 40],
    ['electro francaise', 'Electro Française', 'Musique', 40],
    ['annees 80 france', 'Années 80', 'Musique', 100],
    ['annees 90 france', 'Années 90', 'Musique', 100],
    ['annees 2000 france', 'Années 2000', 'Musique', 100],
    ['soiree camping mariage', 'Ambiance Soirée', 'Musique', 40],
    ['tubes ete', 'Tubes de l’été', 'Musique', 100],

    // --- SÉRIES & ANIMÉS ---
    ['generique serie tv culte', 'Série TV', 'Séries', 100],
    ['generique serie francaise', 'Série FR', 'Séries', 100],
    ['generique dessin anime 90', 'Dessin Animé', 'Séries', 50],
    ['generique dessin anime 2000', 'Dessin Animé', 'Séries', 50],
    ['generique anime francais', 'Animé', 'Séries', 50],
    ['anime opening culte', 'Animé', 'Séries', 40],

    // --- DISNEY ---
    ['disney francais classique', 'Disney FR', 'Disney', 60],
    ['chansons disney francais', 'Disney FR', 'Disney', 60],
    ['generique disney francais', 'Générique Disney', 'Disney', 100],
    ['generique dessin anime disney', 'Générique Disney', 'Disney', 100],
    ['disney channel generique francais', 'Disney Channel', 'Disney', 40],
    ['pixar francais', 'Disney / Pixar', 'Disney', 40],
    ['princesses disney francais', 'Disney FR', 'Disney', 40],

    // --- FILMS ---
    ['musique de film culte', 'Cinéma', 'Films', 100],
    ['bande originale film francais', 'Cinéma FR', 'Films', 50],
    ['hans zimmer', 'Cinéma', 'Films', 40],
    ['john williams', 'Cinéma', 'Films', 40],

    // --- AUTRES CATÉGORIES (plus de résultats pour éviter les 0) ---
    ['musique jeu video culte', 'Jeux Vidéo', 'Jeux Vidéo', 100],
    ['nintendo theme', 'Jeux Vidéo', 'Jeux Vidéo', 100],
    ['video game soundtrack', 'Jeux Vidéo', 'Jeux Vidéo', 40],
    ['musique de pub culte', 'Pubs Cultes', 'Pubs', 100],
    ['musique pub', 'Pubs Cultes', 'Pubs', 100],
    ['chanson de noel francais', 'Noël', 'Noël', 50],
  ];

  const bannedWords = [
    'karaoke', 'karaoké', 'instrumental', 'tribute', 'cover',
    'piano version', 'lullaby', 'berceuse', 'music box', '8-bit',
    'english version', 'remix', 'slowed', 'sped up', 'nightcore',
  ];

  final client = HttpClient();
  // On stocke d'abord par thème pour équilibrer les difficultés PAR CATÉGORIE
  final byTheme = <String, List<Map<String, dynamic>>>{};
  final seen = <String>{};

  for (final s in searches) {
    final query = s[0] as String;
    final label = s[1] as String;
    final theme = s[2] as String;
    final targetLimit = s[3] as int;

    byTheme.putIfAbsent(theme, () => []);
    var added = 0;
    var index = 0;

    try {
      while (added < targetLimit) {
        final uri = Uri.parse(
          'https://api.deezer.com/search?q=${Uri.encodeComponent(query)}&limit=100&index=$index',
        );

        final request = await client.getUrl(uri);
        final response = await request.close().timeout(const Duration(seconds: 10));
        final body = await response.transform(utf8.decoder).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final results = (data['data'] as List<dynamic>?) ?? [];

        if (results.isEmpty) break;

        for (final item in results) {
          if (added >= targetLimit) break;

          final t = item as Map<String, dynamic>;
          final preview = t['preview'] as String?;
          final rawTitle = ((t['title'] as String?) ?? '').trim();
          final artistObj = t['artist'] as Map<String, dynamic>?;
          final artistName = ((artistObj?['name'] as String?) ?? '').trim();
          final albumObj = t['album'] as Map<String, dynamic>?;
          final albumTitle = ((albumObj?['title'] as String?) ?? '').trim();

          if (preview == null || preview.isEmpty || rawTitle.isEmpty) continue;

          final lowerTitle = rawTitle.toLowerCase();
          final lowerArtist = artistName.toLowerCase();
          if (bannedWords.any((w) => lowerTitle.contains(w) || lowerArtist.contains(w))) {
            continue;
          }

          // Anti-doublon renforcé (ignore remaster, feat, parenthèses)
          final normTitle = _normalize(rawTitle);
          final normArtist = _normalize(artistName);
          final key = '$normTitle::$normArtist';
          if (normTitle.isEmpty || seen.contains(key)) continue;

          // Seuil minimum souple pour Jeux Vidéo / Pubs afin de ne plus avoir 0
          final rank = (t['rank'] as int?) ?? 0;
          final minRank = (theme == 'Jeux Vidéo' || theme == 'Pubs') ? 50000 : 120000;
          if (rank < minRank) continue;

          final String displayTitle = rawTitle;
          final String displayArtist;
          if ((theme == 'Disney' || theme == 'Séries' || theme == 'Films') &&
              albumTitle.isNotEmpty &&
              !albumTitle.toLowerCase().contains('compilation') &&
              !albumTitle.toLowerCase().contains('best of')) {
            displayArtist = '$artistName • $albumTitle';
          } else {
            displayArtist = artistName;
          }

          seen.add(key);
          byTheme[theme]!.add({
            'theme': theme,
            'label': label,
            'title': displayTitle,
            'artist': displayArtist,
            'query': '$artistName $rawTitle',
            '_rank': rank, // temporaire pour trier
          });
          added++;
        }

        if (data['next'] == null) break;
        index += results.length;
        await Future.delayed(const Duration(milliseconds: 200));
      }

      print('OK  [$theme] "$query" -> +$added titres');
    } catch (e) {
      print('ERR [$theme] "$query": $e');
    }
    await Future.delayed(const Duration(milliseconds: 300));
  }

  client.close();

  // Attribution équilibrée des difficultés PAR THÈME (35% Facile / 35% Moyen / 30% Difficile)
  final output = <Map<String, dynamic>>[];
  var countFacile = 0;
  var countMoyen = 0;
  var countDifficile = 0;

  byTheme.forEach((theme, tracks) {
    // Plus gros rank en premier (les plus connues de la catégorie)
    tracks.sort((a, b) => (b['_rank'] as int).compareTo(a['_rank'] as int));

    final total = tracks.length;
    final facileEnd = (total * 0.35).ceil();
    final moyenEnd = (total * 0.70).ceil();

    var f = 0, m = 0, d = 0;
    for (var i = 0; i < total; i++) {
      final track = tracks[i];
      track.remove('_rank');
      if (i < facileEnd) {
        track['difficulty'] = 'Facile';
        f++;
        countFacile++;
      } else if (i < moyenEnd) {
        track['difficulty'] = 'Moyen';
        m++;
        countMoyen++;
      } else {
        track['difficulty'] = 'Difficile';
        d++;
        countDifficile++;
      }
      output.add(track);
    }

    print('Catégorie [$theme] ($total titres) -> Facile: $f | Moyen: $m | Difficile: $d');
  });

  final file = File('assets/data/blind_test.json');
  await file.parent.create(recursive: true);
  await file.writeAsString(
    const JsonEncoder.withIndent('  ').convert(output),
    encoding: utf8,
  );

  print('\nTerminé : ${output.length} musiques UNIQUES enregistrées dans assets/data/blind_test.json');
  print('TOTAL -> Facile: $countFacile | Moyen: $countMoyen | Difficile: $countDifficile');
}