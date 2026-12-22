import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre de NOUVEAUX défis à ajouter par niveau à chaque exécution.
const int targetNewFacile = 0;
const int targetNewMoyen = 0;
const int targetNewDifficile = 100;

final _rand = Random();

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

/// Récupère des défis (dare) en ligne puis les traduit en français.
Future<List<String>> _fetchFromInternet(
  HttpClient client,
  int needed, {
  String endpoint = 'dare',
}) async {
  final results = <String>[];
  int failedApi = 0;
  int failedTranslations = 0;

  try {
    for (int i = 0; i < needed * 3 && results.length < needed; i++) {
      await Future.delayed(const Duration(milliseconds: 600));
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/$endpoint');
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
      results.add(qFr);
    }
  } catch (e) {
    print('⚠️ Erreur réseau : $e');
  }
  return results;
}

Future<void> main(List<String> args) async {
  String targetPath = 'data/quitte_ou_double.json';
  String? onlyLevel;

  for (final a in args) {
    if (a.startsWith('--only=')) {
      onlyLevel = a.split('=').last.trim().toLowerCase();
    } else if (a.endsWith('.json')) {
      targetPath = a;
    }
  }

  final file = File(targetPath);
  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final int wantFacile = onlyLevel == null
      ? targetNewFacile
      : (onlyLevel == 'facile' ? 100 : 0);
  final int wantMoyen = onlyLevel == null
      ? targetNewMoyen
      : (onlyLevel == 'moyen' ? 100 : 0);
  final int wantDifficile = onlyLevel == null
      ? targetNewDifficile
      : (onlyLevel == 'difficile' ? 100 : 0);
  final int totalNeeded = wantFacile + wantMoyen + wantDifficile;

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;

  final facile = ((data['facile'] as List?) ?? [])
      .map((e) => e.toString().trim())
      .where((e) => e.isNotEmpty)
      .toList();
  final moyen = ((data['moyen'] as List?) ?? [])
      .map((e) => e.toString().trim())
      .where((e) => e.isNotEmpty)
      .toList();
  final difficile = ((data['difficile'] as List?) ?? [])
      .map((e) => e.toString().trim())
      .where((e) => e.isNotEmpty)
      .toList();

  final seen = <String>{
    ...facile.map(_normalize),
    ...moyen.map(_normalize),
    ...difficile.map(_normalize),
  };

  print(
    '📦 Existant : ${facile.length} facile • ${moyen.length} moyen • ${difficile.length} difficile',
  );
  print('🌐 Récupération en ligne de $totalNeeded nouveaux défis...');

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  List<String> fetchedAll = [];
  try {
    fetchedAll = await _fetchFromInternet(client, totalNeeded);
  } finally {
    client.close(force: true);
  }

  fetchedAll.shuffle(_rand);

  int addToPool(List<String> pool, int target) {
    int added = 0;
    while (added < target && fetchedAll.isNotEmpty) {
      final candidate = fetchedAll.removeLast().trim();
      final norm = _normalize(candidate);
      if (norm.isEmpty || seen.contains(norm)) continue;
      seen.add(norm);
      pool.add(candidate);
      added++;
    }
    return added;
  }

  final addedFacile = addToPool(facile, wantFacile);
  final addedMoyen = addToPool(moyen, wantMoyen);
  final addedDifficile = addToPool(difficile, wantDifficile);

  if (addedFacile == 0 && addedMoyen == 0 && addedDifficile == 0) {
    print('ℹ️ Aucun nouveau défi ajouté. Fichier inchangé.');
    return;
  }

  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  final updatedData = {
    ...data,
    'facile': facile,
    'moyen': moyen,
    'difficile': difficile,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('💾 Sauvegarde créée : $backupPath');
  print(
    '➕ Ajoutés : +$addedFacile facile • +$addedMoyen moyen • +$addedDifficile difficile',
  );
  print(
    '✅ Total final : ${facile.length} facile • ${moyen.length} moyen • ${difficile.length} difficile',
  );
}