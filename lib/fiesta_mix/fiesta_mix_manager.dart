import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum FiestaMixMode {
  oneRoundPerPlayer, // 1 manche par joueur
  fiveMinutes,       // 5 minutes par jeu
}

class FiestaMixManager {
  FiestaMixManager._();
  static final FiestaMixManager instance = FiestaMixManager._();

  static const String _lastFreeMixKey = 'fiesta_mix_last_free_date';
  static const Duration _freeMixCooldown = Duration(days: 7);

  bool isActive = false;
  bool isCompleted = false;
  FiestaMixMode mode = FiestaMixMode.fiveMinutes;
  List<String> players = [];
  List<Map<String, dynamic>> queue = [];
  int currentIndex = 0;
  int currentTurn = 0;
  int gamesCompleted = 0;

  /// Cumul total des gorgées de tous les jeux de la session en cours
  final Map<String, int> totalSips = {};

  /// Snapshot conservé après stopSession() pour l'écran récapitulatif final
  Map<String, int> lastSessionSips = {};

  /// Dernier compteur reçu par index de jeu (permet de cumuler les deltas sans doublon)
  final Map<int, Map<String, int>> _gameSipsByIndex = {};

  Timer? _gameTimer;
  DateTime? gameEndTime;
  VoidCallback? _onTimerExpired;

  /// Retourne la map à afficher dans le tableau final (session active ou dernier snapshot)
  Map<String, int> get summarySips => totalSips.isNotEmpty
      ? Map<String, int>.from(totalSips)
      : Map<String, int>.from(lastSessionSips);

  static Future<bool> canStartFreeMix({required bool isPremium}) async {
    if (isPremium) return true;
    final remaining = await timeUntilNextFreeMix();
    return remaining <= Duration.zero;
  }

  static Future<Duration> timeUntilNextFreeMix() async {
    final prefs = await SharedPreferences.getInstance();
    final lastMs = prefs.getInt(_lastFreeMixKey);
    if (lastMs == null) return Duration.zero;

    final lastDate = DateTime.fromMillisecondsSinceEpoch(lastMs);
    final unlockDate = lastDate.add(_freeMixCooldown);
    final remaining = unlockDate.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  static Future<int> daysUntilNextFreeMix() async {
    final remaining = await timeUntilNextFreeMix();
    if (remaining <= Duration.zero) return 0;
    return (remaining.inHours / 24).ceil();
  }

  static String formatRemainingDuration(Duration d) {
    if (d <= Duration.zero) return 'disponible';
    final days = d.inDays;
    final hours = d.inHours % 24;
    final minutes = d.inMinutes % 60;

    if (days > 0) {
      return '${days}j ${hours.toString().padLeft(2, '0')}h';
    }
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}min';
    }
    return '${minutes > 0 ? minutes : 1}min';
  }

  static Future<void> markFreeMixUsed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastFreeMixKey, DateTime.now().millisecondsSinceEpoch);
  }

  void startSession({
    required List<String> players,
    required List<Map<String, dynamic>> games,
    required FiestaMixMode mode,
  }) {
    this.players = List<String>.from(players);
    this.mode = mode;
    queue = games
        .whereType<Map<String, dynamic>>()
        .map((g) => Map<String, dynamic>.from(g))
        .toList()
      ..shuffle();
    currentIndex = 0;
    currentTurn = 0;
    gamesCompleted = 0;
    isCompleted = queue.isEmpty;
    isActive = queue.isNotEmpty;
    _gameSipsByIndex.clear();
    lastSessionSips.clear();

    totalSips
      ..clear()
      ..addEntries(this.players.map((p) => MapEntry(p, 0)));

    cancelTimer();
  }

  /// Synchronise le compteur local d'un jeu avec le cumul global (par delta sur currentIndex)
  void recordCurrentGameSips(Map<String, int> gameSips) {
    if (!isActive) return;

    final previous = _gameSipsByIndex[currentIndex] ?? const <String, int>{};
    final snapshot = <String, int>{};

    final allPlayers = <String>{...previous.keys, ...gameSips.keys};
    for (final player in allPlayers) {
      final prevVal = previous[player] ?? 0;
      final newVal = gameSips[player] ?? 0;
      final delta = newVal - prevVal;
      if (delta != 0) {
        totalSips[player] = (totalSips[player] ?? 0) + delta;
      }
      snapshot[player] = newVal;
    }

    _gameSipsByIndex[currentIndex] = snapshot;
    lastSessionSips = Map<String, int>.from(totalSips);
  }

  /// Ajoute un delta ponctuel (utile si un jeu ne garde pas de map cumulative)
  void addGameSips(Map<String, int> gameSips) {
    if (!isActive) return;
    gameSips.forEach((player, sips) {
      totalSips[player] = (totalSips[player] ?? 0) + sips;
    });
    lastSessionSips = Map<String, int>.from(totalSips);
  }

  Map<String, dynamic>? get currentGame =>
      (isActive && currentIndex < queue.length) ? queue[currentIndex] : null;

  bool get hasNextGame =>
      isActive && !isCompleted && currentIndex + 1 < queue.length;

  void startTimerForCurrentGame({required VoidCallback onExpired}) {
    cancelTimer();
    currentTurn = 0;
    if (!isActive || isCompleted || mode != FiestaMixMode.fiveMinutes) return;

    _onTimerExpired = onExpired;
    gameEndTime = DateTime.now().add(const Duration(minutes: 5));
    _gameTimer = Timer(const Duration(minutes: 5), () {
      _onTimerExpired?.call();
    });
  }

  void registerTurn(BuildContext context) {
    if (!isActive || isCompleted || mode != FiestaMixMode.oneRoundPerPlayer) {
      return;
    }
    currentTurn++;
    if (currentTurn >= players.length) {
      finishCurrentGame(context);
    }
  }

  void finishCurrentGame(BuildContext context) {
    cancelTimer();
    lastSessionSips = Map<String, int>.from(totalSips);
    gamesCompleted = (currentIndex + 1).clamp(0, queue.length);
    if (currentIndex + 1 >= queue.length) {
      isCompleted = true;
    }
    Navigator.of(context).popUntil(
      (route) => route.isFirst || route.settings.name == '/fiesta_mix',
    );
  }

  void cancelTimer() {
    _gameTimer?.cancel();
    _gameTimer = null;
    gameEndTime = null;
    _onTimerExpired = null;
  }

  bool advanceToNext() {
    cancelTimer();
    currentTurn = 0;
    if (currentIndex + 1 >= queue.length) {
      isCompleted = true;
      return false;
    }
    currentIndex++;
    return true;
  }

  void stopSession() {
    cancelTimer();
    if (totalSips.isNotEmpty) {
      lastSessionSips = Map<String, int>.from(totalSips);
    }
    isActive = false;
    isCompleted = false;
    queue.clear();
    totalSips.clear();
    _gameSipsByIndex.clear();
    currentIndex = 0;
    currentTurn = 0;
    gamesCompleted = 0;
  }
}