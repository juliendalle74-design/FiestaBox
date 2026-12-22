import 'dart:convert';
import 'dart:io';
import 'dart:math';

String _cleanHtmlEntities(String text) {
  return text
      .replaceAll('&#160;', ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

int _detectSips(String label, String detail, Random rand) {
  final mLabel = RegExp(r'\d+').firstMatch(label);
  if (mLabel != null) {
    final v = int.tryParse(mLabel.group(0)!);
    if (v != null && v > 0 && v <= 15) return v;
  }
  final mDetail = RegExp(
    r'(\d+)\s*(?:grosse[s]?\s*)?gorg[ée]e',
    caseSensitive: false,
  ).firstMatch(detail);
  if (mDetail != null) {
    final v = int.tryParse(mDetail.group(1)!);
    if (v != null && v > 0 && v <= 15) return v;
  }
  return 2 + rand.nextInt(3); // 2 à 4 par défaut
}

void main() {
  final file = File('data/roulette.json');
  if (!file.existsSync()) {
    print('❌ Fichier introuvable : data/roulette.json');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;
  final rawSlices = data['slices'];
  if (rawSlices is! List) return;

  final rand = Random();
  int fixedHtml = 0;
  int addedSips = 0;

  final cleaned = rawSlices.whereType().map((item) {
    final map = Map<String, dynamic>.from(item);

    final oldLabel = (map['label'] ?? '').toString();
    final oldDetail = (map['detail'] ?? '').toString();
    final newLabel = _cleanHtmlEntities(oldLabel);
    final newDetail = _cleanHtmlEntities(oldDetail);

    if (oldLabel != newLabel || oldDetail != newDetail) fixedHtml++;
    map['label'] = newLabel;
    map['detail'] = newDetail;

    if (!map.containsKey('sips') || map['sips'] == null) {
      map['sips'] = _detectSips(newLabel, newDetail, rand);
      addedSips++;
    }
    return map;
  }).toList();

  File('data/roulette.backup.json').writeAsStringSync(raw);
  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert({...data, 'slices': cleaned})}\n');

  print('✅ Nettoyage terminé : $fixedHtml texte(s) corrigé(s), $addedSips "sips" ajouté(s).');
}