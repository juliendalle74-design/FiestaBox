import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'season_theme.dart';

class DataService {
  // Remplace par ton dépôt GitHub (branche main)
  static const String _baseUrl =
      'https://raw.githubusercontent.com/TON_USER/TON_REPO/main/data';

  static final Random _random = Random();

  /// Charge un fichier JSON (réseau -> mise en cache -> secours local)
  static Future<Map<String, dynamic>?> _fetchJson(String fileName) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'cache_$fileName';

    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/$fileName'))
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        await prefs.setString(cacheKey, response.body);
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {
      // Hors connexion : on lit le cache ci-dessous
    }

    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      return jsonDecode(cached) as Map<String, dynamic>;
    }
    return null;
  }

  /// Charge automatiquement l'événement actif selon la saison
  static Future<Map<String, dynamic>?> getActiveEvent(AppSeason season) async {
    final data = await _fetchJson('events.json');
    if (data == null || data['events'] == null) return null;

    final events = data['events'] as Map<String, dynamic>;
    final key = season == AppSeason.auto
        ? SeasonManager.getCurrentSeason().season.name
        : season.name;

    // Correspondance simple enum -> clé JSON
    final normalized = _seasonKey(key);
    return events[normalized] as Map<String, dynamic>?;
  }

  static String _seasonKey(String enumName) {
    switch (enumName) {
      case 'halloweenNuit':
        return 'halloween_nuit';
      case 'nouvelAn':
        return 'nouvel_an';
      case 'etePlage':
        return 'ete_plage';
      default:
        return enumName;
    }
  }

  /// Tire un élément UNIQUE (anti-répétition persistant) depuis une liste.
  /// Quand tous les éléments ont été vus, le cycle redémarre automatiquement.
  static Future<T?> drawUnique<T>({
    required String gameKey,
    required List<T> items,
  }) async {
    if (items.isEmpty) return null;

    final prefs = await SharedPreferences.getInstance();
    final seenKey = 'seen_$gameKey';
    final List<String> seen = prefs.getStringList(seenKey) ?? [];

    // Indices jamais vus
    final availableIndices = <int>[];
    for (int i = 0; i < items.length; i++) {
      if (!seen.contains(i.toString())) {
        availableIndices.add(i);
      }
    }

    // Si tout a été vu -> reset automatique du cycle
    if (availableIndices.isEmpty) {
      await prefs.remove(seenKey);
      for (int i = 0; i < items.length; i++) {
        availableIndices.add(i);
      }
      seen.clear();
    }

    final pickedIndex = availableIndices[_random.nextInt(availableIndices.length)];
    seen.add(pickedIndex.toString());
    await prefs.setStringList(seenKey, seen);

    return items[pickedIndex];
  }

  /// Réinitialise manuellement l'historique d'un jeu
  static Future<void> resetHistory(String gameKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('seen_$gameKey');
  }
}