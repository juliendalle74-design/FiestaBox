import 'dart:convert';
import 'dart:io';
import 'dart:math';

const int targetCount = 250;
const String outputPath = 'assets/data/noblp.json';

class _ArtistSeed {
  final String query;
  final String fallbackCategory;

  const _ArtistSeed(this.query, this.fallbackCategory);
}

const List<_ArtistSeed> artistQueries = [
  _ArtistSeed('Jean-Jacques Goldman', 'Variété FR'),
  _ArtistSeed('Céline Dion', 'Variété FR'),
  _ArtistSeed('Johnny Hallyday', 'Rock / Chanson'),
  _ArtistSeed('Indochine', 'Rock / Chanson'),
  _ArtistSeed('Mylène Farmer', 'Pop / Urbain'),
  _ArtistSeed('Claude François', 'Variété FR'),
  _ArtistSeed('Daniel Balavoine', 'Variété FR'),
  _ArtistSeed('Téléphone', 'Rock / Chanson'),
  _ArtistSeed('Michel Sardou', 'Variété FR'),
  _ArtistSeed('Renaud', 'Rock / Chanson'),
  _ArtistSeed('Francis Cabrel', 'Variété FR'),
  _ArtistSeed('Alain Souchon', 'Variété FR'),
  _ArtistSeed('Charles Aznavour', 'Variété FR'),
  _ArtistSeed('Joe Dassin', 'Variété FR'),
  _ArtistSeed('France Gall', 'Variété FR'),
  _ArtistSeed('Michel Berger', 'Variété FR'),
  _ArtistSeed('Stromae', 'Électro / Soirée'),
  _ArtistSeed('Orelsan', 'Rap FR'),
  _ArtistSeed('Aya Nakamura', 'Pop / Urbain'),
  _ArtistSeed('Angèle', 'Pop / Urbain'),
  _ArtistSeed('Soprano', 'Rap FR'),
  _ArtistSeed('Gims', 'Pop / Urbain'),
  _ArtistSeed('Black M', 'Rap FR'),
  _ArtistSeed('Dadju', 'Pop / Urbain'),
  _ArtistSeed('Vianney', 'Pop / Urbain'),
  _ArtistSeed('Louane', 'Pop / Urbain'),
  _ArtistSeed('Clara Luciani', 'Pop / Urbain'),
  _ArtistSeed('Juliette Armanet', 'Pop / Urbain'),
  _ArtistSeed('Zaz', 'Variété FR'),
  _ArtistSeed('Kendji Girac', 'Pop / Urbain'),
  _ArtistSeed('Amir', 'Pop / Urbain'),
  _ArtistSeed('Slimane', 'Variété FR'),
  _ArtistSeed('Vitaa', 'Pop / Urbain'),
  _ArtistSeed('Shy\'m', 'Pop / Urbain'),
  _ArtistSeed('M. Pokora', 'Pop / Urbain'),
  _ArtistSeed('Ninho', 'Rap FR'),
  _ArtistSeed('Jul', 'Rap FR'),
  _ArtistSeed('PNL', 'Rap FR'),
  _ArtistSeed('Nekfeu', 'Rap FR'),
  _ArtistSeed('Damso', 'Rap FR'),
  _ArtistSeed('Lomepal', 'Rap FR'),
  _ArtistSeed('Bigflo et Oli', 'Rap FR'),
  _ArtistSeed('Kyo', 'Rock / Chanson'),
  _ArtistSeed('Tryo', 'Rock / Chanson'),
  _ArtistSeed('Zebda', 'Rock / Chanson'),
  _ArtistSeed('Louise Attaque', 'Rock / Chanson'),
  _ArtistSeed('Mickey 3D', 'Rock / Chanson'),
  _ArtistSeed('Calogero', 'Variété FR'),
  _ArtistSeed('Florent Pagny', 'Variété FR'),
  _ArtistSeed('Patrick Bruel', 'Variété FR'),
  _ArtistSeed('Pascal Obispo', 'Variété FR'),
  _ArtistSeed('Zazie', 'Variété FR'),
  _ArtistSeed('Christophe Maé', 'Variété FR'),
  _ArtistSeed('Bénabar', 'Variété FR'),
  _ArtistSeed('Ben Mazué', 'Variété FR'),
  _ArtistSeed('Grand Corps Malade', 'Rock / Chanson'),
  _ArtistSeed('Édith Piaf', 'Variété FR'),
  _ArtistSeed('Serge Gainsbourg', 'Variété FR'),
  _ArtistSeed('Georges Brassens', 'Variété FR'),
  _ArtistSeed('Jacques Brel', 'Variété FR'),
  _ArtistSeed('NTM', 'Rap FR'),
  _ArtistSeed('IAM', 'Rap FR'),
  _ArtistSeed('MC Solaar', 'Rap FR'),
  _ArtistSeed('Rohff', 'Rap FR'),
  _ArtistSeed('Booba', 'Rap FR'),
  _ArtistSeed('SCH', 'Rap FR'),
  _ArtistSeed('PLK', 'Rap FR'),
  _ArtistSeed('Pomme', 'Pop / Urbain'),
  _ArtistSeed('Zaho de Sagazan', 'Pop / Urbain'),
  _ArtistSeed('Yseult', 'Pop / Urbain'),
  _ArtistSeed('Eddy de Pretto', 'Pop / Urbain'),
];

