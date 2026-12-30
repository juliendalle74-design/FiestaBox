import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre de défis UNIQUES par jour dans chaque fichier saison.
const int challengesPerDay = 20;

final _rand = Random();

class _SeasonWindow {
  final String key;
  final int startMonth;
  final int startDay;
  final int endMonth;
  final int endDay;
  final bool wrapsYear;

  const _SeasonWindow({
    required this.key,
    required this.startMonth,
    required this.startDay,
    required this.endMonth,
    required this.endDay,
    this.wrapsYear = false,
  });
}

/// Fenêtres alignées sur `SeasonManager.jsonKeyForSeason` et `daysRemaining`.
const List<_SeasonWindow> _windows = [
  _SeasonWindow(key: 'noel', startMonth: 12, startDay: 1, endMonth: 12, endDay: 28),
  _SeasonWindow(key: 'nouvel_an', startMonth: 12, startDay: 29, endMonth: 1, endDay: 5, wrapsYear: true),
  _SeasonWindow(key: 'aurore_hivernale', startMonth: 12, startDay: 1, endMonth: 12, endDay: 31),
  _SeasonWindow(key: 'sports_hiver', startMonth: 1, startDay: 1, endMonth: 1, endDay: 31),
  _SeasonWindow(key: 'nouvel_an_chinois', startMonth: 1, startDay: 20, endMonth: 2, endDay: 5),
  _SeasonWindow(key: 'saint_valentin', startMonth: 2, startDay: 6, endMonth: 2, endDay: 16),
  _SeasonWindow(key: 'carnaval_mardi_gras', startMonth: 2, startDay: 17, endMonth: 2, endDay: 28),
  _SeasonWindow(key: 'saint_patrick', startMonth: 3, startDay: 14, endMonth: 3, endDay: 20),
  _SeasonWindow(key: 'printemps_cerisier', startMonth: 3, startDay: 1, endMonth: 4, endDay: 30),
  _SeasonWindow(key: 'paques', startMonth: 4, startDay: 1, endMonth: 4, endDay: 20),
  _SeasonWindow(key: 'fete_travail', startMonth: 5, startDay: 1, endMonth: 5, endDay: 5),
  _SeasonWindow(key: 'fete_meres', startMonth: 5, startDay: 20, endMonth: 5, endDay: 31),
  _SeasonWindow(key: 'fete_peres', startMonth: 6, startDay: 14, endMonth: 6, endDay: 18),
  _SeasonWindow(key: 'fete_musique', startMonth: 6, startDay: 19, endMonth: 6, endDay: 23),
  _SeasonWindow(key: 'ete_plage', startMonth: 6, startDay: 1, endMonth: 8, endDay: 31),
  _SeasonWindow(key: 'automne_citrouilles', startMonth: 9, startDay: 1, endMonth: 11, endDay: 30),
  _SeasonWindow(key: 'halloween_nuit', startMonth: 10, startDay: 20, endMonth: 11, endDay: 2),
  _SeasonWindow(key: 'thanksgiving', startMonth: 11, startDay: 20, endMonth: 11, endDay: 28),
];

