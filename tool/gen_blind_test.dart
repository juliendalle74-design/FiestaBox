import 'dart:convert';
import 'dart:io';

String _normalize(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r'\(.*?\)|\[.*?\]'), '')
      .replaceAll(RegExp(r'\s*-\s*(remaster|radio edit|version|edit).*$'), '')
      .replaceAll(RegExp(r'\s+(feat|ft)\..*$'), '')
      .replaceAll(RegExp(r'[^a-z0-9àâäéèêëïîôöùûüç]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

Future<Map<String, dynamic>?> _getJson(HttpClient client, Uri uri) async {
  for (int attempt = 0; attempt < 3; attempt++) {
    try {
      final request = await client.getUrl(uri);
      final response =
          await request.close().timeout(const Duration(seconds: 10));
      final body = await response.transform(utf8.decoder).join();
      final data = jsonDecode(body) as Map<String, dynamic>;

      if (data.containsKey('error')) {
        await Future.delayed(Duration(milliseconds: 1200 * (attempt + 1)));
        continue;
      }
      return data;
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 800));
    }
  }
  return null;
}

Future<void> main(List<String> args) async {
  // Passe --reset si tu veux tout écraser un jour
  final bool resetMode = args.contains('--reset');

  final filters = args
      .where((a) => !a.startsWith('--'))
      .map((a) => a.toLowerCase().trim())
      .where((a) => a.isNotEmpty)
      .toList();

  const int maxPerArtist = 15;
  const int targetPerOtherTheme = 500;

  const themeFiles = <String, String>{
    'Musique': 'musique.json',
    'Séries': 'series.json',
    'Disney': 'disney.json',
    'Films': 'films.json',
    'Jeux Vidéo': 'jeux_video.json',
    'Pubs': 'pubs.json',
  };

  final searches = <List<String>>[
    // --- HIT FRANCE / VARIÉTÉ / CLASSIQUES FR ---
    ['Stromae', 'Hit France', 'Musique'],
    ['Angèle', 'Hit France', 'Musique'],
    ['Aya Nakamura', 'Hit France', 'Musique'],
    ['Gims', 'Hit France', 'Musique'],
    ['Dadju', 'Hit France', 'Musique'],
    ['Vianney', 'Hit France', 'Musique'],
    ['Louane', 'Hit France', 'Musique'],
    ['Kendji Girac', 'Hit France', 'Musique'],
    ['Vitaa', 'Hit France', 'Musique'],
    ['Slimane', 'Hit France', 'Musique'],
    ['Clara Luciani', 'Hit France', 'Musique'],
    ['Juliette Armanet', 'Hit France', 'Musique'],
    ['Pierre Garnier', 'Hit France', 'Musique'],
    ['Santa', 'Hit France', 'Musique'],

    ['Jean-Jacques Goldman', 'Classique FR', 'Musique'],
    ['Johnny Hallyday', 'Classique FR', 'Musique'],
    ['Céline Dion', 'Classique FR', 'Musique'],
    ['Mylène Farmer', 'Classique FR', 'Musique'],
    ['Daniel Balavoine', 'Classique FR', 'Musique'],
    ['France Gall', 'Classique FR', 'Musique'],
    ['Michel Berger', 'Classique FR', 'Musique'],
    ['Renaud', 'Classique FR', 'Musique'],
    ['Francis Cabrel', 'Classique FR', 'Musique'],
    ['Charles Aznavour', 'Classique FR', 'Musique'],
    ['Jacques Brel', 'Classique FR', 'Musique'],
    ['Édith Piaf', 'Classique FR', 'Musique'],
    ['Claude François', 'Classique FR', 'Musique'],
    ['Joe Dassin', 'Classique FR', 'Musique'],
    ['Michel Sardou', 'Classique FR', 'Musique'],
    ['Patrick Bruel', 'Classique FR', 'Musique'],
    ['Florent Pagny', 'Classique FR', 'Musique'],
    ['Calogero', 'Classique FR', 'Musique'],
    ['Zazie', 'Classique FR', 'Musique'],

    // --- RAP FR ---
    ['IAM', 'Rap FR', 'Musique'],
    ['NTM', 'Rap FR', 'Musique'],
    ['MC Solaar', 'Rap FR', 'Musique'],
    ['Booba', 'Rap FR', 'Musique'],
    ['Rohff', 'Rap FR', 'Musique'],
    ['Fonky Family', 'Rap FR', 'Musique'],
    ['113', 'Rap FR', 'Musique'],
    ['Sniper', 'Rap FR', 'Musique'],
    ['Psy 4 de la Rime', 'Rap FR', 'Musique'],
    ["Diam's", 'Rap FR', 'Musique'],
    ['Kery James', 'Rap FR', 'Musique'],
    ['Sinik', 'Rap FR', 'Musique'],
    ['Sefyu', 'Rap FR', 'Musique'],
    ['La Fouine', 'Rap FR', 'Musique'],
    ["Sexion d'Assaut", 'Rap FR', 'Musique'],
    ['Black M', 'Rap FR', 'Musique'],
    ['Soprano', 'Rap FR', 'Musique'],
    ['Alonzo', 'Rap FR', 'Musique'],
    ['Orelsan', 'Rap FR', 'Musique'],
    ['Nekfeu', 'Rap FR', 'Musique'],
    ['Bigflo & Oli', 'Rap FR', 'Musique'],
    ['PNL', 'Rap FR', 'Musique'],
    ['Jul', 'Rap FR', 'Musique'],
    ['Ninho', 'Rap FR', 'Musique'],
    ['SCH', 'Rap FR', 'Musique'],
    ['PLK', 'Rap FR', 'Musique'],
    ['Werenoi', 'Rap FR', 'Musique'],
    ['SDM', 'Rap FR', 'Musique'],
    ['Maes', 'Rap FR', 'Musique'],
    ['Damso', 'Rap FR', 'Musique'],
    ['Gazo', 'Rap FR', 'Musique'],
    ['Tiakola', 'Rap FR', 'Musique'],
    ['Hamza', 'Rap FR', 'Musique'],
    ['Niska', 'Rap FR', 'Musique'],
    ['Kaaris', 'Rap FR', 'Musique'],
    ['Lacrim', 'Rap FR', 'Musique'],
    ['Gradur', 'Rap FR', 'Musique'],
    ['Koba LaD', 'Rap FR', 'Musique'],
    ['Vald', 'Rap FR', 'Musique'],
    ['Lomepal', 'Rap FR', 'Musique'],
    ['Vegedream', 'Rap FR', 'Musique'],
    ['13 Organisé', 'Rap FR', 'Musique'],

    // --- NOUVELLE ÉCOLE ---
    ['Fresh laPeufra', 'Rap FR', 'Musique'],
    ['Leys', 'Rap FR', 'Musique'],
    ['Yuz Boy', 'Rap FR', 'Musique'],
    ['Coelho', 'Rap FR', 'Musique'],
    ['Dau', 'Rap FR', 'Musique'],
    ["Youssef Swatt's", 'Rap FR', 'Musique'],
    ['Dadi', 'Rap FR', 'Musique'],
    ['Jyeuhair', 'Rap FR', 'Musique'],
    ['AMK', 'Rap FR', 'Musique'],
    ['Shayne', 'Rap FR', 'Musique'],
    ['2L', 'Rap FR', 'Musique'],
    ['TRZ', 'Rap FR', 'Musique'],
    ['Typhee', 'Rap FR', 'Musique'],
    ['Nayte', 'Rap FR', 'Musique'],
    ['Mischa', 'Rap FR', 'Musique'],
    ['Shay', 'Rap FR', 'Musique'],
    ['Theodora', 'Rap FR', 'Musique'],

    // --- RAP US ---
    ['Eminem', 'Rap US', 'Musique'],
    ['50 Cent', 'Rap US', 'Musique'],
    ['Dr. Dre', 'Rap US', 'Musique'],
    ['Snoop Dogg', 'Rap US', 'Musique'],
    ['Kanye West', 'Rap US', 'Musique'],
    ['Drake', 'Rap US', 'Musique'],
    ['Travis Scott', 'Rap US', 'Musique'],
    ['2Pac', 'Rap US', 'Musique'],
    ['The Notorious B.I.G.', 'Rap US', 'Musique'],
    ['Jay-Z', 'Rap US', 'Musique'],
    ['Kendrick Lamar', 'Rap US', 'Musique'],
    ['Lil Wayne', 'Rap US', 'Musique'],

    // --- POP INTERNATIONALE ---
    ['Michael Jackson', 'Pop', 'Musique'],
    ['Madonna', 'Pop', 'Musique'],
    ['Britney Spears', 'Pop', 'Musique'],
    ['Rihanna', 'Pop', 'Musique'],
    ['Beyoncé', 'Pop', 'Musique'],
    ['Lady Gaga', 'Pop', 'Musique'],
    ['Katy Perry', 'Pop', 'Musique'],
    ['Taylor Swift', 'Pop', 'Musique'],
    ['Bruno Mars', 'Pop', 'Musique'],
    ['The Weeknd', 'Pop', 'Musique'],
    ['Dua Lipa', 'Pop', 'Musique'],
    ['Ed Sheeran', 'Pop', 'Musique'],
    ['Coldplay', 'Pop', 'Musique'],
    ['Justin Timberlake', 'Pop', 'Musique'],
    ['Shakira', 'Pop', 'Musique'],
    ['Adele', 'Pop', 'Musique'],
    ['Maroon 5', 'Pop', 'Musique'],
    ['Black Eyed Peas', 'Pop', 'Musique'],

    // --- ROCK ---
    ['Queen', 'Rock', 'Musique'],
    ['AC/DC', 'Rock', 'Musique'],
    ['Nirvana', 'Rock', 'Musique'],
    ['The Rolling Stones', 'Rock', 'Musique'],
    ['The Beatles', 'Rock', 'Musique'],
    ['Indochine', 'Rock', 'Musique'],
    ['Téléphone', 'Rock', 'Musique'],
    ['Noir Désir', 'Rock', 'Musique'],
    ['Kyo', 'Rock', 'Musique'],
    ['Louise Attaque', 'Rock', 'Musique'],

    // --- FUNK / DISCO ---
    ['Earth, Wind & Fire', 'Funk', 'Musique'],
    ['ABBA', 'Funk', 'Musique'],
    ['Bee Gees', 'Funk', 'Musique'],
    ['Boney M.', 'Funk', 'Musique'],
    ['Kool & The Gang', 'Funk', 'Musique'],
    ['Chic', 'Funk', 'Musique'],
    ['Donna Summer', 'Funk', 'Musique'],
    ['Gloria Gaynor', 'Funk', 'Musique'],
    ['Village People', 'Funk', 'Musique'],
    ['Daft Punk', 'Funk', 'Musique'],
    ['Jamiroquai', 'Funk', 'Musique'],
    ['Imagination', 'Funk', 'Musique'],

    // --- ANNÉES 80 / 90 / 2000 / AMBIANCE ---
    ['Émile & Images', 'Années 80', 'Musique'],
    ['Début de Soirée', 'Années 80', 'Musique'],
    ['Jean-Luc Lahaye', 'Années 80', 'Musique'],
    ['Partenaire Particulier', 'Années 80', 'Musique'],
    ['Desireless', 'Années 80', 'Musique'],
    ['Images', 'Années 80', 'Musique'],
    ['Niagara', 'Années 80', 'Musique'],
    ['Les Rita Mitsouko', 'Années 80', 'Musique'],
    ['Tears for Fears', 'Années 80', 'Musique'],
    ['a-ha', 'Années 80', 'Musique'],
    ['Cyndi Lauper', 'Années 80', 'Musique'],
    ['Wham!', 'Années 80', 'Musique'],

    ['Gala', 'Années 90', 'Musique'],
    ['Haddaway', 'Années 90', 'Musique'],
    ['Eiffel 65', 'Années 90', 'Musique'],
    ['Spice Girls', 'Années 90', 'Musique'],
    ['Backstreet Boys', 'Années 90', 'Musique'],
    ['Larusso', 'Années 90', 'Musique'],
    ['Manau', 'Années 90', 'Musique'],
    ['Alliance Ethnik', 'Années 90', 'Musique'],
    ['Zebda', 'Années 90', 'Musique'],
    ['Corona', 'Années 90', 'Musique'],

    ['Tragédie', 'Années 2000', 'Musique'],
    ['Alizée', 'Années 2000', 'Musique'],
    ['Lorie', 'Années 2000', 'Musique'],
    ["Shy'm", 'Années 2000', 'Musique'],
    ['M. Pokora', 'Années 2000', 'Musique'],
    ['Fatal Bazooka', 'Années 2000', 'Musique'],
    ['Cascada', 'Années 2000', 'Musique'],
    ['Sean Paul', 'Années 2000', 'Musique'],
    ['Willy Denzey', 'Années 2000', 'Musique'],
    ['Nâdiya', 'Années 2000', 'Musique'],
    ['Christophe Maé', 'Années 2000', 'Musique'],

    ['Patrick Sébastien', 'Ambiance Soirée', 'Musique'],
    ['Magic System', 'Ambiance Soirée', 'Musique'],
    ['Collectif Métissé', 'Ambiance Soirée', 'Musique'],
    ['Francky Vincent', 'Ambiance Soirée', 'Musique'],
    ["Keen'V", 'Ambiance Soirée', 'Musique'],

    // --- SÉRIES & ANIMÉS ---
    ['generique serie tv culte', 'Série TV', 'Séries'],
    ['tv theme song', 'Série TV', 'Séries'],
    ['generique serie francaise', 'Série FR', 'Séries'],
    ['generique dessin anime 90', 'Dessin Animé', 'Séries'],
    ['generique dessin anime 2000', 'Dessin Animé', 'Séries'],
    ['generique dessin anime 80', 'Dessin Animé', 'Séries'],
    ['generique anime francais', 'Animé', 'Séries'],
    ['anime opening', 'Animé', 'Séries'],
    ['series netflix soundtrack', 'Série TV', 'Séries'],

    // --- DISNEY ---
    ['disney francais classique', 'Disney FR', 'Disney'],
    ['chansons disney francais', 'Disney FR', 'Disney'],
    ['generique disney francais', 'Générique Disney', 'Disney'],
    ['disney channel generique francais', 'Disney Channel', 'Disney'],
    ['pixar francais', 'Disney / Pixar', 'Disney'],
    ['princesses disney francais', 'Disney FR', 'Disney'],

    // --- FILMS ---
    ['musique de film culte', 'Cinéma', 'Films'],
    ['generique film culte', 'Cinéma', 'Films'],
    ['bande originale film francais', 'Cinéma FR', 'Films'],
    ['movie theme song', 'Cinéma', 'Films'],
    ['soundtrack film culte', 'Cinéma', 'Films'],
    ['bo film', 'Cinéma', 'Films'],

    // --- JEUX VIDÉO ---
    ['musique jeu video culte', 'Jeux Vidéo', 'Jeux Vidéo'],
    ['nintendo theme', 'Jeux Vidéo', 'Jeux Vidéo'],
    ['video game soundtrack', 'Jeux Vidéo', 'Jeux Vidéo'],
    ['pokemon theme', 'Jeux Vidéo', 'Jeux Vidéo'],
    ['zelda theme', 'Jeux Vidéo', 'Jeux Vidéo'],
    ['mario theme', 'Jeux Vidéo', 'Jeux Vidéo'],
    ['playstation soundtrack', 'Jeux Vidéo', 'Jeux Vidéo'],

    // --- PUBS ---
    ['musique de pub', 'Pubs Cultes', 'Pubs'],
    ['musique pub tv', 'Pubs Cultes', 'Pubs'],
    ['pub tv hits', 'Pubs Cultes', 'Pubs'],
    ['publicite tv', 'Pubs Cultes', 'Pubs'],
    ['commercial music', 'Pubs Cultes', 'Pubs'],
    ['ad music hits', 'Pubs Cultes', 'Pubs'],
    ['musique spot pub', 'Pubs Cultes', 'Pubs'],
  ];

  const bannedWords = [
    'karaoke', 'karaoké', 'tribute', 'cover',
    'piano version', 'lullaby', 'berceuse', 'music box', '8-bit',
    'english version', 'slowed', 'sped up', 'nightcore',
    'christmas', 'noël', 'noel', 'xmas', 'santa claus', 'santa baby',
    'parodie', 'lullabeats', 'piano rendition', 'cours de langue',
    'méditation', 'meditation', 'gtavi', 'made famous', 'in the style of',
  ];

  final outputDir = Directory('assets/data/blind_test');
  await outputDir.create(recursive: true);

  final byTheme = <String, List>{};
  final addedByTheme = <String, int>{};
  final seen = <String>{};

  for (final entry in themeFiles.entries) {
    byTheme[entry.key] = [];
    addedByTheme[entry.key] = 0;
  }

  // 1. CHARGEMENT DES FICHIERS EXISTANTS (sans écraser, sauf si --reset)
  if (resetMode) {
    print('🧹 MODE RESET : on écrase tous les anciens fichiers JSON.\n');
  } else {
    print('📂 Chargement des JSON existants (mode ajout sans doublon)...');
    for (final entry in themeFiles.entries) {
      final theme = entry.key;
      final file = File('${outputDir.path}/${entry.value}');
      if (file.existsSync()) {
        try {
          final decoded = jsonDecode(await file.readAsString(encoding: utf8));
          if (decoded is List) {
            for (final item in decoded) {
              if (item is Map) {
                final map = Map<String, dynamic>.from(item);
                final title = (map['title'] ?? '').toString();
                final artistRaw =
                    (map['artist'] ?? '').toString().split(' • ').first;
                final key = '${_normalize(title)}::${_normalize(artistRaw)}';
                if (title.isNotEmpty && seen.add(key)) {
                  byTheme[theme]!.add(map);
                }
              }
            }
          }
          print('   • $theme : ${byTheme[theme]!.length} titres existants conservés');
        } catch (e) {
          print('   ⚠️ Erreur lecture ${file.path} : $e');
        }
      }
    }
    print('');
  }

  if (filters.isNotEmpty) {
    print('🎯 Filtre actif : ${filters.join(', ')}\n');
  }
  print('🚀 Musique : Ajout jusqu\'à $maxPerArtist nouveaux/existants par artiste');
  print('🚀 Séries / Disney / Films / Jeux Vidéo / Pubs : jusqu\'à $targetPerOtherTheme titres chacun\n');

  final client = HttpClient();

  for (final s in searches) {
    final query = s[0];
    final label = s[1];
    final theme = s[2];

    if (filters.isNotEmpty) {
      final matchesFilter = filters.any(
        (f) => label.toLowerCase().contains(f) || theme.toLowerCase().contains(f),
      );
      if (!matchesFilter) continue;
    }

    if (theme != 'Musique' && byTheme[theme]!.length >= targetPerOtherTheme) {
      continue;
    }

    var addedForQuery = 0;

    if (theme == 'Musique') {
      final artistUri = Uri.parse(
        'https://api.deezer.com/search/artist?q=${Uri.encodeComponent(query)}&limit=1',
      );
      final artistData = await _getJson(client, artistUri);
      final artistList = (artistData?['data'] as List<dynamic>?) ?? [];
      if (artistList.isEmpty) {
        print('⚠️  [$theme - $label] "$query" introuvable');
        continue;
      }

      final artistObj = artistList.first as Map<String, dynamic>;
      final artistId = artistObj['id'];
      final artistName = ((artistObj['name'] as String?) ?? query).trim();

      final topUri = Uri.parse(
        'https://api.deezer.com/artist/$artistId/top?limit=50',
      );
      final topData = await _getJson(client, topUri);
      final results = (topData?['data'] as List<dynamic>?) ?? [];

      for (final item in results) {
        if (addedForQuery >= maxPerArtist) break;
        final t = item as Map<String, dynamic>;
        final preview = t['preview'] as String?;
        final rawTitle = ((t['title'] as String?) ?? '').trim();
        if (preview == null || preview.isEmpty || rawTitle.isEmpty) continue;

        final lowerTitle = rawTitle.toLowerCase();
        final lowerArtist = artistName.toLowerCase();
        if (bannedWords.any((w) =>
            lowerTitle.contains(w) || lowerArtist.contains(w))) {
          continue;
        }

        final key = '${_normalize(rawTitle)}::${_normalize(artistName)}';
        if (!seen.add(key)) continue;

        byTheme[theme]!.add({
          'theme': theme,
          'label': label,
          'title': rawTitle,
          'artist': artistName,
          'query': '$artistName $rawTitle',
          'rank': (t['rank'] as int?) ?? 0,
        });
        addedForQuery++;
        addedByTheme[theme] = (addedByTheme[theme] ?? 0) + 1;
      }

      if (addedForQuery > 0) {
        print('OK  [$theme - $label] "$artistName" -> +$addedForQuery nouveaux titres');
      }
      await Future.delayed(const Duration(milliseconds: 220));
    } else {
      var index = 0;
      while (byTheme[theme]!.length < targetPerOtherTheme) {
        final uri = Uri.parse(
          'https://api.deezer.com/search?q=${Uri.encodeComponent(query)}&limit=100&index=$index',
        );
        final data = await _getJson(client, uri);
        final results = (data?['data'] as List<dynamic>?) ?? [];
        if (results.isEmpty) break;

        for (final item in results) {
          if (byTheme[theme]!.length >= targetPerOtherTheme) break;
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
          if (bannedWords.any((w) =>
              lowerTitle.contains(w) || lowerArtist.contains(w))) {
            continue;
          }

          final key = '${_normalize(rawTitle)}::${_normalize(artistName)}';
          if (!seen.add(key)) continue;

          final displayArtist =
              (theme == 'Disney' || theme == 'Séries' || theme == 'Films') &&
                      albumTitle.isNotEmpty
                  ? '$artistName • $albumTitle'
                  : artistName;

          byTheme[theme]!.add({
            'theme': theme,
            'label': label,
            'title': rawTitle,
            'artist': displayArtist,
            'query': '$artistName $rawTitle',
            'rank': (t['rank'] as int?) ?? 0,
          });
          addedForQuery++;
          addedByTheme[theme] = (addedByTheme[theme] ?? 0) + 1;
        }

        if (data?['next'] == null) break;
        index += results.length;
        await Future.delayed(const Duration(milliseconds: 220));
      }

      if (addedForQuery > 0) {
        print('OK  [$theme - $label] "$query" -> +$addedForQuery nouveaux titres');
      }
    }
  }

  client.close();

  print('\n💾 Sauvegarde des fichiers...');
  const encoder = JsonEncoder.withIndent('  ');
  int totalAdded = 0;
  int totalAll = 0;

  for (final entry in byTheme.entries) {
    final theme = entry.key;
    final tracks = entry.value;

    tracks.sort(
      (a, b) => ((b['rank'] as int?) ?? 0).compareTo((a['rank'] as int?) ?? 0),
    );

    final int total = tracks.length;
    final int facileEnd = (total * 0.35).ceil();
    final int moyenEnd = (total * 0.70).ceil();

    for (var i = 0; i < total; i++) {
      if (i < facileEnd) {
        tracks[i]['difficulty'] = 'Facile';
      } else if (i < moyenEnd) {
        tracks[i]['difficulty'] = 'Moyen';
      } else {
        tracks[i]['difficulty'] = 'Difficile';
      }
    }

    final fileName = themeFiles[theme]!;
    final file = File('${outputDir.path}/$fileName');
    await file.writeAsString(encoder.convert(tracks), encoding: utf8);

    final int added = addedByTheme[theme] ?? 0;
    totalAdded += added;
    totalAll += total;
    print('• $theme : +$added ajoutés (Total : $total) -> ${file.path}');
  }

  print('\n✅ Terminé ! +$totalAdded nouveaux titres ajoutés sans doublon (Total global : $totalAll).');
}