import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre exact de NOUVEAUX thèmes "Cite 3..." à ajouter à chaque exécution.
const int targetNewThemes = 100;

final _rand = Random();

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Génère des défis rapides "Cite 3 ..." en français, variés et jouables en 5s.
List<String> _generateDynamicChronoThemes(int count) {
  const letters = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'J', 'L', 'M', 'N', 'P', 'R', 'S', 'T', 'V'
  ];
  const places = [
    'dans une cuisine',
    'dans un frigo',
    'dans une salle de bain',
    'dans une voiture',
    'dans un sac à dos',
    'à la plage',
    'au camping',
    'dans un bar',
    'dans un supermarché',
    'dans une salle de sport',
    'dans un bureau',
    'dans une valise de vacances',
    'à un mariage',
    'en soirée',
  ];
  const colors = ['rouge', 'bleu', 'vert', 'noir', 'blanc', 'jaune', 'rose', 'orange'];
  const categories = [
    'marques de bière',
    'marques de fast-food',
    'marques de voitures',
    'marques de vêtements',
    'pays d\'Europe',
    'capitales européennes',
    'villes de France',
    'sports olympiques',
    'films cultes',
    'séries Netflix',
    'applications sur un téléphone',
    'jeux vidéo connus',
    'animaux de la ferme',
    'animaux dangereux',
    'fruits rouges ou exotiques',
    'légumes verts',
    'ingrédients pour une pizza',
    'cocktails de bar',
    'excuses pour arriver en retard',
    'raisons de poser un lapin',
    'trucs qui coûtent trop cher',
    'métiers qui font peur',
    'chansons qu\'on connaît tous par cœur',
    'rappeurs ou chanteurs francophones',
  ];

  final templates = [
    'Cite 3 {CAT} !',
    'Cite 3 choses qu\'on trouve {PLACE} !',
    'Cite 3 trucs qu\'on oublie toujours {PLACE} !',
    'Cite 3 prénoms qui commencent par la lettre {LETTER} !',
    'Cite 3 animaux qui commencent par {LETTER} !',
    'Cite 3 pays ou villes qui commencent par {LETTER} !',
    'Cite 3 objets du quotidien de couleur {COLOR} !',
    'Cite 3 aliments ou boissons de couleur {COLOR} !',
    'Cite 3 excuses bidons {PLACE} !',
    'Cite 3 mots qui commencent par {LETTER} qu\'on entend {PLACE} !',
  ];

  final out = <String>[];
  for (int i = 0; i < count * 4 && out.length < count; i++) {
    final t = templates[_rand.nextInt(templates.length)];
    final text = t
        .replaceAll('{CAT}', categories[_rand.nextInt(categories.length)])
        .replaceAll('{PLACE}', places[_rand.nextInt(places.length)])
        .replaceAll('{LETTER}', letters[_rand.nextInt(letters.length)])
        .replaceAll('{COLOR}', colors[_rand.nextInt(colors.length)]);
    out.add(text);
  }
  return out;
}

void main(List<String> args) {
  final targetPath = args.isNotEmpty ? args.first : 'data/chrono.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;

  final existingThemes = ((data['themes'] as List?) ?? [])
      .whereType()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();

  final seenTexts = existingThemes
      .map((e) => _normalize((e['text'] ?? '').toString()))
      .toSet();
  final usedIds = existingThemes
      .map((e) => (e['id'] ?? '').toString())
      .toSet();

  print('📦 Existant dans $targetPath : ${existingThemes.length} thèmes');
  print('⚙️ Génération de $targetNewThemes nouveaux thèmes "Cite 3..."...');

  final candidates = _generateDynamicChronoThemes(targetNewThemes * 4);
  final stamp = DateTime.now().millisecondsSinceEpoch;
  final added = <Map<String, dynamic>>[];

  for (final text in candidates) {
    if (added.length >= targetNewThemes) break;
    final norm = _normalize(text);
    if (norm.isEmpty || seenTexts.contains(norm)) continue;

    String id = 'chr_${stamp}_${added.length}';
    while (usedIds.contains(id)) {
      id = '${id}_x';
    }
    usedIds.add(id);
    seenTexts.add(norm);
    added.add({'id': id, 'text': text.trim()});
  }

  // Sauvegarde automatique avant modification
  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  final merged = [...existingThemes, ...added];
  final updatedData = {
    ...data,
    'themes': merged,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('💾 Sauvegarde créée : $backupPath');
  print('➕ Nouveaux thèmes ajoutés : ${added.length}');
  print('✅ Total final dans $targetPath : ${merged.length} thèmes');
}