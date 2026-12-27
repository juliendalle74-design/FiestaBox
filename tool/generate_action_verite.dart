import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Nombre de NOUVELLES cartes ajoutées à chaque catégorie par exécution.
/// Mets à 0 si tu veux uniquement nettoyer ton fichier existant sans rien ajouter.
const int targetNewActions = 0;
const int targetNewTruths = 200;

/// Seuil de similarité (0.65 = 65 % de mots clés en commun => considéré comme doublon)
const double similarityThreshold = 0.65;

final _rand = Random();

const _stopWords = {
  'le', 'la', 'les', 'un', 'une', 'des', 'de', 'du', 'au', 'aux',
  'et', 'ou', 'en', 'à', 'a', 'pour', 'par', 'sur', 'dans', 'avec',
  'sans', 'qui', 'que', 'quoi', 'dont', 'où', 'ton', 'ta', 'tes',
  'son', 'sa', 'ses', 'tu', 'te', 'toi', 'vous', 'il', 'elle', 'on',
  'est', 'es', 'être', 'avoir', 'plus', 'moins', 'très', 'bien',
  'pendant', 'secondes', 'seconde', 'minute', 'minutes', 'tours', 'tour',
  'fois', 'joueur', 'personne', 'droite', 'gauche', 'face', 'table',
  'jeune', 'grande', 'grand', 'voisin', 'ici',
};

const _englishMarkers = {
  'the', 'you', 'your', 'what', 'when', 'where', 'which', 'who',
  'would', 'could', 'should', 'have', 'has', 'ever', 'with', 'from',
  'that', 'this', 'they', 'their', 'about', 'something', 'someone',
  'send', 'show', 'tell', 'make', 'dare', 'truth', 'crush', 'friend',
  'parents', 'never', 'always', 'most', 'worst', 'best', 'last',
  'time', 'say', 'saying', 'let', 'try', 'keep',
};

String _normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-zàâäéèêëïîôöùûüç0-9\s]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Extrait les mots clés d'une phrase (sans mots vides ni chiffres)
Set<String> _extractKeywords(String text) {
  final norm = _normalize(text);
  return norm
      .split(' ')
      .where((w) =>
          w.length >= 3 && !_stopWords.contains(w) && int.tryParse(w) == null)
      .toSet();
}

/// Détecte si un texte est encore en anglais ou contient une balise/contexte cassé
bool _isBadOrEnglish(String text) {
  if (text.trim().length < 10) return true;
  if (text.contains('<g ') || text.contains('/>')) return true;

  final lower = text.toLowerCase();
  if (lower.contains('discord') ||
      lower.contains('sur ce serveur') ||
      lower.contains('en vc') ||
      lower.contains('reddit')) {
    return true;
  }

  final words = _normalize(text).split(' ');
  int englishHits = 0;
  for (final w in words) {
    if (_englishMarkers.contains(w)) englishHits++;
  }
  return englishHits >= 2;
}

/// Calcule la similarité de Jaccard entre deux ensembles de mots clés
bool _isTooSimilar(String candidate, List<Set<String>> existingKeywordSets) {
  final candKeys = _extractKeywords(candidate);
  if (candKeys.isEmpty) return true;

  for (final existing in existingKeywordSets) {
    if (existing.isEmpty) continue;
    final intersection = candKeys.intersection(existing).length;
    final union = candKeys.union(existing).length;
    if (union > 0 && (intersection / union) >= similarityThreshold) {
      return true;
    }
  }
  return false;
}

/// Traduit un texte anglais -> français via MyMemory. Retourne null en cas d'échec.
Future<String?> _translateToFrench(HttpClient client, String text) async {
  try {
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

    if (translated.isEmpty) return null;
    if (_normalize(translated) == _normalize(text)) return null;
    if (_isBadOrEnglish(translated)) return null;

    return translated.replaceAll('"', '').trim();
  } catch (_) {
    return null;
  }
}

