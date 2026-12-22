import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre exact de NOUVELLES paires à ajouter à chaque exécution.
const int targetNewPairs = 100;

final _rand = Random();

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

String _capitalize(String text) {
  final t = text.trim();
  if (t.isEmpty) return t;
  return t[0].toUpperCase() + t.substring(1);
}

/// Traduit via Google Translate (ex: fr -> en ou en -> fr).
Future<String?> _translate(
  HttpClient client,
  String text, {
  required String from,
  required String to,
}) async {
  try {
    await Future.delayed(const Duration(milliseconds: 250));
    final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
      'client': 'gtx',
      'sl': from,
      'tl': to,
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

/// Extrait le score de fréquence d'un mot retourné par Datamuse (ex: "f:12.34").
double _extractFrequency(Map item) {
  final tags = item['tags'];
  if (tags is! List) return 0.0;
  for (final t in tags) {
    final s = t.toString();
    if (s.startsWith('f:')) {
      return double.tryParse(s.substring(2)) ?? 0.0;
    }
  }
  return 0.0;
}

/// Vérifie que le mot est un nom commun selon Datamuse.
bool _isNoun(Map item) {
  final tags = item['tags'];
  if (tags is! List) return false;
  return tags.contains('n');
}

/// Évite les paires de mots de la même racine (ex: Trachées / Trachéale).
bool _tooSimilarSpelling(String a, String b) {
  final na = _normalize(a);
  final nb = _normalize(b);
  if (na == nb) return true;
  if (na.length >= 4 && nb.length >= 4) {
    if (na.startsWith(nb.substring(0, 4)) || nb.startsWith(na.substring(0, 4))) {
      return true;
    }
  }
  return false;
}

/// Récupère de nouvelles paires à partir des mots existants du JSON (100% du quotidien).
Future<List<Map<String, dynamic>>> _fetchPairsFromExisting(
  HttpClient client,
  List<Map<String, dynamic>> existing,
  int needed,
) async {
  final List<Map<String, dynamic>> results = [];
  int failedTranslations = 0;

  // On mélange les paires existantes pour varier les thèmes à chaque lancement
  final shuffledExisting = List<Map<String, dynamic>>.from(existing)
    ..shuffle(_rand);

  try {
    for (final item in shuffledExisting) {
      if (results.length >= needed) break;

      final seedFr = (item['civil'] ?? '').toString().trim();
      if (seedFr.isEmpty || seedFr.contains(' ')) continue;

      final rawTags = item['tags'];
      final List<String> tags = rawTags is List
          ? rawTags.map((e) => e.toString()).toList()
          : <String>[];

      // 1. Traduit le mot français existant -> anglais
      final seedEn = await _translate(client, seedFr, from: 'fr', to: 'en');
      if (seedEn == null || seedEn.contains(' ')) {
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

      // 2. Cherche via Datamuse des noms communs courants du même champ lexical
      await Future.delayed(const Duration(milliseconds: 350));
      final uri = Uri.https('api.datamuse.com', '/words', {
        'ml': seedEn,
        'md': 'pf', // p = type grammatical (nom/adj/verbe), f = fréquence d'usage
        'max': '20',
      });
      final req = await client.getUrl(uri);
      final res = await req.close();
      if (res.statusCode != 200) continue;

      final body = await res.transform(utf8.decoder).join();
      final list = jsonDecode(body);
      if (list is! List || list.isEmpty) continue;

      // Filtre : noms communs uniquement, simples, courants (fréquence >= 3.0)
      final candidates = list
          .whereType<Map<String, dynamic>>()
          .where((e) {
            final w = (e['word'] ?? '').toString().trim();
            if (w.isEmpty || w.contains(' ') || w.contains('-')) return false;
            if (w.toLowerCase() == seedEn.toLowerCase()) return false;
            if (!_isNoun(e)) return false;
            return _extractFrequency(e) >= 3.0;
          })
          .toList()
        ..shuffle(_rand);

      if (candidates.isEmpty) continue;

      // 3. Traduit le meilleur candidat -> français
      final candEn = (candidates.first['word'] ?? '').toString().trim();
      final candFr = await _translate(client, candEn, from: 'en', to: 'fr');
      if (candFr == null) {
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

      // Évite les mots composés ou trop similaires
      if (candFr.contains(' ') || _tooSimilarSpelling(seedFr, candFr)) continue;

      results.add(<String, dynamic>{
        'civil': _capitalize(seedFr),
        'undercover': _capitalize(candFr),
        'tags': tags.isNotEmpty ? tags : <String>['general'],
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

  if (existing.isEmpty) {
    print('❌ Aucune paire de base dans $targetPath pour générer la suite.');
    return;
  }

  final seenPairs = existing.map((e) {
    final c = _normalize((e['civil'] ?? '').toString());
    final u = _normalize((e['undercover'] ?? '').toString());
    return '$c|$u';
  }).toSet();

  final usedIds = existing.map((e) => (e['id'] ?? '').toString()).toSet();

  print('📦 Existant dans $targetPath : ${existing.length} paires');
  print('🌐 Génération de $targetNewPairs nouvelles paires (noms courants)...');

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  List<Map<String, dynamic>> fetched = [];
  try {
    fetched = await _fetchPairsFromExisting(client, existing, targetNewPairs);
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
      'tags': pair['tags'] ?? <String>['general'],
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