final Random _rand = Random();

Future<dynamic> _getJson(HttpClient client, Uri uri) async {
  try {
    final req = await client.getUrl(uri).timeout(const Duration(seconds: 8));
    req.headers.set('User-Agent', 'FiestaBoxGenerator/1.2');
    final res = await req.close().timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return null;
    final body = await res.transform(utf8.decoder).join();
    return jsonDecode(body);
  } catch (_) {
    return null;
  }
}

bool _isNoiseTitle(String title) {
  final lower = title.toLowerCase();
  return lower.contains('karaoke') ||
      lower.contains('instrumental') ||
      lower.contains('tribute') ||
      lower.contains('remix') ||
      lower.contains('backing track');
}

String _resolveCategory(String rawGenre, String fallbackCategory) {
  final g = rawGenre.toLowerCase();
  if (g.contains('rap') || g.contains('hip-hop') || g.contains('hip hop')) {
    return 'Rap FR';
  }
  if (g.contains('electro') ||
      g.contains('electronic') ||
      g.contains('dance') ||
      g.contains('house')) {
    return 'Électro / Soirée';
  }
  if (g.contains('rock') || g.contains('alternative') || g.contains('punk')) {
    return 'Rock / Chanson';
  }
  if (g.contains('pop') || g.contains('r&b') || g.contains('soul')) {
    return 'Pop / Urbain';
  }
  if (g.contains('french pop') ||
      g.contains('chanson') ||
      g.contains('variété')) {
    return 'Variété FR';
  }
  return fallbackCategory;
}

Future<String?> _fetchLyrics(
  HttpClient client,
  String artist,
  String title,
) async {
  final directUri = Uri.https('lrclib.net', '/api/get', {
    'artist_name': artist,
    'track_name': title,
  });
  final direct = await _getJson(client, directUri);
  if (direct is Map<String, dynamic>) {
    final plain = (direct['plainLyrics'] as String?)?.trim();
    if (plain != null && plain.isNotEmpty) return plain;
  }

  final searchUri = Uri.https('lrclib.net', '/api/search', {
    'q': '$artist $title',
  });
  final results = await _getJson(client, searchUri);
  if (results is List) {
    for (final item in results) {
      if (item is Map<String, dynamic>) {
        final plain = (item['plainLyrics'] as String?)?.trim();
        if (plain != null && plain.length >= 120) return plain;
      }
    }
  }
  return null;
}

