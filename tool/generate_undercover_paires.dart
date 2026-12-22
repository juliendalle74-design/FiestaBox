import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre exact de NOUVELLES paires à ajouter à chaque exécution.
const int targetNewPairs = 300;

final _rand = Random();

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

String _capitalize(String text) {
  final t = text.trim();
  if (t.isEmpty) return t;
  return t[0].toUpperCase() + t.substring(1);
}

/// Traduit anglais -> français via Google Translate.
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

/// Récupère des mots aléatoires en ligne (zéro mot écrit en dur).
Future<List<String>> _fetchRandomSeeds(HttpClient client, int count) async {
  try {
    final uri = Uri.parse(
      'https://random-word-api.herokuapp.com/word?number=$count',
    );
    final req = await client.getUrl(uri);
    final res = await req.close();
    if (res.statusCode != 200) return [];
    final body = await res.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (decoded is List) {
      return decoded
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
  } catch (e) {
    print('⚠️ Erreur RandomWord API : $e');
  }
  return [];
}

/// Récupère des paires de mots proches via RandomWord API + Datamuse, puis traduit.
Future<List<Map<String, dynamic>>> _fetchPairsFromInternet(
  HttpClient client,
  int needed,
) async {
  final List<Map<String, dynamic>> results = [];
  int failedTranslations = 0;

  try {
    final seedsEn = await _fetchRandomSeeds(client, needed * 2);
    if (seedsEn.isEmpty) {
      print('⚠️ Impossible de récupérer des mots de départ en ligne.');
      return results;
    }

    for (final seedEn in seedsEn) {
      if (results.length >= needed) break;

      await Future.delayed(const Duration(milliseconds: 350));
      final uri = Uri.https('api.datamuse.com', '/words', {
        'ml': seedEn,
        'max': '10',
      });
      final req = await client.getUrl(uri);
      final res = await req.close();
      if (res.statusCode != 200) continue;

      final body = await res.transform(utf8.decoder).join();
      final list = jsonDecode(body);
      if (list is! List || list.isEmpty) continue;

      final candidatesEn = list
          .whereType<Map<String, dynamic>>()
          .map((e) => (e['word'] ?? '').toString().trim())
          .where(
            (w) =>
                w.isNotEmpty &&
                !w.contains(' ') &&
                w.toLowerCase() != seedEn.toLowerCase(),
          )
          .toList()
        ..shuffle(_rand);

      if (candidatesEn.isEmpty) continue;

      final civilFr = await _translateToFrench(client, seedEn);
      if (civilFr == null) {
        failedTranslations++;
        if (failedTranslations >= 5) {
          print(
            '🛑 Google Translate limité (HTTP 429) — sauvegarde de ce qui a été récupéré.',
          );
          return results;
        }
        continue;
      }
      failedTranslations = 0;

      final undercoverFr = await _translateToFrench(client, candidatesEn.first);
      if (undercoverFr == null) {
        failedTranslations++;
        if (failedTranslations >= 5) {
          print(
            '🛑 Google Translate limité (HTTP 429) — sauvegarde de ce qui a été récupéré.',
          );
          return results;
        }
        continue;
      }
      failedTranslations = 0;

      if (_normalize(civilFr) == _normalize(undercoverFr)) continue;

      results.add(<String, dynamic>{
        'civil': _capitalize(civilFr),
        'undercover': _capitalize(undercoverFr),
        'tags': <String>['aleatoire'],
      });
    }
  } catch (e) {
    print('⚠️ Erreur réseau : $e');
  }
  return results;
}

Future<void> main(List<String> args) async {
  final targetPath = args.isNotEmpty ? args.first : 'data/undercover.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;

  final rawPaires = data['paires'];
  final List<Map<String, dynamic>> existing = rawPaires is List
      ? rawPaires
          .whereType<Map<String, dynamic>>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList()
      : [];

  final seenPairs = existing.map((e) {
    final c = _normalize((e['civil'] ?? '').toString());
    final u = _normalize((e['undercover'] ?? '').toString());
    return '$c|$u';
  }).toSet();

  final usedIds = existing.map((e) => (e['id'] ?? '').toString()).toSet();

  print('📦 Existant dans $targetPath : ${existing.length} paires');
  print('🌐 Récupération 100% en ligne de $targetNewPairs nouvelles paires...');

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  List<Map<String, dynamic>> fetched = [];
  try {
    fetched = await _fetchPairsFromInternet(client, targetNewPairs);
  } finally {
    client.close(force: true);
  }

  final stamp = DateTime.now().millisecondsSinceEpoch;
  final List<Map<String, dynamic>> added = [];

  for (final pair in fetched) {
    if (added.length >= targetNewPairs) break;
    final civilVal = (pair['civil'] ?? '').toString();
    final undercoverVal = (pair['undercover'] ?? '').toString();
    final c = _normalize(civilVal);
    final u = _normalize(undercoverVal);
    if (c.isEmpty || u.isEmpty || c == u) continue;

    final key = '$c|$u';
    final revKey = '$u|$c';
    if (seenPairs.contains(key) || seenPairs.contains(revKey)) continue;

    String id = 'uc_${stamp}_${added.length}';
    while (usedIds.contains(id)) {
      id = '${id}_x';
    }
    usedIds.add(id);
    seenPairs.add(key);

    added.add(<String, dynamic>{
      'id': id,
      'civil': civilVal,
      'undercover': undercoverVal,
      'tags': pair['tags'] ?? <String>['aleatoire'],
    });
  }

  if (added.isEmpty) {
    print('ℹ️ Aucune nouvelle paire ajoutée. Fichier inchangé.');
    return;
  }

  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  final merged = [...existing, ...added];
  final updatedData = {
    ...data,
    'paires': merged,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('💾 Sauvegarde créée : $backupPath');
  print('➕ Nouvelles paires ajoutées : ${added.length}');
  print('✅ Total final dans $targetPath : ${merged.length} paires');
}