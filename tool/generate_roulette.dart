import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre exact de NOUVEAUX défis à ajouter à chaque exécution.
const int targetNewChallenges = 200;

/// Part maximum de défis "voix" dans le nouveau lot (0.10 = 10%).
const double maxVoiceRatio = 0.10;

/// Palette de couleurs utilisée pour les nouvelles cases.
const List<String> _palette = [
  '#E11D48',
  '#7C3AED',
  '#0EA5E9',
  '#F59E0B',
  '#10B981',
  '#EC4899',
  '#DC2626',
  '#14B8A6',
  '#6366F1',
  '#F97316',
];

final _rand = Random();

/// Nettoie les entités HTML issues de Google Translate (ex: &#160;).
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

bool _isVoice(Map<String, dynamic> s) {
  final text = '${s['label'] ?? ''} ${s['detail'] ?? ''}'.toUpperCase();
  final emoji = (s['emoji'] ?? '').toString().trim();
  return emoji == '🎤' ||
      text.contains('VOIX') ||
      text.contains('ACCENT') ||
      text.contains('CHANT') ||
      text.contains('IMITE');
}

String _keyOf(Map<String, dynamic> s) {
  return '${(s['label'] ?? '').toString().trim().toUpperCase()}|'
      '${(s['detail'] ?? '').toString().trim().toUpperCase()}';
}

String _randomColor() => _palette[_rand.nextInt(_palette.length)];

/// Traduit un texte anglais -> français via Google Translate (évite le HTTP 429 de MyMemory).
Future<String?> _translateToFrench(HttpClient client, String text) async {
  try {
    await Future.delayed(const Duration(milliseconds: 0));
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
    final translated = _cleanHtmlEntities(buffer.toString());
    if (translated.isEmpty || translated.toLowerCase() == text.toLowerCase()) {
      return null;
    }
    return translated;
  } catch (e) {
    print('⚠️ Erreur traduction : $e');
    return null;
  }
}

/// Récupère des idées de défis / questions sur Internet ET les traduit en français.
Future<List<Map<String, dynamic>>> _fetchFromInternet(int needed) async {
  final results = <Map<String, dynamic>>[];
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  int failedApi = 0;
  int failedTranslations = 0;

  const endpoints = [
    ('dare', 'DÉFI', '🎲'),
    ('truth', 'VÉRITÉ', '🔥'),
  ];

  try {
    for (int attempt = 0;
        attempt < needed * 3 && results.length < needed;
        attempt++) {
      await Future.delayed(const Duration(milliseconds: 0));
      final ep = endpoints[attempt % endpoints.length];
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/${ep.$1}');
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

      // 2 à 4 gorgées si le joueur refuse le défi ou la vérité
      final sips = 2 + _rand.nextInt(3);

      results.add({
        'label': ep.$2,
        'detail': questionFr,
        'color': _randomColor(),
        'emoji': ep.$3,
        'sips': sips,
      });
    }
  } catch (e) {
    print('⚠️ Erreur réseau : $e');
  } finally {
    client.close(force: true);
  }

  return results;
}

Future<void> main(List<String> args) async {
  final targetPath = args.isNotEmpty ? args.first : 'data/roulette.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;
  final rawSlices = data['slices'];
  final List<Map<String, dynamic>> existingSlices = rawSlices is List
      ? rawSlices
          .whereType()
          .map((e) => Map<String, dynamic>.from(e))
          .toList()
      : [];

  final existingKeys = existingSlices.map(_keyOf).toSet();
  final maxVoiceAllowed = max(1, (targetNewChallenges * maxVoiceRatio).round());
  int voiceAdded = 0;

  print('📦 Existant dans $targetPath : ${existingSlices.length} cases');
  print('🌐 Récupération 100% en ligne de $targetNewChallenges nouveaux défis...');

  final fetched = await _fetchFromInternet(targetNewChallenges);

  final added = <Map<String, dynamic>>[];
  for (final c in fetched) {
    if (added.length >= targetNewChallenges) break;
    final key = _keyOf(c);
    if (existingKeys.contains(key)) continue;

    if (_isVoice(c)) {
      if (voiceAdded >= maxVoiceAllowed) continue;
      voiceAdded++;
    }

    existingKeys.add(key);
    added.add(c);
  }

  if (added.isEmpty) {
    print('ℹ️ Aucun nouveau défi ajouté. Fichier inchangé.');
    return;
  }

  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  final merged = [...existingSlices, ...added];
  final updatedData = {
    ...data,
    'slices': merged,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('💾 Sauvegarde créée : $backupPath');
  print(
    '➕ Nouveaux défis ajoutés : ${added.length} (dont $voiceAdded défi(s) voix)',
  );
  print('✅ Total final dans $targetPath : ${merged.length} cases');
}