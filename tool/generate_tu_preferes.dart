import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre exact de NOUVEAUX dilemmes à ajouter à chaque exécution.
const int targetNewDilemmas = 100;

final _rand = Random();

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Traduit anglais -> français via Google Translate (contourne le HTTP 429 de MyMemory).
Future<String?> _translateToFrench(HttpClient client, String text) async {
  try {
    await Future.delayed(const Duration(milliseconds: 250));
    final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
      'client': 'gtx',
      'sl': 'en',
      'tl': 'fr',
      'dt': 't',
      'q': text,
    });
    final req = await client.getUrl(uri);
    final res = await req.close();
    if (res.statusCode != 200) {
      print('⚠️ Google Translate HTTP ${res.statusCode}');
      return null;
    }

    final body = await res.transform(utf8.decoder).join();
    final json = jsonDecode(body);
    if (json is! List || json.isEmpty || json[0] is! List) return null;

    final buffer = StringBuffer();
    for (final chunk in json[0] as List) {
      if (chunk is List && chunk.isNotEmpty) {
        buffer.write(chunk[0].toString());
      }
    }
    final translated = buffer.toString().trim();
    if (translated.isEmpty || translated.toLowerCase() == text.toLowerCase()) {
      return null;
    }
    return translated;
  } catch (e) {
    print('⚠️ Erreur traduction : $e');
    return null;
  }
}

/// Tente de découper une question "Would you rather X or Y?" en (a, b).
(String, String)? _splitWyr(String frQuestion) {
  var q = frQuestion
      .replaceAll(
          RegExp(r'^(préférez-vous|tu préfères|voudriez-vous)\s*',
              caseSensitive: false),
          '')
      .replaceAll(RegExp(r'\?$'), '')
      .trim();
  final parts = q.split(RegExp(r'\s+ou\s+', caseSensitive: false));
  if (parts.length < 2) return null;
  final a = parts.first.trim();
  final b = parts.sublist(1).join(' ou ').trim();
  if (a.length < 4 || b.length < 4) return null;
  return (a[0].toUpperCase() + a.substring(1), b[0].toUpperCase() + b.substring(1));
}

/// Récupère des "Would You Rather" sur Internet et les traduit en français.
Future<List<(String, String)>> _fetchFromInternet(
  HttpClient client,
  int needed,
) async {
  final results = <(String, String)>[];
  int failedApi = 0;
  int failedTranslations = 0;

  try {
    for (int i = 0; i < needed * 3 && results.length < needed; i++) {
      await Future.delayed(const Duration(milliseconds: 600));
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/wyr');
      final req = await client.getUrl(uri);
      final res = await req.close();

      if (res.statusCode != 200) {
        print('⚠️ TruthOrDare HTTP ${res.statusCode}');
        failedApi++;
        if (failedApi >= 5) {
          print(
            '🛑 TruthOrDare limité (HTTP 429) — sauvegarde de ce qui a été récupéré.',
          );
          break;
        }
        continue;
      }
      failedApi = 0;

      final body = await res.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final qEn = (json['question'] ?? '').toString().trim();
      if (qEn.isEmpty) continue;

      final qFr = await _translateToFrench(client, qEn);
      if (qFr == null) {
        failedTranslations++;
        if (failedTranslations >= 5) {
          print(
            '🛑 Google Translate limité (HTTP 429) — sauvegarde de ce qui a été récupéré.',
          );
          break;
        }
        continue;
      }

      failedTranslations = 0;
      final split = _splitWyr(qFr);
      if (split != null) results.add(split);
    }
  } catch (e) {
    print('⚠️ Erreur réseau : $e');
  }
  return results;
}

Future<void> main(List<String> args) async {
  final targetPath = args.isNotEmpty ? args.first : 'data/tu_preferes.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;

  final existing = ((data['dilemmes'] as List?) ?? [])
      .whereType()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();

  final seenPairs = existing.map((e) {
    final a = _normalize((e['a'] ?? e['optionA'] ?? '').toString());
    final b = _normalize((e['b'] ?? e['optionB'] ?? '').toString());
    return '$a|$b';
  }).toSet();

  final usedIds = existing.map((e) => (e['id'] ?? '').toString()).toSet();

  print('📦 Existant dans $targetPath : ${existing.length} dilemmes');
  print('🌐 Récupération en ligne de $targetNewDilemmas dilemmes...');

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  List<(String, String)> fetched = [];
  try {
    fetched = await _fetchFromInternet(client, targetNewDilemmas);
  } finally {
    client.close(force: true);
  }

  final stamp = DateTime.now().millisecondsSinceEpoch;
  final added = <Map<String, dynamic>>[];

  for (final pair in fetched) {
    if (added.length >= targetNewDilemmas) break;
    final key = '${_normalize(pair.$1)}|${_normalize(pair.$2)}';
    final revKey = '${_normalize(pair.$2)}|${_normalize(pair.$1)}';
    if (seenPairs.contains(key) || seenPairs.contains(revKey)) continue;

    String id = 'tp_${stamp}_${added.length}';
    while (usedIds.contains(id)) {
      id = '${id}_x';
    }
    usedIds.add(id);
    seenPairs.add(key);

    added.add({
      'id': id,
      'a': pair.$1,
      'b': pair.$2,
      'sips': 2 + _rand.nextInt(3),
      'tags': <String>[],
    });
  }

  if (added.isEmpty) {
    print('ℹ️ Aucun nouveau dilemme ajouté. Fichier inchangé.');
    return;
  }

  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  final merged = [...existing, ...added];
  final updatedData = {
    ...data,
    'dilemmes': merged,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('💾 Sauvegarde créée : $backupPath');
  print('➕ Nouveaux dilemmes ajoutés : ${added.length}');
  print('✅ Total final dans $targetPath : ${merged.length} dilemmes');
}