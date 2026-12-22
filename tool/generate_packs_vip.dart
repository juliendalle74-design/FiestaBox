import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre de NOUVELLES cartes à ajouter PAR PACK VIP à chaque exécution.
const int targetNewPerPack = 15;

final _rand = Random();

const List<String> _packKeys = [
  'pirate',
  'football',
  'casino',
  'annees_2000',
  'campus',
  'cinema',
  'voyage',
  'apocalypse',
];

/// Configuration des sources Internet par thème VIP.
/// OpenTDB categories:
/// 11 = Film, 22 = Geography, 21 = Sports, 12 = Music, 9 = General Knowledge
const Map<String, Map<String, dynamic>> _packSources = {
  'cinema': {'type': 'opentdb', 'category': 11, 'prefix': '🎬 '},
  'voyage': {'type': 'opentdb', 'category': 22, 'prefix': '✈️ '},
  'football': {'type': 'opentdb', 'category': 21, 'prefix': '⚽ '},
  'annees_2000': {'type': 'opentdb', 'category': 12, 'prefix': '💿 '},
  'campus': {'type': 'opentdb', 'category': 9, 'prefix': '🎓 '},
  'pirate': {'type': 'tod', 'endpoint': 'dare', 'prefix': '🏴‍☠️ '},
  'casino': {'type': 'tod', 'endpoint': 'truth', 'prefix': '🎰 '},
  'apocalypse': {'type': 'tod', 'endpoint': 'dare', 'prefix': '🧟 '},
};

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Décode les entités HTML basiques renvoyées par OpenTDB (&quot;, &#039;, etc.).
String _decodeHtml(String input) {
  return input
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&ldquo;', '« ')
      .replaceAll('&rdquo;', ' »')
      .replaceAll('&rsquo;', "'");
}

/// Traduit un texte anglais -> français via MyMemory.
/// Retourne null si la traduction échoue ou si la limite API est atteinte.
Future<String?> _translateToFrench(HttpClient client, String text) async {
  try {
    await Future.delayed(const Duration(milliseconds: 250));
    final uri = Uri.https('api.mymemory.translated.net', '/get', {
      'q': text,
      'langpair': 'en|fr',
    });
    final req = await client.getUrl(uri);
    final res = await req.close();
    if (res.statusCode != 200) return null;

    final body = await res.transform(utf8.decoder).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final translated =
        (json['responseData']?['translatedText'] ?? '').toString().trim();

    if (translated.isEmpty ||
        translated.toLowerCase() == text.toLowerCase() ||
        translated.toUpperCase().contains('MYMEMORY WARNING')) {
      return null;
    }
    return translated;
  } catch (_) {
    return null;
  }
}

/// Récupère des questions thématiques depuis OpenTDB puis les traduit en français.
Future<List<String>> _fetchOpenTdb(
  HttpClient client,
  int categoryId,
  int amount,
  String prefix,
) async {
  final results = <String>[];
  try {
    final uri = Uri.https('opentdb.com', '/api.php', {
      'amount': '$amount',
      'category': '$categoryId',
      'type': 'multiple',
    });
    final req = await client.getUrl(uri);
    final res = await req.close();
    if (res.statusCode != 200) return results;

    final body = await res.transform(utf8.decoder).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final items = (json['results'] as List?) ?? [];

    for (final raw in items) {
      if (raw is! Map) continue;
      final qEn = _decodeHtml((raw['question'] ?? '').toString().trim());
      if (qEn.isEmpty) continue;

      final qFr = await _translateToFrench(client, qEn);
      if (qFr == null) continue;
      results.add('$prefix$qFr');
    }
  } catch (_) {
    // API indisponible ou timeout
  }
  return results;
}

/// Récupère des défis/vérités depuis Truth or Dare API puis les traduit en français.
Future<List<String>> _fetchTruthOrDare(
  HttpClient client,
  String endpoint,
  int needed,
  String prefix,
) async {
  final results = <String>[];
  try {
    for (int i = 0; i < needed * 2 && results.length < needed; i++) {
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/$endpoint');
      final req = await client.getUrl(uri);
      final res = await req.close();
      if (res.statusCode != 200) continue;

      final body = await res.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final qEn = (json['question'] ?? '').toString().trim();
      if (qEn.isEmpty) continue;

      final qFr = await _translateToFrench(client, qEn);
      if (qFr == null) continue;
      results.add('$prefix$qFr');
    }
  } catch (_) {
    // API indisponible ou timeout
  }
  return results;
}

String _detectTextKey(Map<String, dynamic>? sample) {
  if (sample == null) return 'text';
  for (final k in ['text', 'question', 'defi', 'challenge', 'detail', 'title']) {
    if (sample.containsKey(k)) return k;
  }
  return 'text';
}

String? _detectSipsKey(Map<String, dynamic>? sample) {
  if (sample == null) return 'sips';
  for (final k in ['sips', 'penalty', 'gorgees']) {
    if (sample.containsKey(k)) return k;
  }
  return null;
}

Future<void> main(List<String> args) async {
  final targetPath = args.isNotEmpty ? args.first : 'data/packs_vip.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  final stamp = DateTime.now().millisecondsSinceEpoch;
  int totalAdded = 0;

  try {
    for (final packKey in _packKeys) {
      final rawPack = data[packKey];
      if (rawPack == null) {
        print('⚠️ Pack "$packKey" absent dans $targetPath — ignoré.');
        continue;
      }

      List<dynamic> listRef;
      if (rawPack is List) {
        listRef = rawPack;
      } else if (rawPack is Map<String, dynamic>) {
        final nestedListKey = rawPack.keys.firstWhere(
          (k) => rawPack[k] is List,
          orElse: () => '',
        );
        if (nestedListKey.isEmpty) continue;
        listRef = rawPack[nestedListKey] as List<dynamic>;
      } else {
        continue;
      }

      final existingMaps = listRef
          .whereType()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final sample = existingMaps.isNotEmpty ? existingMaps.first : null;
      final textKey = _detectTextKey(sample);
      final sipsKey = _detectSipsKey(sample);
      final hasId = sample == null || sample.containsKey('id');

      final seen = existingMaps
          .map((e) => _normalize((e[textKey] ?? '').toString()))
          .toSet();
      final usedIds = existingMaps
          .map((e) => (e['id'] ?? '').toString())
          .toSet();

      final src = _packSources[packKey]!;
      print('🌐 Pack "$packKey" : récupération depuis Internet...');
      final fetched = src['type'] == 'opentdb'
          ? await _fetchOpenTdb(
              client,
              src['category'] as int,
              targetNewPerPack,
              src['prefix'] as String,
            )
          : await _fetchTruthOrDare(
              client,
              src['endpoint'] as String,
              targetNewPerPack,
              src['prefix'] as String,
            );

      int addedForPack = 0;
      for (final text in fetched) {
        if (addedForPack >= targetNewPerPack) break;
        final norm = _normalize(text);
        if (norm.isEmpty || seen.contains(norm)) continue;
        seen.add(norm);

        final item = <String, dynamic>{};
        if (hasId) {
          String id = '${packKey}_${stamp}_$addedForPack';
          while (usedIds.contains(id)) {
            id = '${id}_x';
          }
          usedIds.add(id);
          item['id'] = id;
        }
        item[textKey] = text;
        if (sipsKey != null) {
          item[sipsKey] = 2 + _rand.nextInt(4);
        }

        listRef.add(item);
        addedForPack++;
        totalAdded++;
      }

      print('✅ Pack "$packKey" : +$addedForPack cartes (total : ${listRef.length})');
    }
  } finally {
    client.close(force: true);
  }

  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(data)}\n');

  print('\n💾 Sauvegarde créée : $backupPath');
  print('🎉 Total ajouté dans tous les packs VIP : +$totalAdded cartes');
}