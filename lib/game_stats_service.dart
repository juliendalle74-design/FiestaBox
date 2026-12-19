import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameStatsService {
  static const String _playsKey = 'fiesta_game_plays';
  static const String _ratingsKey = 'fiesta_game_ratings';

  static const Set<String> hotGames = {
    'action_verite',
    'undercover',
    'blind_test',
  };

  static Map<String, int> _plays = {};
  static Map<String, List<int>> _ratings = {};
  static bool _loaded = false;

  static Future<void> loadAll() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();

    final rawPlays = prefs.getString(_playsKey);
    if (rawPlays != null) {
      final decoded = jsonDecode(rawPlays) as Map<String, dynamic>;
      _plays = decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    }

    final rawRatings = prefs.getString(_ratingsKey);
    if (rawRatings != null) {
      final decoded = jsonDecode(rawRatings) as Map<String, dynamic>;
      _ratings = decoded.map(
        (k, v) => MapEntry(k, (v as List).map((e) => (e as num).toInt()).toList()),
      );
    }

    _loaded = true;
  }

  static Future<void> incrementPlay(String gameKey) async {
    await loadAll();
    _plays[gameKey] = (_plays[gameKey] ?? 0) + 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_playsKey, jsonEncode(_plays));
  }

  static int getPlayCount(String gameKey) => _plays[gameKey] ?? 0;

  /// Enregistre (ou remplace) la note de l'utilisateur pour un jeu (1 à 5)
  static Future<void> setUserRating(String gameKey, int stars) async {
    await loadAll();
    final clamped = stars.clamp(1, 5);
    _ratings[gameKey] = [clamped]; // 1 seul vote par jeu sur cet appareil
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ratingsKey, jsonEncode(_ratings));
  }

  /// Retourne la note actuelle de l'utilisateur (0 si pas encore voté)
  static int getUserRating(String gameKey) {
    final list = _ratings[gameKey];
    if (list == null || list.isEmpty) return 0;
    return list.first;
  }

  static Future<void> addRating(String gameKey, int stars) async {
    await setUserRating(gameKey, stars);
  }

  static double getAverageRating(String gameKey) {
    final list = _ratings[gameKey];
    if (list == null || list.isEmpty) return 0;
    final sum = list.reduce((a, b) => a + b);
    return sum / list.length;
  }

  static int getRatingCount(String gameKey) => _ratings[gameKey]?.length ?? 0;

  /// Retourne la clé du jeu le plus joué (si au moins 1 partie jouée)
  static String? getMostPlayedKey() {
    if (_plays.isEmpty) return null;
    final sorted = _plays.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.isEmpty ? null : sorted.first.key;
  }

  /// Retourne la clé du jeu le mieux noté (si au moins 1 note)
  static String? getTopRatedKey() {
    String? bestKey;
    double bestAvg = 0;
    for (final entry in _ratings.entries) {
      if (entry.value.isEmpty) continue;
      final avg = getAverageRating(entry.key);
      if (avg > bestAvg) {
        bestAvg = avg;
        bestKey = entry.key;
      }
    }
    return bestKey;
  }

  /// Retourne le badge prioritaire à afficher en haut à gauche de la carte
  static String? getBadge(String gameKey) {
    if (getMostPlayedKey() == gameKey) return '👑 #1';
    if (getTopRatedKey() == gameKey) return '⭐ TOP';
    if (hotGames.contains(gameKey)) return '🔥 HOT';
    return null;
  }
}