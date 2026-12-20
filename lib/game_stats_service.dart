import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GameStatsService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _deviceIdKey = 'fiesta_device_id';

  static String? _deviceId;
  static final Map<String, int> _playCounts = {};
  static final Map<String, int> _userRatings = {};
  static final Map<String, double> _averageRatings = {};
  static final Map<String, int> _ratingCounts = {};

 static const List<String> _knownGames = [
    'action_verite',
    'tu_preferes',
    'chrono',
    'undercover',
    'defi_ou_lautre',
    'tremie',
    'bizkit',
    'pyramide',
    'quitte_ou_double',
    'autoroute',
    'cercle_maudit',
    'dealer',
    'paroles',
    'blind_test',
    'kinito',
    'roulette',
    'bombe',
    'tribunal',
  ];

  static Future<String> _getDeviceId() async {
    if (_deviceId != null) return _deviceId!;
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdKey);
    if (id == null || id.isEmpty) {
      final rand = Random.secure();
      final bytes = List<int>.generate(12, (_) => rand.nextInt(256));
      id = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      await prefs.setString(_deviceIdKey, id);
    }
    _deviceId = id;
    return id;
  }

  /// Charge les stats globales (Firestore) + les notes de cet appareil
  static Future<void> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final deviceId = await _getDeviceId();

    // 1. Cache local (affichage instantané hors-ligne)
    for (final key in _knownGames) {
      _userRatings[key] = prefs.getInt('rating_$key') ?? 0;
      _playCounts[key] = prefs.getInt('plays_$key') ?? 0;
      _averageRatings[key] = prefs.getDouble('avg_rating_$key') ?? 0.0;
      _ratingCounts[key] = prefs.getInt('rating_count_$key') ?? 0;
    }

    // 2. Synchronisation Firebase Firestore (vraies moyennes globales)
    try {
      final statsSnap = await _db.collection('game_stats').get();
      for (final doc in statsSnap.docs) {
        final data = doc.data();
        final plays = (data['plays'] as num?)?.toInt() ?? 0;
        _playCounts[doc.id] = plays;
        await prefs.setInt('plays_${doc.id}', plays);
      }

      for (final key in _knownGames) {
        final votesSnap = await _db
            .collection('game_ratings')
            .doc(key)
            .collection('votes')
            .get();

        if (votesSnap.docs.isNotEmpty) {
          double total = 0;
          int count = 0;
          for (final doc in votesSnap.docs) {
            final stars = (doc.data()['stars'] as num?)?.toInt() ?? 0;
            if (stars > 0) {
              total += stars;
              count++;
            }
            if (doc.id == deviceId && stars > 0) {
              _userRatings[key] = stars;
              await prefs.setInt('rating_$key', stars);
            }
          }
          final avg = count > 0 ? total / count : 0.0;
          _averageRatings[key] = avg;
          _ratingCounts[key] = count;
          await prefs.setDouble('avg_rating_$key', avg);
          await prefs.setInt('rating_count_$key', count);
        }
      }
    } catch (_) {
      // Hors-ligne ou erreur réseau : on garde les données en cache local
    }
  }

  static int getPlayCount(String gameKey) => _playCounts[gameKey] ?? 0;

  static int getUserRating(String gameKey) => _userRatings[gameKey] ?? 0;

  static double getAverageRating(String gameKey) =>
      _averageRatings[gameKey] ?? 0.0;

  static int getRatingCount(String gameKey) => _ratingCounts[gameKey] ?? 0;

  static Future<void> incrementPlay(String gameKey) async {
    final prefs = await SharedPreferences.getInstance();
    final newCount = (_playCounts[gameKey] ?? 0) + 1;
    _playCounts[gameKey] = newCount;
    await prefs.setInt('plays_$gameKey', newCount);

    try {
      await _db.collection('game_stats').doc(gameKey).set(
        {'plays': FieldValue.increment(1)},
        SetOptions(merge: true),
      );
    } catch (_) {}
  }

  /// Alias de compatibilité pour les anciens appels à GameStatsService.addRating(...)
  static Future<void> addRating(String gameKey, int stars) =>
      setUserRating(gameKey, stars);

  /// Enregistre ou remplace le vote de cet appareil et recalcule la moyenne globale
  static Future<void> setUserRating(String gameKey, int stars) async {
    final clamped = stars.clamp(1, 5);
    final prefs = await SharedPreferences.getInstance();
    final deviceId = await _getDeviceId();

    _userRatings[gameKey] = clamped;
    await prefs.setInt('rating_$gameKey', clamped);

    try {
      final votesRef = _db
          .collection('game_ratings')
          .doc(gameKey)
          .collection('votes');

      await votesRef.doc(deviceId).set({
        'stars': clamped,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final votesSnap = await votesRef.get();
      double total = 0;
      int count = 0;
      for (final doc in votesSnap.docs) {
        final s = (doc.data()['stars'] as num?)?.toInt() ?? 0;
        if (s > 0) {
          total += s;
          count++;
        }
      }
      final avg = count > 0 ? total / count : 0.0;
      _averageRatings[gameKey] = avg;
      _ratingCounts[gameKey] = count;
      await prefs.setDouble('avg_rating_$gameKey', avg);
      await prefs.setInt('rating_count_$gameKey', count);
    } catch (_) {
      _averageRatings[gameKey] = clamped.toDouble();
    }
  }

  static String? getBadge(String gameKey) {
    if (_playCounts.isEmpty) return null;
    final sorted = _playCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (sorted.first.value <= 0) return null;

    if (sorted.first.key == gameKey) return '👑 #1';
    if (sorted.length > 1 &&
        sorted[1].key == gameKey &&
        sorted[1].value >= 2) {
      return '🔥 HOT';
    }
    if ((_playCounts[gameKey] ?? 0) >= 5) return '🔥 HOT';
    return null;
  }
}