import 'dart:convert';
import 'dart:io';

bool _looksEnglish(String text) {
  final lower = ' ${text.toLowerCase()} ';
  // Mots anglais très courants qui ne sont pas utilisés dans des phrases françaises
  const markers = [
    ' the ', ' you ', ' your ', ' with ', ' and ', ' for ', ' that ',
    ' this ', ' from ', ' have ', ' are ', ' was ', ' will ', ' can ',
    ' show ', ' tell ', ' give ', ' talk ', ' kiss ', ' imitate ',
    ' describe ', ' everyone ', ' unlocked ', ' phone ', ' latest ',
    ' next ', ' minute ', ' rounds ', ' person ', ' left ', ' right ',
    ' cheek ', ' third ', ' message ', ' history ', ' last night ',
    ' favorite ', ' celebrity ', ' closest ', ' object ', ' best friend ',
    ' crush ', ' hate ', ' instagram ', ' feed ', ' like every ',
    ' sit on ', ' lap ', ' mins ', ' what ', ' who ', ' when ', ' where ',
  ];
  int hits = 0;
  for (final m in markers) {
    if (lower.contains(m)) hits++;
  }
  return hits >= 2;
}

void main(List<String> args) {
  final targetPath = args.isNotEmpty ? args.first : 'data/packs_vip.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;
  int removedTotal = 0;

  // Sauvegarde de sécurité avant suppression
  final backupPath = targetPath.replaceFirst('.json', '.before_clean.backup.json');
  File(backupPath).writeAsStringSync(raw);

  data.forEach((packKey, rawPack) {
    List<dynamic>? listRef;
    if (rawPack is List) {
      listRef = rawPack;
    } else if (rawPack is Map<String, dynamic>) {
      final listKey = rawPack.keys.firstWhere(
        (k) => rawPack[k] is List,
        orElse: () => '',
      );
      if (listKey.isNotEmpty) listRef = rawPack[listKey] as List<dynamic>;
    }
    if (listRef == null) return;

    final before = listRef.length;
    listRef.removeWhere((item) {
      if (item is! Map) return false;
      final text = (item['text'] ??
              item['question'] ??
              item['detail'] ??
              item['defi'] ??
              '')
          .toString();
      return _looksEnglish(text);
    });
    final removed = before - listRef.length;
    removedTotal += removed;
    if (removed > 0) {
      print('🧹 Pack "$packKey" : -$removed carte(s) en anglais supprimée(s)');
    }
  });

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(data)}\n');

  print('\n💾 Sauvegarde créée : $backupPath');
  print('✅ Total supprimé : $removedTotal carte(s) en anglais');
}