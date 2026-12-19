import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  // [requête de recherche Deezer, label affiché, thème, limite max]
  final searches = <List<dynamic>>[
    ['top france', 'Hit France', 'Musique', 100],
    ['rap francais', 'Rap Français', 'Musique', 100],
    ['rock francais', 'Rock Français', 'Musique', 100],
    ['pop francais', 'Pop Française', 'Musique', 100],
    ['electro francais', 'Electro Française', 'Musique', 100],
    ['musique electronique', 'Electro FR', 'Musique', 100],
    ['musique pop', 'Pop FR', 'Musique', 100],
    ['musique rap', 'Rap FR', 'Musique', 100],
    ['musique rock', 'Rock FR', 'Musique', 100],
    ['musique indie', 'Indie FR', 'Musique', 100],
    ['musique electro', 'Electro FR', 'Musique', 100],
    ['musique hip hop', 'Hip Hop FR', 'Musique', 100],
    ['musique dance', 'Dance FR', 'Musique', 100],
    ['musique pop rock', 'Pop Rock FR', 'Musique', 100],
    ['musique alternative', 'Alternative FR', 'Musique', 100],
    ['musique rap francais', 'Rap Français', 'Musique', 100],
    ['musique rock francais', 'Rock Français', 'Musique', 100],
    ['musique pop francaise', 'Pop Française', 'Musique', 100],
    ['musique electro francaise', 'Electro Française', 'Musique', 100],
    ['musique hip hop francaise', 'Hip Hop Française', 'Musique', 100],
    ['musique dance francaise', 'Dance Française', 'Musique', 100],
    ['musique pop rock francaise', 'Pop Rock Française', 'Musique', 100],
    ['musique alternative francaise', 'Alternative Française', 'Musique', 100],
    ['musique classique', 'Classique FR', 'Musique', 100],
    ['musique jazz', 'Jazz FR', 'Musique', 100],
    ['musique blues', 'Blues FR', 'Musique', 100],
    ['musique reggae', 'Reggae FR', 'Musique', 100],
    ['musique metal', 'Metal FR', 'Musique', 100],
    ['musique folk', 'Folk FR', 'Musique', 100],
    ['musique soul', 'Soul FR', 'Musique', 100],
    ['musique funk', 'Funk FR', 'Musique', 100],
    ['musique disco', 'Disco FR', 'Musique', 100],
    ['musique rnb', 'R&B FR', 'Musique', 100],
    ['chanson francaise', 'Classique FR', 'Musique', 100],
    ['annees 80', 'Années 80', 'Musique', 100],
    ['annees 90', 'Années 90', 'Musique', 100],
    ['annees 2000', 'Années 2000', 'Musique', 100],
    ['soiree club', 'Ambiance Soirée', 'Musique', 100],

    // --- SÉRIES & ANIMÉS ---
    ['generique serie tv', 'Série TV', 'Séries', 100],
    ['anime opening', 'Animé', 'Séries', 100],
    ['tv series theme', 'Série TV', 'Séries', 100],
    ['netflix soundtrack', 'Série Netflix', 'Séries', 100],
    ['generique dessin anime', 'Dessin Animé', 'Séries', 100],
    ['anime ending', 'Animé', 'Séries', 100],

    // --- DISNEY ---
    ['disney francais', 'Disney FR', 'Disney', 100],
    ['disney hits', 'Disney', 'Disney', 100],
    ['pixar soundtrack', 'Disney / Pixar', 'Disney', 100],
    ['chansons dessin anime', 'Disney / Animé', 'Disney', 100],
    ['disney princess', 'Disney', 'Disney', 100],

    // --- FILMS ---
    ['musique de film', 'Cinéma', 'Films', 100],
    ['movie soundtrack', 'Cinéma', 'Films', 100],
    ['hans zimmer', 'Cinéma', 'Films', 100],
    ['john williams', 'Cinéma', 'Films', 100],
    ['film culte soundtrack', 'Cinéma', 'Films', 100],

    // --- NOUVELLES CATÉGORIES ---
    ['video game soundtrack', 'Jeux Vidéo', 'Jeux Vidéo', 100],
    ['nintendo theme', 'Jeux Vidéo', 'Jeux Vidéo', 100],
    ['musique pub', 'Pubs Cultes', 'Pubs', 50],
    ['musique noel', 'Noël', 'Noël', 100],
  ];

  final client = HttpClient();
  final output = <Map<String, dynamic>>[];
  final seen = <String>{};

  var countFacile = 0;
  var countMoyen = 0;
  var countDifficile = 0;

  for (final s in searches) {
    final query = s[0] as String;
    final label = s[1] as String;
    final theme = s[2] as String;
    final targetLimit = s[3] as int;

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
          final title = ((t['title'] as String?) ?? '').trim();
          final artistObj = t['artist'] as Map<String, dynamic>?;
          final artist = ((artistObj?['name'] as String?) ?? '').trim();
          if (preview == null || preview.isEmpty || title.isEmpty) continue;

          final key = '${title.toLowerCase()}::${artist.toLowerCase()}';
          if (seen.contains(key)) continue;

          final rank = (t['rank'] as int?) ?? 0;
          final String difficulty;
          if (rank >= 600000) {
            difficulty = 'Facile';
            countFacile++;
          } else if (rank >= 250000) {
            difficulty = 'Moyen';
            countMoyen++;
          } else {
            difficulty = 'Difficile';
            countDifficile++;
          }

          seen.add(key);
          output.add({
            'theme': theme,
            'label': label,
            'title': title,
            'artist': artist,
            'previewUrl': preview,
            'difficulty': difficulty,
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

  final file = File('assets/data/blind_test.json');
  await file.parent.create(recursive: true);
  await file.writeAsString(
    const JsonEncoder.withIndent('  ').convert(output),
    encoding: utf8,
  );

  print('\nTerminé : ${output.length} musiques UNIQUES enregistrées dans assets/data/blind_test.json');
  print('Répartition -> Facile: $countFacile | Moyen: $countMoyen | Difficile: $countDifficile');
}