/// Récupère des questions sur api.truthordarebot.xyz puis les traduit en français.
Future<List<String>> _fetchFromInternet(String endpoint, int needed) async {
  if (needed <= 0) return [];

  final results = <String>[];
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);

  try {
    for (int i = 0; i < needed * 3 && results.length < needed; i++) {
      final uri = Uri.parse('https://api.truthordarebot.xyz/v1/$endpoint');
      final req = await client.getUrl(uri);
      final res = await req.close();
      if (res.statusCode != 200) continue;

      final body = await res.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final questionEn = (json['question'] ?? '').toString().trim();
      if (questionEn.isEmpty) continue;

      final questionFr = await _translateToFrench(client, questionEn);
      if (questionFr != null && !_isBadOrEnglish(questionFr)) {
        results.add(questionFr);
      }

      await Future.delayed(const Duration(milliseconds: 150));
    }
  } catch (_) {
    // Hors-ligne ou limite API : on s'arrête proprement sans ajouter d'anglais
  } finally {
    client.close(force: true);
  }

  return results;
}

int _pickSips() {
  const pool = [2, 3, 3, 3, 4, 5];
  return pool[_rand.nextInt(pool.length)];
}

Future<void> main(List<String> args) async {
  final targetPath = args.isNotEmpty ? args.first : 'data/action_verite.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;

  final rawActions = ((data['actions'] as List?) ?? [])
      .whereType()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
  final rawTruths = ((data['verites'] as List?) ?? [])
      .whereType()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();

  // 1) Nettoyage de l'existant (suppression anglais + doublons similaires)
  final cleanActions = [];
  final seenActionKeys = <Set<String>>[];
  for (final item in rawActions) {
    final text = (item['text'] ?? '').toString().trim();
    if (_isBadOrEnglish(text)) continue;
    if (_isTooSimilar(text, seenActionKeys)) continue;
    seenActionKeys.add(_extractKeywords(text));
    cleanActions.add(item);
  }

  final cleanTruths = [];
  final seenTruthKeys = <Set<String>>[];
  for (final item in rawTruths) {
    final text = (item['text'] ?? '').toString().trim();
    if (_isBadOrEnglish(text)) continue;
    if (_isTooSimilar(text, seenTruthKeys)) continue;
    seenTruthKeys.add(_extractKeywords(text));
    cleanTruths.add(item);
  }

  print('🧹 Nettoyage existant :');
  print('   Actions : ${rawActions.length} -> ${cleanActions.length}');
  print('   Vérités : ${rawTruths.length} -> ${cleanTruths.length}');

  final usedIds = <String>{
    ...cleanActions.map((e) => (e['id'] ?? '').toString()),
    ...cleanTruths.map((e) => (e['id'] ?? '').toString()),
  };

  print('🌐 Récupération et traduction stricte en français...');
  final fetchedDares = await _fetchFromInternet('dare', targetNewActions);
  final fetchedTruths = await _fetchFromInternet('truth', targetNewTruths);

  final stamp = DateTime.now().millisecondsSinceEpoch;

  final addedActions = [];
  for (final text in fetchedDares) {
    if (addedActions.length >= targetNewActions) break;
    if (_isBadOrEnglish(text) || _isTooSimilar(text, seenActionKeys)) continue;
    final id = 'act_${stamp}_${addedActions.length}';
    if (usedIds.contains(id)) continue;
    usedIds.add(id);
    seenActionKeys.add(_extractKeywords(text));
    addedActions.add({'id': id, 'text': text.trim(), 'sips': _pickSips()});
  }

  final addedTruths = [];
  for (final text in fetchedTruths) {
    if (addedTruths.length >= targetNewTruths) break;
    if (_isBadOrEnglish(text) || _isTooSimilar(text, seenTruthKeys)) continue;
    final id = 'ver_${stamp}_${addedTruths.length}';
    if (usedIds.contains(id)) continue;
    usedIds.add(id);
    seenTruthKeys.add(_extractKeywords(text));
    addedTruths.add({'id': id, 'text': text.trim(), 'sips': _pickSips()});
  }

  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  final updatedData = {
    ...data,
    'actions': [...cleanActions, ...addedActions],
    'verites': [...cleanTruths, ...addedTruths],
  };

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(updatedData)}\n');

  print('💾 Sauvegarde créée : $backupPath');
  print('➕ Ajoutés : ${addedActions.length} actions • ${addedTruths.length} vérités');
  print('✅ Total final : ${cleanActions.length + addedActions.length} actions • ${cleanTruths.length + addedTruths.length} vérités');
}