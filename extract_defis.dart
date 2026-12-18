import 'dart:convert';
import 'dart:io';

void main() {
  final file = File('lib/defi_ou_lautre/defi_ou_lautre.dart');
  if (!file.existsSync()) {
    print('❌ Fichier introuvable : ${file.path}');
    return;
  }

  final content = file.readAsStringSync();

  final regex = RegExp(
    r'DefiPair\(\s*defiA:\s*"([^"]*)",\s*sipsA:\s*(\d+),\s*defiB:\s*"([^"]*)",\s*sipsB:\s*(\d+),\s*\)',
    multiLine: true,
  );

  final matches = regex.allMatches(content);
  final paires = <Map<String, dynamic>>[];

  int id = 1;
  for (final m in matches) {
    paires.add({
      'id': 'dol_${id++}',
      'defiA': m.group(1),
      'sipsA': int.parse(m.group(2)!),
      'defiB': m.group(3),
      'sipsB': int.parse(m.group(4)!),
      'tags': ['classique'],
    });
  }

  Directory('data').createSync(recursive: true);
  final encoder = const JsonEncoder.withIndent('  ');
  File('data/defi_ou_lautre.json').writeAsStringSync(
    encoder.convert({'paires': paires}),
  );

  print('✅ Extraction réussie : ${paires.length} paires exportées dans data/defi_ou_lautre.json !');
}