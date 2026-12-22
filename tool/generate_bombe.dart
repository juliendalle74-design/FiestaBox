import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre exact de NOUVEAUX thèmes à ajouter à chaque exécution.
const int targetNewThemes = 100;

final _rand = Random();

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Génère des thèmes rapides, fun et jouables à l'oral (format "La Bombe").
List<String> _generateDynamicThemes(int count) {
  const letters = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'J', 'L', 'M', 'N', 'P', 'R', 'S', 'T', 'V'
  ];
  const places = [
    'dans une cuisine',
    'dans un sac à dos',
    'dans une voiture',
    'dans une valise de vacances',
    'dans un bar',
    'dans un supermarché',
    'dans un tiroir de bureau',
    'à la plage',
    'au camping',
    'dans une salle de sport',
    'dans un film d\'action',
    'dans un mariage',
    'à un premier rendez-vous',
    'dans une colocation',
  ];
  const categories = [
    'Choses qu\'on trouve {PLACE}',
    'Trucs qu\'on oublie toujours {PLACE}',
    'Excuses pour partir plus tôt {PLACE}',
    'Prénoms qui commencent par la lettre {LETTER}',
    'Mots en rapport avec les vacances qui commencent par {LETTER}',
    'Animaux qui commencent par {LETTER}',
    'Villes ou pays qui commencent par {LETTER}',
    'Métiers qui commencent par {LETTER}',
    'Aliments ou boissons qui commencent par {LETTER}',
    'Objets du quotidien qui commencent par {LETTER}',
    'Choses qui coûtent trop cher {PLACE}',
    'Trucs qu\'il ne faut jamais dire {PLACE}',
    'Choses qu\'on fait en secret {PLACE}',
    'Raisons de s\'énerver {PLACE}',
    'Choses qu\'on casse facilement {PLACE}',
    'Personnages de films ou séries qui commencent par {LETTER}',
    'Applications de téléphone qui commencent par {LETTER}',
    'Sports ou activités qu\'on peut faire {PLACE}',
  ];

  final out = <String>[];
  for (int i = 0; i < count * 4 && out.length < count; i++) {
    final t = categories[_rand.nextInt(categories.length)];
    final text = t
        .replaceAll('{PLACE}', places[_rand.nextInt(places.length)])
        .replaceAll('{LETTER}', letters[_rand.nextInt(letters.length)]);
    out.add(text);
  }
  return out;
}

void main(List<String> args) {
  final targetPath = args.isNotEmpty ? args.first : 'data/bombe.json';
  final file = File(targetPath);

  Map<String, dynamic> data = {'themes': <String>[]};
  String raw = '';

  if (file.existsSync()) {
    raw = file.readAsStringSync();
    if (raw.trim().isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      } else if (decoded is List) {
        data = {'themes': decoded};
      }
    }
  } else {
    print('ℹ️ $targetPath n\'existait pas, il va être créé.');
  }

  final existingThemes = ((data['themes'] as List?) ?? [])
      .map((e) => e.toString().trim())
      .where((e) => e.isNotEmpty)
      .toList();

  final seen = existingThemes.map(_normalize).toSet();

  print('📦 Existant dans $targetPath : ${existingThemes.length} thèmes');
  print('⚙️ Génération de $targetNewThemes nouveaux thèmes...');

  final candidates = _generateDynamicThemes(targetNewThemes * 3);
  final added = <String>[];

  for (final theme in candidates) {
    if (added.length >= targetNewThemes) break;
    final norm = _normalize(theme);
    if (norm.isEmpty || seen.contains(norm)) continue;
    seen.add(norm);
    added.add(theme);
  }

  if (raw.isNotEmpty) {
    final backupPath = targetPath.replaceFirst('.json', '.backup.json');
    File(backupPath).writeAsStringSync(raw);
    print('💾 Sauvegarde créée : $backupPath');
  }

  final merged = [...existingThemes, ...added];
  final updatedData = {
    ...data,
    'themes': merged,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('➕ Nouveaux thèmes ajoutés : ${added.length}');
  print('✅ Total final dans $targetPath : ${merged.length} thèmes');
}