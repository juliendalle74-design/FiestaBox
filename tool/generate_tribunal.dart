import 'dart:convert';
import 'dart:io';

/// Nombre exact de NOUVELLES accusations à ajouter à chaque exécution.
const int targetNewAccusations = 100;

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Traduit anglais -> français via Google Translate (évite le HTTP 429 de MyMemory).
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

/// Récupère des phrases "Never Have I Ever" sur Internet et les traduit en français.
Future<List<String>> _fetchAccusationsFromInternet(
  HttpClient client,
  int needed,
) async {
  final results = <String>[];
  int failedApi = 0;
  int failedTranslations = 0;

  try {
    for (int i = 0; i < needed * 3 && results.length < needed; i++) {
      await Future.delayed(const Duration(milliseconds: 600));
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/nhie');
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
      final questionEn = (json['question'] ?? '').toString().trim();
      if (questionEn.isEmpty) continue;

      final questionFr = await _translateToFrench(client, questionEn);
      if (questionFr == null) {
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
      results.add(questionFr);
    }
  } catch (e) {
    print('⚠️ Erreur réseau : $e');
  }
  return results;
}

Future<void> main(List<String> args) async {
  final targetPath = args.isNotEmpty ? args.first : 'data/tribunal.json';
  final file = File(targetPath);

  Map<String, dynamic> data = {'accusations': <String>[]};
  String raw = '';

  if (file.existsSync()) {
    raw = file.readAsStringSync();
    if (raw.trim().isNotEmpty) {
      data = jsonDecode(raw) as Map<String, dynamic>;
    }
  } else {
    print('ℹ️ $targetPath n\'existait pas, il va être créé.');
  }

  final existing = ((data['accusations'] as List?) ?? [])
      .map((e) => e.toString().trim())
      .where((e) => e.isNotEmpty)
      .toList();

  final seen = existing.map(_normalize).toSet();

  print('📦 Existant dans $targetPath : ${existing.length} accusations');
  print('🌐 Récupération en ligne de $targetNewAccusations accusations...');

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  List<String> fetched = [];
  try {
    fetched = await _fetchAccusationsFromInternet(client, targetNewAccusations);
  } finally {
    client.close(force: true);
  }

  final added = <String>[];
  for (final text in fetched) {
    if (added.length >= targetNewAccusations) break;
    final norm = _normalize(text);
    if (norm.isEmpty || seen.contains(norm)) continue;
    seen.add(norm);
    added.add(text);
  }

  if (added.isEmpty) {
    print('ℹ️ Aucune nouvelle accusation ajoutée. Fichier inchangé.');
    return;
  }

  if (raw.isNotEmpty) {
    final backupPath = targetPath.replaceFirst('.json', '.backup.json');
    File(backupPath).writeAsStringSync(raw);
    print('💾 Sauvegarde créée : $backupPath');
  }

  final merged = [...existing, ...added];
  final updatedData = {
    ...data,
    'accusations': merged,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('➕ Nouvelles accusations ajoutées : ${added.length}');
  print('✅ Total final dans $targetPath : ${merged.length} accusations');
}