import 'dart:convert';
import 'dart:io';

/// Nombre de NOUVEAUX défis à ajouter par camp à chaque exécution.
const int targetNewCivilsLose = 200;
const int targetNewUndercoversLose = 200;

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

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

/// Récupère des défis (dare) en ligne puis les traduit en français.
Future<List<String>> _fetchFromInternet(HttpClient client, int needed) async {
  final results = <String>[];
  int failedApi = 0;
  int failedTranslations = 0;

  try {
    for (int i = 0; i < needed * 3 && results.length < needed; i++) {
      await Future.delayed(const Duration(milliseconds: 600));
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/dare');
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
  final targetPath =
      args.isNotEmpty ? args.first : 'data/undercover_defis.json';
  final file = File(targetPath);

  Map<String, dynamic> data = {
    'civils_lose': <String>[],
    'undercovers_lose': <String>[],
  };
  String raw = '';

  if (file.existsSync()) {
    raw = file.readAsStringSync();
    if (raw.trim().isNotEmpty) {
      data = jsonDecode(raw) as Map<String, dynamic>;
    }
  } else {
    print('ℹ️ $targetPath n\'existait pas, il va être créé.');
  }

  final civils = ((data['civils_lose'] as List?) ?? [])
      .map((e) => e.toString().trim())
      .where((e) => e.isNotEmpty)
      .toList();
  final undercovers = ((data['undercovers_lose'] as List?) ?? [])
      .map((e) => e.toString().trim())
      .where((e) => e.isNotEmpty)
      .toList();

  final seen = <String>{
    ...civils.map(_normalize),
    ...undercovers.map(_normalize),
  };

  final totalNeeded = targetNewCivilsLose + targetNewUndercoversLose;
  print(
    '📦 Existant : ${civils.length} civils_lose • ${undercovers.length} undercovers_lose',
  );
  print('🌐 Récupération en ligne de $totalNeeded nouveaux défis...');

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  List<String> fetched = [];
  try {
    fetched = await _fetchFromInternet(client, totalNeeded);
  } finally {
    client.close(force: true);
  }

  int addedCivils = 0;
  int addedUndercovers = 0;

  for (final defi in fetched) {
    final norm = _normalize(defi);
    if (norm.isEmpty || seen.contains(norm)) continue;
    seen.add(norm);

    if (addedCivils < targetNewCivilsLose) {
      civils.add('Les Civils doivent faire ce défi : $defi');
      addedCivils++;
    } else if (addedUndercovers < targetNewUndercoversLose) {
      undercovers.add('Les Undercovers doivent faire ce défi : $defi');
      addedUndercovers++;
    } else {
      break;
    }
  }

  if (addedCivils == 0 && addedUndercovers == 0) {
    print('ℹ️ Aucun nouveau défi ajouté. Fichier inchangé.');
    return;
  }

  if (raw.isNotEmpty) {
    final backupPath = targetPath.replaceFirst('.json', '.backup.json');
    File(backupPath).writeAsStringSync(raw);
    print('💾 Sauvegarde créée : $backupPath');
  }

  final updatedData = {
    ...data,
    'civils_lose': civils,
    'undercovers_lose': undercovers,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print(
    '➕ Ajoutés : +$addedCivils civils_lose • +$addedUndercovers undercovers_lose',
  );
  print(
    '✅ Total final : ${civils.length} civils_lose • ${undercovers.length} undercovers_lose',
  );
}