/// Sources Internet par saison.
/// OpenTDB categories:
/// 9 = Culture Générale, 11 = Film, 12 = Musique, 17 = Science/Nature,
/// 20 = Mythologie, 21 = Sports, 22 = Géographie, 23 = Histoire, 27 = Animaux
const Map<String, Map<String, dynamic>> _seasonSources = {
  'noel': {'type': 'mixed', 'category': 9, 'endpoint': 'dare', 'prefix': '🎄 '},
  'nouvel_an': {'type': 'mixed', 'category': 23, 'endpoint': 'truth', 'prefix': '🎆 '},
  'aurore_hivernale': {'type': 'mixed', 'category': 22, 'endpoint': 'truth', 'prefix': '🌌 '},
  'sports_hiver': {'type': 'mixed', 'category': 21, 'endpoint': 'dare', 'prefix': '🎿 '},
  'nouvel_an_chinois': {'type': 'mixed', 'category': 20, 'endpoint': 'dare', 'prefix': '🏮 '},
  'saint_valentin': {'type': 'tod', 'endpoint': 'truth', 'prefix': '❤️ '},
  'carnaval_mardi_gras': {'type': 'tod', 'endpoint': 'dare', 'prefix': '🎭 '},
  'saint_patrick': {'type': 'mixed', 'category': 22, 'endpoint': 'dare', 'prefix': '☘️ '},
  'printemps_cerisier': {'type': 'mixed', 'category': 17, 'endpoint': 'truth', 'prefix': '🌸 '},
  'paques': {'type': 'mixed', 'category': 27, 'endpoint': 'dare', 'prefix': '🥚 '},
  'fete_travail': {'type': 'mixed', 'category': 9, 'endpoint': 'truth', 'prefix': '🌿 '},
  'fete_meres': {'type': 'tod', 'endpoint': 'truth', 'prefix': '💐 '},
  'fete_peres': {'type': 'mixed', 'category': 21, 'endpoint': 'truth', 'prefix': '🏆 '},
  'fete_musique': {'type': 'opentdb', 'category': 12, 'prefix': '🎵 '},
  'ete_plage': {'type': 'mixed', 'category': 22, 'endpoint': 'dare', 'prefix': '☀️ '},
  'automne_citrouilles': {'type': 'mixed', 'category': 11, 'endpoint': 'truth', 'prefix': '🍂 '},
  'halloween_nuit': {'type': 'mixed', 'category': 11, 'endpoint': 'dare', 'prefix': '🎃 '},
  'thanksgiving': {'type': 'mixed', 'category': 9, 'endpoint': 'truth', 'prefix': '🦃 '},
};

