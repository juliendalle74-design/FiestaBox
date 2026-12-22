import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre exact de NOUVELLES paires de défis à ajouter à chaque exécution.
const int targetNewPairs = 100;

final _rand = Random();

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Traduit un texte anglais -> français via l'API publique gratuite MyMemory.
Future<String> _translateToFrench(HttpClient client, String text) async {
  try {
    final uri = Uri.https('api.mymemory.translated.net', '/get', {
      'q': text,
      'langpair': 'en|fr',
    });
    final req = await client.getUrl(uri);
    final res = await req.close();
    if (res.statusCode != 200) return text;

    final body = await res.transform(utf8.decoder).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final translated =
        (json['responseData']?['translatedText'] ?? '').toString().trim();
    if (translated.isEmpty) return text;
    return translated;
  } catch (_) {
    return text;
  }
}

/// Récupère des défis (dare) sur api.truthordarebot.xyz et les traduit en français.
Future<List<String>> _fetchFromInternet(int needed) async {
  final results = <String>[];
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);

  try {
    for (int i = 0; i < needed * 2 && results.length < needed; i++) {
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/dare');
      final req = await client.getUrl(uri);
      final res = await req.close();
      if (res.statusCode != 200) continue;

      final body = await res.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final questionEn = (json['question'] ?? '').toString().trim();
      if (questionEn.isEmpty) continue;

      final questionFr = await _translateToFrench(client, questionEn);
      if (questionFr.isNotEmpty) results.add(questionFr);
    }
  } catch (_) {
    // Hors-ligne ou limite API : le générateur dynamique français complète
  } finally {
    client.close(force: true);
  }

  return results;
}

/// Génère des défis A (doux/classiques) alignés avec les icônes 3D du jeu.
List<String> _generateDynamicDefisA(int count) {
  const targets = [
    'le joueur à ta gauche',
    'le joueur à ta droite',
    'la personne en face de toi',
    'le joueur le plus jeune',
    'le joueur de ton choix',
  ];
  const templates = [
    'Fais 10 pompes ou 15 squats en comptant très fort.',
    'Cite 3 qualités de {T}.',
    'Fais un compliment sincère à {T} en le regardant dans les yeux.',
    'Prends un selfie drôle avec {T} et montre-le à tout le monde.',
    'Fais ta meilleure grimace face à {T} : le premier qui rit boit !',
    'Imite une poule ou un chat pendant 15 secondes sans rire.',
    'Danse sans musique pendant 15 secondes sur la chanson choisie par {T}.',
    'Parle avec un accent étranger au choix jusqu\'au prochain tour.',
    'Fais un câlin de 5 secondes à {T}.',
    'Mime un métier choisi par {T} jusqu\'à ce que quelqu\'un devine.',
  ];

  final out = <String>[];
  for (int i = 0; i < count * 3 && out.length < count; i++) {
    final t = templates[_rand.nextInt(templates.length)];
    out.add(t.replaceAll('{T}', targets[_rand.nextInt(targets.length)]));
  }
  return out;
}

/// Génère des défis B (mystère, un peu plus corsés/osés).
List<String> _generateDynamicDefisB(int count) {
  const targets = [
    'le joueur à ta gauche',
    'le joueur à ta droite',
    'la personne en face de toi',
    'le groupe entier',
  ];
  const templates = [
    'Raconte la chose la plus embarrassante que tu aies faite sous l\'effet de l\'alcool.',
    'Montre la dernière photo de ta galerie à {T}.',
    'Lis à voix haute ton dernier message envoyé sur ton téléphone.',
    'Avoue un secret ou un mensonge que tu as caché à {T}.',
    'Laisse {T} choisir une chanson que tu dois chanter en playback avec passion.',
    'Laisse {T} te dessiner un mini tatouage au stylo sur la main.',
    'Raconte ta plus grande honte devant un crush ou un ex.',
    'Échange ta place et adopte la façon de parler de {T} pendant 2 tours.',
    'Envoie un message drôle et mystérieux au 3e contact de ton téléphone.',
    'Fais une déclaration d\'amitié dramatique à {T} comme dans un film d\'amour.',
  ];

  final out = <String>[];
  for (int i = 0; i < count * 3 && out.length < count; i++) {
    final t = templates[_rand.nextInt(templates.length)];
    out.add(t.replaceAll('{T}', targets[_rand.nextInt(targets.length)]));
  }
  return out;
}

Future<void> main(List<String> args) async {
  final targetPath = args.isNotEmpty ? args.first : 'data/defi_ou_lautre.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;

  final existingPairs = ((data['paires'] as List?) ?? [])
      .whereType()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();

  final seenPairs = existingPairs
      .map((e) =>
          '${_normalize((e['defiA'] ?? '').toString())}|${_normalize((e['defiB'] ?? '').toString())}')
      .toSet();
  final usedIds = existingPairs
      .map((e) => (e['id'] ?? '').toString())
      .toSet();

  print('📦 Existant dans $targetPath : ${existingPairs.length} paires');
  print('🌐 Récupération et génération de $targetNewPairs nouvelles paires...');

  final fetched = await _fetchFromInternet(targetNewPairs);
  final poolA = <String>[
    ...fetched,
    ..._generateDynamicDefisA(targetNewPairs * 3),
  ];
  final poolB = <String>[
    ..._generateDynamicDefisB(targetNewPairs * 3),
  ];

  poolA.shuffle(_rand);
  poolB.shuffle(_rand);

  final stamp = DateTime.now().millisecondsSinceEpoch;
  final added = <Map<String, dynamic>>[];
  int idx = 0;

  while (added.length < targetNewPairs && idx < poolA.length * 2) {
    final a = poolA[idx % poolA.length].trim();
    final b = poolB[idx % poolB.length].trim();
    idx++;

    if (a.isEmpty || b.isEmpty || _normalize(a) == _normalize(b)) continue;
    final pairKey = '${_normalize(a)}|${_normalize(b)}';
    if (seenPairs.contains(pairKey)) continue;

    String id = 'dol_${stamp}_${added.length}';
    while (usedIds.contains(id)) {
      id = '${id}_x';
    }
    usedIds.add(id);
    seenPairs.add(pairKey);

    final sipsA = 2 + _rand.nextInt(2); // 2 ou 3 gorgées
    final sipsB = sipsA + 1 + _rand.nextInt(2); // toujours plus corsé que A (3 à 5)

    added.add({
      'id': id,
      'defiA': a,
      'sipsA': sipsA,
      'defiB': b,
      'sipsB': sipsB,
    });
  }

  // Sauvegarde automatique avant modification
  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  final merged = [...existingPairs, ...added];
  final updatedData = {
    ...data,
    'paires': merged,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('💾 Sauvegarde créée : $backupPath');
  print('➕ Nouvelles paires ajoutées : ${added.length} (web: ${fetched.length})');
  print('✅ Total final dans $targetPath : ${merged.length} paires');
}