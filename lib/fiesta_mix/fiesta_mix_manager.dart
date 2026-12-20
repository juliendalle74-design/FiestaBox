import 'dart:async';
import 'package:flutter/material.dart';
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
  List<dynamic> queue = [];
  int currentIndex = 0;
  int currentTurn = 0;
  int gamesCompleted = 0;

  /// Cumul total des gorgées de tous les jeux de la session
  final Map<String, int> totalSips = {};

  /// Empêche d'enregistrer deux fois les gorgées du même index de jeu
  final Set<int> _recordedGameIndices = {};

  Timer? _gameTimer;
  DateTime? gameEndTime;
  VoidCallback? _onTimerExpired;

  /// Vérifie si l'utilisateur peut lancer le Mode Aléatoire (VIP = toujours oui, Gratuit = 1x / 7 jours)
  static Future<bool> canStartFreeMix({required bool isPremium}) async {
    if (isPremium) return true;
    final remaining = await timeUntilNextFreeMix();
    return remaining <= Duration.zero;
  }

  /// Retourne la durée exacte restante avant la libération du prochain essai gratuit
  static Future<Duration> timeUntilNextFreeMix() async {
    final prefs = await SharedPreferences.getInstance();
    final lastMs = prefs.getInt(_lastFreeMixKey);
    if (lastMs == null) return Duration.zero;

    final lastDate = DateTime.fromMillisecondsSinceEpoch(lastMs);
    final unlockDate = lastDate.add(_freeMixCooldown);
    final remaining = unlockDate.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Retourne le nombre de jours restants avant le prochain essai gratuit
  static Future<int> daysUntilNextFreeMix() async {
    final remaining = await timeUntilNextFreeMix();
    if (remaining <= Duration.zero) return 0;
    return (remaining.inHours / 24).ceil();
  }

  /// Formate une durée restante en texte lisible (ex. "6j 23h", "4h 12min", "18min")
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

  /// Enregistre la date de la session gratuite
  static Future<void> markFreeMixUsed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastFreeMixKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Démarre une nouvelle session Fiesta Mix
  void startSession({
    required List<String> players,
    required List<dynamic> games,
    required FiestaMixMode mode,
  }) {
    this.players = List<String>.from(players);
    this.mode = mode;
    queue = games.map((g) => Map<String, dynamic>.from(g as Map)).toList()
      ..shuffle();
    currentIndex = 0;
    currentTurn = 0;
    gamesCompleted = 0;
    isCompleted = false;
    isActive = true;
    _recordedGameIndices.clear();

    totalSips
      ..clear()
      ..addEntries(this.players.map((p) => MapEntry(p, 0)));

    cancelTimer();
  }

  /// Ajoute les gorgées d'un jeu au cumul global de la soirée (sans doublon par index)
  void recordCurrentGameSips(Map<String, int> gameSips) {
    if (!isActive) return;
    if (_recordedGameIndices.contains(currentIndex)) return;
    _recordedGameIndices.add(currentIndex);
    addGameSips(gameSips);
  }

  /// Ajoute les gorgées d'un jeu au cumul global de la soirée
  void addGameSips(Map<String, int> gameSips) {
    if (!isActive) return;
    gameSips.forEach((player, sips) {
      totalSips[player] = (totalSips[player] ?? 0) + sips;
    });
  }

  Map<String, dynamic>? get currentGame =>
      (isActive && currentIndex < queue.length)
          ? queue[currentIndex] as Map<String, dynamic>
          : null;

  bool get hasNextGame =>
      isActive && !isCompleted && currentIndex + 1 < queue.length;

  /// Lance le timer de 5 min si on est en mode temps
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

  /// À appeler à la fin de chaque manche / tour dans un jeu
  void registerTurn(BuildContext context) {
    if (!isActive || isCompleted || mode != FiestaMixMode.oneRoundPerPlayer) {
      return;
    }
    currentTurn++;
    if (currentTurn >= players.length) {
      finishCurrentGame(context);
    }
  }

  /// Ferme le jeu en cours et revient à l'écran de transition / classement final
  void finishCurrentGame(BuildContext context) {
    cancelTimer();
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

  /// Passe au jeu suivant dans la playlist (sans re-mélanger en boucle à la fin)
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

  /// Arrête complètement la session
  void stopSession() {
    cancelTimer();
    isActive = false;
    isCompleted = false;
    queue.clear();
    totalSips.clear();
    _recordedGameIndices.clear();
    currentIndex = 0;
    currentTurn = 0;
    gamesCompleted = 0;
  }
}