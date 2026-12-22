import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre exact de NOUVEAUX défis à ajouter à chaque exécution.
const int targetNewChallenges = 100;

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

/// Traduit un texte anglais -> français via l'API publique gratuite MyMemory.
Future<String> _translateToFrench(HttpClient client, String text) async {
  try {
    final uri = Uri.https('api.mymemory.translated.net', '/get', {
      'q': text,
      'langpair': 'en|fr',
    });
    final req = await client.getUrl(uri);
    final res = await req.close();
    if (res.statusCode != 200) return text;

    final body = await res.transform(utf8.decoder).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final translated =
        (json['responseData']?['translatedText'] ?? '').toString().trim();
    if (translated.isEmpty) return text;
    return translated;
  } catch (_) {
    return text;
  }
}

/// Récupère des idées de défis / questions sur Internet ET les traduit en français.
Future<List> _fetchFromInternet(int needed) async {
  final results = <Map<String, dynamic>>[];
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);

  const endpoints = [
    ('dare', 'DÉFI', '🎲'),
    ('truth', 'VÉRITÉ', '🔥'),
  ];

  try {
    for (int attempt = 0;
        attempt < needed * 2 && results.length < needed;
        attempt++) {
      final ep = endpoints[attempt % endpoints.length];
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/${ep.$1}');
      final req = await client.getUrl(uri);
      final res = await req.close();
      if (res.statusCode != 200) continue;

      final body = await res.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final questionEn = (json['question'] ?? '').toString().trim();
      if (questionEn.isEmpty) continue;

      final questionFr = await _translateToFrench(client, questionEn);

      results.add({
        'label': ep.$2,
        'detail': questionFr,
        'color': _randomColor(),
        'emoji': ep.$3,
      });
    }
  } catch (_) {
    // Pas de réseau ou limite API : le générateur dynamique français prend le relais
  } finally {
    client.close(force: true);
  }

  return results;
}

/// Génère des cases variées dynamiquement en français pour garantir
/// d'atteindre la target de 100 nouveaux défis.
List<Map<String, dynamic>> _generateDynamicBatch(int count) {
  const sips = [1, 2, 3, 4, 5];
  const targets = [
    'le joueur à ta gauche',
    'le joueur à ta droite',
    'la personne la plus jeune',
    'la personne qui a le plus grand téléphone',
    'le joueur en face de toi',
    'tout le monde sauf toi',
    'le dernier à lever la main',
    'la personne habillée le plus sombre',
    'celui ou celle qui a bu en dernier',
  ];
  const actions = [
    ('BOIS', '🍺', 'Bois {N} gorgée(s) sans poser le verre.'),
    ('DONNE', '👉', 'Distribue {N} gorgée(s) à {T}.'),
    ('DUEL', '⚔️', 'Duel Pierre-Feuille-Ciseaux contre {T} : le perdant boit {N} gorgées.'),
    ('CIBLE', '🎯', '{T} boit {N} gorgée(s) tout de suite.'),
    ('EXPRESS', '⚡', 'Termine cette gorgée en 3 secondes ou prends {N} gorgées avec {T}.'),
    ('RÈGLE', '📜', 'Invente une règle avec {T} : celui qui la brise boit {N} gorgées.'),
    ('TOUS', '🍻', 'Santé générale : {T} boit {N} gorgée(s) !'),
    ('VOISINS', '↔️', 'Tes voisins et {T} trinquent et boivent {N} gorgée(s).'),
  ];

  final out = <Map<String, dynamic>>[];
  for (int i = 0; i < count * 3 && out.length < count; i++) {
    final action = actions[_rand.nextInt(actions.length)];
    final n = sips[_rand.nextInt(sips.length)];
    final target = targets[_rand.nextInt(targets.length)];

    final label = action.$1 == 'BOIS' || action.$1 == 'DONNE'
        ? '${action.$1} $n'
        : action.$1;
    final detail = action.$3
        .replaceAll('{N}', '$n')
        .replaceAll('{T}', target);

    out.add({
      'label': label,
      'detail': detail,
      'color': _randomColor(),
      'emoji': action.$2,
    });
  }
  return out;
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
  final existingSlices = ((data['slices'] as List?) ?? [])
      .whereType()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();

  final existingKeys = existingSlices.map(_keyOf).toSet();
  final maxVoiceAllowed = max(1, (targetNewChallenges * maxVoiceRatio).round());
  int voiceAdded = 0;

  print('📦 Existant dans $targetPath : ${existingSlices.length} cases');
  print('🌐 Recherche et traduction de $targetNewChallenges nouveaux défis...');

  final fetched = await _fetchFromInternet(targetNewChallenges);
  final candidates = <Map<String, dynamic>>[
    ...fetched,
    ..._generateDynamicBatch(targetNewChallenges * 2),
  ];

  final added = <Map<String, dynamic>>[];
  for (final c in candidates) {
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

  // Sauvegarde de sécurité avant ajout
  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  // Ajout SANS écraser les anciennes cases
  final merged = [...existingSlices, ...added];
  final updatedData = {
    ...data,
    'slices': merged,
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('💾 Sauvegarde créée : $backupPath');
  print('🌐 Récupérés depuis Internet : ${fetched.length}');
  print('➕ Nouveaux défis ajoutés : ${added.length} (dont $voiceAdded défi(s) voix)');
  print('✅ Total final dans $targetPath : ${merged.length} cases');
}