String _normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[éèêë]'), 'e')
    .replaceAll(RegExp(r'[àâä]'), 'a')
    .replaceAll(RegExp(r'[îï]'), 'i')
    .replaceAll(RegExp(r'[ôö]'), 'o')
    .replaceAll(RegExp(r'[ùûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll(RegExp(r'[^a-z0-9]'), '');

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

int _spanDaysForWindow(_SeasonWindow w, int year) {
  final start = DateTime(year, w.startMonth, w.startDay);
  final endYear = w.wrapsYear ? year + 1 : year;
  final end = DateTime(endYear, w.endMonth, w.endDay);
  return max(0, end.difference(start).inDays);
}

/// Traduit anglais -> français via MyMemory.
/// Refuse si la traduction échoue, est identique à l'anglais, ou dépasse la limite API.
Future<String?> _translateToFrench(HttpClient client, String text) async {
  try {
    await Future.delayed(const Duration(milliseconds: 280));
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

/// Récupère des QUIZ depuis OpenTDB et les traduit en français.
Future<List> _fetchOpenTdb(
  HttpClient client,
  int categoryId,
  int amount,
  String prefix,
  Set<String> seen,
) async {
  final results = <Map<String, dynamic>>[];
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

      final fullText = '$prefix$qFr';
      final norm = _normalize(fullText);
      if (norm.isEmpty || seen.contains(norm)) continue;
      seen.add(norm);

      results.add({
        'type': 'QUIZ',
        'text': fullText,
        'sips': 2 + _rand.nextInt(2), // 2 ou 3
      });
    }
  } catch (_) {}
  return results;
}

/// Récupère des DÉFI / VOTE depuis Truth or Dare API et les traduit en français.
Future<List> _fetchTruthOrDare(
  HttpClient client,
  String endpoint,
  int needed,
  String prefix,
  Set<String> seen,
) async {
  final results = <Map<String, dynamic>>[];
  final cardType = endpoint == 'truth' ? 'VOTE' : 'DÉFI';
  try {
    for (int i = 0; i < needed * 3 && results.length < needed; i++) {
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

      final fullText = '$prefix$qFr';
      final norm = _normalize(fullText);
      if (norm.isEmpty || seen.contains(norm)) continue;
      seen.add(norm);

      results.add({
        'type': cardType,
        'text': fullText,
        'sips': 2 + _rand.nextInt(2), // 2 ou 3
      });
    }
  } catch (_) {}
  return results;
}

/// Écrit exactement au format compact sur 1 ligne :
/// { "id": "nouvel_an_j1_7", "type": "QUIZ", "text": "...", "sips": 3 }
String _formatSeasonJson(Map<String, List<Map<String, dynamic>>> byDay) {
  final sb = StringBuffer();
  sb.writeln('{');
  sb.writeln('  "by_day": {');

  final dayKeys = byDay.keys.toList();
  for (var di = 0; di < dayKeys.length; di++) {
    final dayKey = dayKeys[di];
    final cards = byDay[dayKey]!;
    sb.writeln('    "$dayKey": [');

    for (var ci = 0; ci < cards.length; ci++) {
      final c = cards[ci];
      final idJson = jsonEncode(c['id']);
      final typeJson = jsonEncode(c['type']);
      final textJson = jsonEncode(c['text']);
      final sips = c['sips'];
      final comma = ci < cards.length - 1 ? ',' : '';
      sb.writeln('      { "id": $idJson, "type": $typeJson, "text": $textJson, "sips": $sips }$comma');
    }

    final dayComma = di < dayKeys.length - 1 ? ',' : '';
    sb.writeln('    ]$dayComma');
  }

  sb.writeln('  }');
  sb.writeln('}');
  return sb.toString();
}

Future<void> main(List<String> args) async {
  final outputDir = args.isNotEmpty ? args[0] : 'data/saisons';
  final onlySeason = args.length > 1 ? args[1] : null; // Ex: nouvel_an
  final year = DateTime.now().year;

  Directory(outputDir).createSync(recursive: true);
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);

  try {
    for (final window in _windows) {
      if (onlySeason != null && window.key != onlySeason) continue;

      final outFile = File('$outputDir/${window.key}.json');
      final existingByDay = <String, List<Map<String, dynamic>>>{};
      final seen = <String>{};

      // Recharge l'existant pour ne jamais dupliquer ni écraser les cartes déjà traduites
      if (outFile.existsSync()) {
        try {
          final decoded = jsonDecode(outFile.readAsStringSync());
          if (decoded is Map && decoded['by_day'] is Map) {
            final byDayMap = decoded['by_day'] as Map;
            for (final entry in byDayMap.entries) {
              final dayKey = entry.key.toString();
              final list = (entry.value as List)
                  .whereType<Map<String, dynamic>>()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList();
              for (final card in list) {
                final norm = _normalize((card['text'] ?? '').toString());
                if (norm.isNotEmpty) seen.add(norm);
              }
              existingByDay[dayKey] = list;
            }
          }
        } catch (_) {}
      }

      final span = _spanDaysForWindow(window, year);
      final src = _seasonSources[window.key]!;
      final prefix = src['prefix'] as String;
      final srcType = src['type'] as String;

      print('🌐 Saison "${window.key}" (0 à $span jours)...');

      for (var d = 0; d <= span; d++) {
        final dayKey = '$d';
        final dayCards = existingByDay[dayKey] ?? <Map<String, dynamic>>[];
        final missing = challengesPerDay - dayCards.length;
        if (missing <= 0) continue;

        final fetched = <Map<String, dynamic> >[];
        if (srcType == 'opentdb') {
  fetched.addAll((await _fetchOpenTdb(
    client,
    src['category'] as int,
    missing,
    prefix,
    seen,
  )).cast<Map<String, dynamic>>());
} else if (srcType == 'tod') {
  fetched.addAll((await _fetchTruthOrDare(
    client,
    src['endpoint'] as String,
    missing,
    prefix,
    seen,
  )).cast<Map<String, dynamic>>());
} else {
  final half = (missing / 2).ceil();
  fetched.addAll((await _fetchOpenTdb(
    client,
    src['category'] as int,
    half,
    prefix,
    seen,
  )).cast<Map<String, dynamic>>());
  final remaining = missing - fetched.length;
  if (remaining > 0) {
    fetched.addAll((await _fetchTruthOrDare(
      client,
      src['endpoint'] as String,
      remaining,
      prefix,
      seen,
    )).cast<Map<String, dynamic>>());
  }
}

        for (final card in fetched) {
          if (dayCards.length >= challengesPerDay) break;
          dayCards.add({
            'id': '${window.key}_j${d}_${dayCards.length + 1}',
            'type': card['type'],
            'text': card['text'],
            'sips': card['sips'],
          });
        }

        existingByDay[dayKey] = dayCards;
        stdout.writeln('  Jour $d : ${dayCards.length}/$challengesPerDay cartes');
      }

      outFile.writeAsStringSync(_formatSeasonJson(existingByDay));
      print('✅ Sauvegardé : ${outFile.path}');
    }
  } finally {
    client.close(force: true);
  }
}