({String start, String missing})? _pickLyricPair(String plainLyrics) {
  final lines = plainLyrics
      .split('\n')
      .map((l) => l.trim())
      .where((l) =>
          l.length >= 15 &&
          l.length <= 80 &&
          !l.startsWith('[') &&
          !l.startsWith('(') &&
          !l.contains('http') &&
          !l.contains('©'))
      .toList();

  if (lines.length < 5) return null;

  final minIdx = lines.length > 8 ? 2 : 0;
  final maxIdx = lines.length - 3;
  final idx = minIdx + _rand.nextInt(maxIdx - minIdx + 1);

  final start = '${lines[idx]}\n${lines[idx + 1]}';
  final missing = lines[idx + 2];

  if (missing.split(RegExp(r'\s+')).length < 3) return null;
  if (start.toLowerCase().contains(missing.toLowerCase())) return null;

  return (start: start, missing: missing);
}

String _normalizeKey(String artist, String title) =>
    '${artist.toLowerCase().trim()}||${title.toLowerCase().trim()}';

Future<void> main() async {
  final file = File(outputPath);
  if (!await file.parent.exists()) {
    await file.parent.create(recursive: true);
  }

  // Mode remplacement : on repart d'un catalogue vierge et on écrase outputPath.
  final List<Map<String, dynamic>> entries = [];
  final Set<String> seen = {};
  final Map<String, int> categoryCounts = {};

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  const encoder = JsonEncoder.withIndent('  ');

  final shuffledArtists = List<_ArtistSeed>.from(artistQueries)..shuffle(_rand);
  int writtenSinceSave = 0;

  for (final seed in shuffledArtists) {
    if (entries.length >= targetCount) break;

    stdout.writeln('🔎 Recherche : ${seed.query} (${seed.fallbackCategory})...');
    final itunesUri = Uri.https('itunes.apple.com', '/search', {
      'term': seed.query,
      'country': 'FR',
      'media': 'music',
      'entity': 'song',
      'limit': '25',
    });

    final itunesData = await _getJson(client, itunesUri);
    final results = (itunesData is Map<String, dynamic>
            ? itunesData['results'] as List<dynamic>?
            : null) ??
        const [];

    for (final rawTrack in results) {
      if (entries.length >= targetCount) break;
      if (rawTrack is! Map<String, dynamic>) continue;

      final artist = (rawTrack['artistName'] as String?)?.trim() ?? '';
      var title = (rawTrack['trackName'] as String?)?.trim() ?? '';
      final rawGenre = (rawTrack['primaryGenreName'] as String?)?.trim() ?? '';
      if (artist.isEmpty || title.isEmpty || _isNoiseTitle(title)) continue;

      title = title.replaceAll(RegExp(r'\s*\(.*?\)\s*$'), '').trim();
      title = title
          .replaceAll(
            RegExp(r'\s*-\s*(Remaster|Live|Acoustic).*$', caseSensitive: false),
            '',
          )
          .trim();
      if (title.isEmpty) continue;

      final key = _normalizeKey(artist, title);
      if (seen.contains(key)) continue;

      final lyrics = await _fetchLyrics(client, artist, title);
      if (lyrics == null) continue;

      final pair = _pickLyricPair(lyrics);
      if (pair == null) continue;

      final category = _resolveCategory(rawGenre, seed.fallbackCategory);
      seen.add(key);
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;

      entries.add({
        'artist': artist,
        'title': title,
        'query': '$artist $title',
        'category': category,
        'start': pair.start,
        'missing': pair.missing,
        'sips': _rand.nextInt(2) + 2,
      });
      writtenSinceSave++;

      stdout.writeln(
        '  ✅ [${entries.length}/$targetCount] [$category] $artist — $title',
      );

      if (writtenSinceSave >= 15) {
        await file.writeAsString('${encoder.convert(entries)}\n', encoding: utf8);
        writtenSinceSave = 0;
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  client.close(force: true);
  await file.writeAsString('${encoder.convert(entries)}\n', encoding: utf8);

  stdout.writeln('\n🎉 Terminé ! ${entries.length} chansons écrites dans $outputPath.');
  for (final e in categoryCounts.entries) {
    stdout.writeln('  • ${e.key}: ${e.value}');
  }
}