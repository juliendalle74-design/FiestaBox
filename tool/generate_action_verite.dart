import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre de NOUVELLES cartes ajoutées à chaque catégorie par exécution.
/// 50 actions + 50 vérités = 100 nouveaux défis au total.
const int targetNewActions = 50;
const int targetNewTruths = 50;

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

/// Récupère des questions sur api.truthordarebot.xyz puis les traduit en français.
Future<List<String>> _fetchFromInternet(String endpoint, int needed) async {
  final results = <String>[];
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);

  try {
    for (int i = 0; i < needed * 2 && results.length < needed; i++) {
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/$endpoint');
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

/// Génère des Actions françaises variées (alignées avec les mots-clés 3D du jeu).
List<String> _generateDynamicActions(int count) {
  const durations = ['10 secondes', '15 secondes', '20 secondes', '30 secondes'];
  const targets = [
    'le joueur à ta gauche',
    'le joueur à ta droite',
    'le joueur en face de toi',
    'la personne la plus jeune de la table',
    'le joueur choisi par le groupe',
  ];
  const templates = [
    'Fais un compliment sincère à {T} en le regardant dans les yeux pendant {D}.',
    'Imite un {ANIMAL} qui essaie de faire du ski pendant {D}.',
    'Fais 10 squats ou une planche de {D} sans rire.',
    'Échange ta place avec {T} et garde sa posture pendant {D}.',
    'Mime un film choisi par {T} sans parler pendant {D}.',
    'Prends un selfie dramatique avec {T} et montre-le à tout le monde.',
    'Invente une petite danse sur le thème de la pizza pendant {D}.',
    'Tiens-toi sur un pied en comptant à l\'envers pendant {D}.',
    'Fais ta meilleure grimace face à {T} : le premier qui rit boit !',
    'Mime un robot qui tombe amoureux de {T} pendant {D}.',
  ];
  const animals = [
    'pingouin',
    'canard',
    'chat',
    'lion',
    'singe',
    'dinosaure',
    'ours',
    'grenouille',
  ];

  final out = <String>[];
  for (int i = 0; i < count * 3 && out.length < count; i++) {
    final t = templates[_rand.nextInt(templates.length)];
    final text = t
        .replaceAll('{D}', durations[_rand.nextInt(durations.length)])
        .replaceAll('{T}', targets[_rand.nextInt(targets.length)])
        .replaceAll('{ANIMAL}', animals[_rand.nextInt(animals.length)]);
    out.add(text);
  }
  return out;
}

/// Génère des Vérités françaises variées.
List<String> _generateDynamicTruths(int count) {
  const topics = [
    'à l\'école',
    'en vacances',
    'en soirée',
    'devant tes parents',
    'avec un crush',
    'au travail',
    'dans un lieu public',
  ];
  const templates = [
    'Quelle est la chose la plus gênante que tu aies faite {TOPIC} ?',
    'Quel est le mensonge le plus improbable que tu aies raconté {TOPIC} ?',
    'As-tu déjà regretté un message envoyé {TOPIC} ? Lequel ?',
    'Quel est ton plus grand secret vécu {TOPIC} ?',
    'Quelle est la pire excuse que tu aies trouvée pour éviter quelqu\'un {TOPIC} ?',
    'Qui autour de cette table serait le plus susceptible de faire une bêtise {TOPIC} ?',
    'Quelle est ta plus grande honte {TOPIC} dont personne n\'est au courant ici ?',
    'As-tu déjà triché ou profité d\'un avantage {TOPIC} ?',
  ];

  final out = <String>[];
  for (int i = 0; i < count * 3 && out.length < count; i++) {
    final t = templates[_rand.nextInt(templates.length)];
    final text = t.replaceAll('{TOPIC}', topics[_rand.nextInt(topics.length)]);
    out.add(text);
  }
  return out;
}

int _pickSips() {
  const pool = [2, 3, 3, 3, 4, 5];
  return pool[_rand.nextInt(pool.length)];
}

Future<void> main(List<String> args) async {
  final targetPath = args.isNotEmpty ? args.first : 'data/action_verite.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;

  final existingActions = ((data['actions'] as List?) ?? [])
      .whereType()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
  final existingTruths = ((data['verites'] as List?) ?? [])
      .whereType()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();

  final seenActionTexts =
      existingActions.map((e) => _normalize((e['text'] ?? '').toString())).toSet();
  final seenTruthTexts =
      existingTruths.map((e) => _normalize((e['text'] ?? '').toString())).toSet();
  final usedIds = <String>{
    ...existingActions.map((e) => (e['id'] ?? '').toString()),
    ...existingTruths.map((e) => (e['id'] ?? '').toString()),
  };

  print('📦 Existant : ${existingActions.length} actions • ${existingTruths.length} vérités');
  print('🌐 Récupération et traduction de $targetNewActions actions et $targetNewTruths vérités...');

  final fetchedDares = await _fetchFromInternet('dare', targetNewActions);
  final fetchedTruths = await _fetchFromInternet('truth', targetNewTruths);

  final actionCandidates = [
    ...fetchedDares,
    ..._generateDynamicActions(targetNewActions * 2),
  ];
  final truthCandidates = [
    ...fetchedTruths,
    ..._generateDynamicTruths(targetNewTruths * 2),
  ];

  final stamp = DateTime.now().millisecondsSinceEpoch;

  final addedActions = [];
  for (final text in actionCandidates) {
    if (addedActions.length >= targetNewActions) break;
    final norm = _normalize(text);
    if (norm.isEmpty || seenActionTexts.contains(norm)) continue;
    String id = 'act_${stamp}_${addedActions.length}';
    while (usedIds.contains(id)) {
      id = '${id}_x';
    }
    usedIds.add(id);
    seenActionTexts.add(norm);
    addedActions.add({'id': id, 'text': text.trim(), 'sips': _pickSips()});
  }

  final addedTruths = [];
  for (final text in truthCandidates) {
    if (addedTruths.length >= targetNewTruths) break;
    final norm = _normalize(text);
    if (norm.isEmpty || seenTruthTexts.contains(norm)) continue;
    String id = 'ver_${stamp}_${addedTruths.length}';
    while (usedIds.contains(id)) {
      id = '${id}_x';
    }
    usedIds.add(id);
    seenTruthTexts.add(norm);
    addedTruths.add({'id': id, 'text': text.trim(), 'sips': _pickSips()});
  }

  // Sauvegarde automatique avant modification
  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  final updatedData = {
    ...data,
    'actions': [...existingActions, ...addedActions],
    'verites': [...existingTruths, ...addedTruths],
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('💾 Sauvegarde créée : $backupPath');
  print('➕ Ajoutés : ${addedActions.length} actions (web: ${fetchedDares.length}) • ${addedTruths.length} vérités (web: ${fetchedTruths.length})');
  print('✅ Total final : ${existingActions.length + addedActions.length} actions • ${existingTruths.length + addedTruths.length} vérités');
}