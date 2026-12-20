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

Future<void> main(List<String> args) async {
  // Passe --reset dans PowerShell pour écraser et tout régénérer proprement
  final bool resetMode = args.contains('--reset');

  // Filtres optionnels passés dans PowerShell (ex: dart run gen_blind_test.dart rap funk)
  final filters = args
      .where((a) => !a.startsWith('--'))
      .map((a) => a.toLowerCase().trim())
      .where((a) => a.isNotEmpty)
      .toList();

  // Quota global de nouveaux titres par sous-catégorie (label)
  const int targetAddPerLabel = 500;
  // Max de gros hits par artiste (évite d'avoir 20 fois le même chanteur)
  const int maxPerArtist = 4;

  // Correspondance thème -> fichier JSON dans assets/data/blind_test/
  const themeFiles = <String, String>{
    'Musique': 'musique.json',
    'Séries': 'series.json',
    'Disney': 'disney.json',
    'Films': 'films.json',
    'Jeux Vidéo': 'jeux_video.json',
    'Pubs': 'pubs.json',
    'Noël': 'noel.json',
  };

  // [requête Deezer, label (sous-catégorie), thème]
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

    // --- RAP FR (gros classiques + hits récents) ---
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

    // --- RAP US (uniquement les légendes mondiales) ---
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
    ['Red Hot Chili Peppers', 'Rock', 'Musique'],
    ['Linkin Park', 'Rock', 'Musique'],
    ['Muse', 'Rock', 'Musique'],
    ['Green Day', 'Rock', 'Musique'],
    ['Guns N\' Roses', 'Rock', 'Musique'],
    ['The Rolling Stones', 'Rock', 'Musique'],
    ['The Beatles', 'Rock', 'Musique'],
    ['Indochine', 'Rock', 'Musique'],
    ['Téléphone', 'Rock', 'Musique'],
    ['Noir Désir', 'Rock', 'Musique'],
    ['Kyo', 'Rock', 'Musique'],
    ['Superbus', 'Rock', 'Musique'],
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

    // --- ELECTRO / DANCE ---
    ['David Guetta', 'Electro', 'Musique'],
    ['DJ Snake', 'Electro', 'Musique'],
    ['Calvin Harris', 'Electro', 'Musique'],
    ['Avicii', 'Electro', 'Musique'],
    ['Martin Garrix', 'Electro', 'Musique'],
    ['Justice', 'Electro', 'Musique'],
    ['Bob Sinclar', 'Electro', 'Musique'],
    ['Martin Solveig', 'Electro', 'Musique'],
    ['Kungs', 'Electro', 'Musique'],
    ['Ofenbach', 'Electro', 'Musique'],
    ['Stromae', 'Electro', 'Musique'],

    // --- ANNÉES 80 / 90 / 2000 / AMBIANCE ---
    ['Émile & Images', 'Années 80', 'Musique'],
    ['Début de Soirée', 'Années 80', 'Musique'],
    ['Jean-Luc Lahaye', 'Années 80', 'Musique'],
    ['Partenaire Particulier', 'Années 80', 'Musique'],
    ['Desireless', 'Années 80', 'Musique'],
    ['Images', 'Années 80', 'Musique'],
    ['Niagara', 'Années 80', 'Musique'],
    ['Rita Mitsouko', 'Années 80', 'Musique'],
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
    ['Shy\'m', 'Années 2000', 'Musique'],
    ['M. Pokora', 'Années 2000', 'Musique'],
    ['Fatal Bazooka', 'Années 2000', 'Musique'],
    ['Cascada', 'Années 2000', 'Musique'],
    ['Sean Paul', 'Années 2000', 'Musique'],
    ['Willy Denzey', 'Années 2000', 'Musique'],
    ['Vitaa Diam\'s', 'Années 2000', 'Musique'],
    ['Nâdiya', 'Années 2000', 'Musique'],
    ['Christophe Maé', 'Années 2000', 'Musique'],

    ['Patrick Sébastien', 'Ambiance Soirée', 'Musique'],
    ['Magic System', 'Ambiance Soirée', 'Musique'],
    ['Collectif Métissé', 'Ambiance Soirée', 'Musique'],
    ['Francky Vincent', 'Ambiance Soirée', 'Musique'],
    ['Keen\'V', 'Ambiance Soirée', 'Musique'],
    ['Kaoma', 'Ambiance Soirée', 'Musique'],
    ['Los Del Rio', 'Ambiance Soirée', 'Musique'],
    ['Las Ketchup', 'Ambiance Soirée', 'Musique'],
    ['O-Zone', 'Ambiance Soirée', 'Musique'],
    ['PSY', 'Ambiance Soirée', 'Musique'],

    // --- SÉRIES & ANIMÉS ---
    ['generique serie tv culte', 'Série TV', 'Séries'],
    ['generique serie francaise', 'Série FR', 'Séries'],
    ['generique dessin anime 90', 'Dessin Animé', 'Séries'],
    ['generique dessin anime 2000', 'Dessin Animé', 'Séries'],
    ['generique anime francais', 'Animé', 'Séries'],
    ['anime opening culte', 'Animé', 'Séries'],

    // --- DISNEY ---
    ['disney francais classique', 'Disney FR', 'Disney'],
    ['chansons disney francais', 'Disney FR', 'Disney'],
    ['generique disney francais', 'Générique Disney', 'Disney'],
    ['disney channel generique francais', 'Disney Channel', 'Disney'],
    ['pixar francais', 'Disney / Pixar', 'Disney'],
    ['princesses disney francais', 'Disney FR', 'Disney'],

    // --- FILMS ---
    ['Hans Zimmer', 'Cinéma', 'Films'],
    ['John Williams', 'Cinéma', 'Films'],
    ['Ennio Morricone', 'Cinéma', 'Films'],
    ['Vladimir Cosma', 'Cinéma FR', 'Films'],
    ['musique de film culte', 'Cinéma', 'Films'],
    ['bande originale film francais', 'Cinéma FR', 'Films'],

    // --- JEUX VIDÉO / PUBS / NOËL ---
    ['musique jeu video culte', 'Jeux Vidéo', 'Jeux Vidéo'],
    ['nintendo theme', 'Jeux Vidéo', 'Jeux Vidéo'],
    ['video game soundtrack', 'Jeux Vidéo', 'Jeux Vidéo'],
    ['musique de pub culte', 'Pubs Cultes', 'Pubs'],
    ['chanson de noel francais', 'Noël', 'Noël'],
    ['christmas hits', 'Noël', 'Noël'],
  ];

  // Mots bannis sur le titre, l'artiste ET l'album (anti-compilations / faux artistes)
  const bannedWords = [
    'karaoke', 'karaoké', 'instrumental', 'tribute', 'cover',
    'piano version', 'lullaby', 'berceuse', 'music box', '8-bit',
    'english version', 'remix', 'slowed', 'sped up', 'nightcore',
    // Anti-compilations & faux artistes
    'generation ', 'génération ', 'various artists', 'multi-artistes',
    'hits 20', 'hits 90', 'hits 80', 'top hits', 'party hits',
    'compilation', 'best of', 'reprise', 'made famous', 'in the style of',
    'stars ', 'les plus grands', '100% ', 'hit machine', 'nrj ',
  ];

  final outputDir = Directory('assets/data/blind_test');
  await outputDir.create(recursive: true);

  final byTheme = <String, List>{};
  final addedByTheme = <String, int>{};
  final addedByLabel = <String, int>{};
  final seen = <String>{};
  var removedFake = 0;

  // 1. CHARGEMENT DES FICHIERS EXISTANTS (ignoré si --reset)
  for (final entry in themeFiles.entries) {
    byTheme[entry.key] = [];
    addedByTheme[entry.key] = 0;
  }

  if (resetMode) {
    print('🧹 MODE RESET ACTIF : on repart de zéro et on écrase les anciens fichiers !\n');
  } else {
    print('📂 Chargement et nettoyage des fichiers existants...');
    for (final entry in themeFiles.entries) {
      final theme = entry.key;
      final file = File('${outputDir.path}/${entry.value}');

      if (file.existsSync()) {
        try {
          final decoded = jsonDecode(await file.readAsString(encoding: utf8));
          if (decoded is List) {
            for (final item in decoded) {
              if (item is Map<String, dynamic>) {
                final title = (item['title'] ?? '').toString();
                final artist = (item['artist'] ?? '').toString().split(' • ').first;
                final lowerT = title.toLowerCase();
                final lowerA = artist.toLowerCase();

                if (bannedWords.any((w) => lowerT.contains(w) || lowerA.contains(w))) {
                  removedFake++;
                  continue;
                }

                final key = '${_normalize(title)}::${_normalize(artist)}';
                if (seen.add(key)) {
                  byTheme[theme]!.add(Map<String, dynamic>.from(item));
                }
              }
            }
          }
          print('   • $theme : ${byTheme[theme]!.length} titres propres conservés');
        } catch (e) {
          print('   ⚠️ Erreur lecture ${file.path} : $e');
        }
      }
    }
    if (removedFake > 0) {
      print('   🗑️ $removedFake faux artistes / compilations supprimés automatiquement.');
    }
  }

  if (filters.isNotEmpty) {
    print('\n🎯 Filtre actif : ${filters.join(', ')}');
  }
  print('\n🚀 Recherche des plus gros hits (max $maxPerArtist par artiste en Musique)...\n');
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

    final labelKey = '$theme::$label';
    addedByLabel.putIfAbsent(labelKey, () => 0);

    if (addedByLabel[labelKey]! >= targetAddPerLabel) continue;

    var addedForQuery = 0;
    var index = 0;

    try {
      while (addedByLabel[labelKey]! < targetAddPerLabel) {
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
          if (addedByLabel[labelKey]! >= targetAddPerLabel) break;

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
          final lowerAlbum = albumTitle.toLowerCase();
          if (bannedWords.any((w) =>
              lowerTitle.contains(w) ||
              lowerArtist.contains(w) ||
              lowerAlbum.contains(w))) {
            continue;
          }

          final normTitle = _normalize(rawTitle);
          final normArtist = _normalize(artistName);
          final key = '$normTitle::$normArtist';
          if (normTitle.isEmpty || seen.contains(key)) continue;

          // Limite à max 4 gros hits par artiste sur TOUTE la catégorie Musique
          if (theme == 'Musique') {
            final artistCount = byTheme[theme]!
                .where((x) =>
                    x['label'] == label &&
                    _normalize((x['artist'] ?? '').toString()) == normArtist)
                .length;
            if (artistCount >= maxPerArtist) continue;
          }

          // Seuils de popularité stricts pour ne garder QUE les plus gros hits
          final rank = (t['rank'] as int?) ?? 0;
          final int minRank;
          if (label.startsWith('Rap') || label == 'Pop' || label == 'Electro') {
            minRank = 450000;
          } else if (theme == 'Musique') {
            minRank = 300000;
          } else if (theme == 'Jeux Vidéo' || theme == 'Pubs') {
            minRank = 50000;
          } else {
            minRank = 150000;
          }
          if (rank < minRank) continue;

          final String displayArtist;
          if ((theme == 'Disney' || theme == 'Séries' || theme == 'Films') &&
              albumTitle.isNotEmpty) {
            displayArtist = '$artistName • $albumTitle';
          } else {
            displayArtist = artistName;
          }

          seen.add(key);
          byTheme[theme]!.add({
            'theme': theme,
            'label': label,
            'title': rawTitle,
            'artist': displayArtist,
            'query': '$artistName $rawTitle',
            'rank': rank,
          });
          addedForQuery++;
          addedByLabel[labelKey] = addedByLabel[labelKey]! + 1;
          addedByTheme[theme] = (addedByTheme[theme] ?? 0) + 1;
        }

        if (data['next'] == null) break;
        index += results.length;
        await Future.delayed(const Duration(milliseconds: 200));
      }

      if (addedForQuery > 0) {
        print('OK  [$theme - $label] "$query" -> +$addedForQuery titres');
      }
    } catch (e) {
      print('ERR [$theme - $label] "$query": $e');
    }
    await Future.delayed(const Duration(milliseconds: 300));
  }

  client.close();

  // 2. SAUVEGARDE + RÉÉQUILIBRAGE DES DIFFICULTÉS
  print('\n💾 Sauvegarde des fichiers...');
  const encoder = JsonEncoder.withIndent('  ');
  var totalAdded = 0;
  var totalAll = 0;

  for (final entry in byTheme.entries) {
    final theme = entry.key;
    final tracks = entry.value;

    tracks.sort((a, b) => ((b['rank'] as int?) ?? 0).compareTo((a['rank'] as int?) ?? 0));

    final total = tracks.length;
    final facileEnd = (total * 0.35).ceil();
    final moyenEnd = (total * 0.70).ceil();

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

    final added = addedByTheme[theme] ?? 0;
    totalAdded += added;
    totalAll += total;
    print('• $theme : +$added ajoutés (Total : $total) -> ${file.path}');
  }

  print('\n✅ Terminé ! +$totalAdded gros hits ajoutés sans faux artistes ni doublons (Total global : $totalAll).');
}