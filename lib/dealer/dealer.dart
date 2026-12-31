import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_feedback.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../season_theme.dart';
import '../select_players_screen.dart';

class _DealerSavedPlayers {
  static const String _key = 'fiesta_saved_players';

  static Future<void> save(List<String> players) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, players);
  }
}

class _PlayingCard {
  final int value;
  final String suit;

  const _PlayingCard(this.value, this.suit);

  bool get isRed => suit == '♥' || suit == '♦';

  String get label {
    switch (value) {
      case 11:
        return 'V';
      case 12:
        return 'D';
      case 13:
        return 'R';
      case 14:
        return 'A';
      default:
        return '$value';
    }
  }
}

class DealerScreen extends StatelessWidget {
  const DealerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectPlayersScreen(
      title: '🃏 Le Dealer',
      startButtonLabel: 'TIRER LE DEALER & JOUER 🃏',
      limitLabel: 'LIMITE DE CARTES',
      limitOptions: const [10, 20, 30, 52, null],
      initialLimit: 20,
      onStart: (players, limit) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DealerGameBoard(
              initialPlayers: players,
              maxCards: limit,
            ),
          ),
        );
      },
    );
  }
}

class DealerGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxCards;

  const DealerGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
    this.maxCards,
  });

  @override
  State<DealerGameBoard> createState() => _DealerGameBoardState();
}

class _DealerGameBoardState extends State<DealerGameBoard> {
  static const int _hitsToDethrone = 3;

  final math.Random _random = math.Random();
  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  List<_PlayingCard> _deck = [];
  _PlayingCard? _currentCard;

  int _dealerIndex = 0;
  int _guesserIndex = 1;
  int _cardsPlayed = 0;
  int _dealerHits = 0;

  int _attempt = 1;
  int? _firstGuess;
  bool? _isHigher;
  String? _hint;
  String _statusMessage = '';
  bool _roundOver = false;
  bool _cardRevealed = false;
  bool _dealerPeeking = false;
  bool _navigatedToEnd = false;

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _turnChangeBadge;
  Timer? _turnBadgeTimer;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  double _rotateX = 0.0;
  double _rotateY = 0.0;

  bool get _isUiLocked => _toastMessage != null || _showTurnWatermark;

  String get _currentDealer => _players[_dealerIndex];
  String get _currentGuesser => _players[_guesserIndex];

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (final p in _players) {
      _sipsTracker[p] = 0;
    }
    _dealerIndex = _random.nextInt(_players.length);
    _guesserIndex = (_dealerIndex + 1) % _players.length;
    _initDeck();
    _drawNextCard();
    _loadAvatars();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentDealer);
        _showTurnChangeBadge('👑 Dealer : $_currentDealer • 🎯 $_currentGuesser');
      }
    });
  }

  Future<void> _loadAvatars() async {
    await PlayerAvatarService.loadAll();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _turnBadgeTimer?.cancel();
    super.dispose();
  }

  void _syncMixSips() {
    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      mix.recordCurrentGameSips(Map<String, int>.from(_sipsTracker));
    }
  }

  void _triggerTurnWatermark(String playerName) {
    _watermarkTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _turnWatermarkName = playerName;
      _showTurnWatermark = true;
    });
    _watermarkTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() => _showTurnWatermark = false);
    });
  }

  void _showTurnChangeBadge(String label) {
    _turnBadgeTimer?.cancel();
    if (!mounted) return;
    setState(() => _turnChangeBadge = label);
    _turnBadgeTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _turnChangeBadge = null);
    });
  }

  void _initDeck() {
    const suits = ['♠', '♥', '♦', '♣'];
    _deck = [
      for (final suit in suits)
        for (int v = 2; v <= 14; v++) _PlayingCard(v, suit),
    ]..shuffle(_random);
  }

  void _showToast(String msg, Color color) {
    _toastTimer?.cancel();
    setState(() {
      _toastMessage = msg;
      _toastColor = color;
      _dealerPeeking = false;
    });
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
    });
  }

  void _nextGuesser() {
    if (_players.length < 2) return;
    var next = (_guesserIndex + 1) % _players.length;
    if (next == _dealerIndex) {
      next = (next + 1) % _players.length;
    }
    _guesserIndex = next;
  }

  void _drawNextCard() {
    if (_isUiLocked) return;

    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _finishGame();
      return;
    }

    if (_cardsPlayed > 0 && mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer) {
      _syncMixSips();
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) return;
    }

    if (widget.maxCards != null && _cardsPlayed >= widget.maxCards!) {
      _finishGame();
      return;
    }
    if (_deck.isEmpty) _initDeck();

    final previousDealer = _currentDealer;
    setState(() {
      _currentCard = _deck.removeLast();
      _attempt = 1;
      _firstGuess = null;
      _isHigher = null;
      _hint = null;
      _roundOver = false;
      _cardRevealed = false;
      _dealerPeeking = false;
      _statusMessage = '1er essai : $_currentGuesser devine la carte !';
    });

    if (_cardsPlayed > 0 && previousDealer != _currentDealer) {
      _triggerTurnWatermark(_currentDealer);
    }
  }

  void _finishGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _turnBadgeTimer?.cancel();
    _syncMixSips();

    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      mix.finishCurrentGame(context);
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameEndScreen(
          gameTitle: '🃏 Le Dealer',
          gameKey: 'dealer',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => DealerGameBoard(
                  initialPlayers: _players,
                  season: _season,
                  maxCards: widget.maxCards,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _makeGuess(int guess) {
    if (_isUiLocked || _roundOver || _currentCard == null) return;
    final target = _currentCard!.value;

    if (guess == target) {
      FiestaFeedback.vibrateMedium();
      final sips = _attempt == 1 ? 5 : 3;
      final oldDealer = _currentDealer;
      final newDealer = _currentGuesser;
      final oldGuesserIndex = _guesserIndex;
      final nextHits = _dealerHits + 1;
      final dethroned = nextHits >= _hitsToDethrone;

      setState(() {
        _sipsTracker[oldDealer] = (_sipsTracker[oldDealer] ?? 0) + sips;
        _cardRevealed = true;
        _dealerPeeking = false;
        _roundOver = true;
        _cardsPlayed++;

        if (dethroned) {
          _dealerHits = 0;
          _hint = 'DÉTRÔNÉ ! 👑';
          _statusMessage =
              '$oldDealer boit $sips gorgées (3/3) !\n$newDealer devient le nouveau Dealer.';
          _dealerIndex = oldGuesserIndex;
          _guesserIndex = (_dealerIndex + 1) % _players.length;
        } else {
          _dealerHits = nextHits;
          _hint = 'TROUVÉ $_dealerHits/$_hitsToDethrone ! 🎯';
          _nextGuesser();
          _statusMessage =
              '$oldDealer boit $sips gorgées ! Encore ${_hitsToDethrone - _dealerHits} trouvée(s) pour le détrôner.';
        }
      });
      _syncMixSips();
      if (dethroned) {
        _triggerTurnWatermark(newDealer);
        _showTurnChangeBadge('👑 Nouveau Dealer : $newDealer');
      } else {
        _showTurnChangeBadge('🎯 Au tour de $_currentGuesser');
      }
      _showToast(
        dethroned
            ? '👑 $oldDealer détrôné & boit $sips gorgées !'
            : '🎯 $oldDealer boit $sips gorgées ($nextHits/$_hitsToDethrone) !',
        const Color(0xFF10B981),
      );
      return;
    }

    if (_attempt == 1) {
      FiestaFeedback.vibrateLight();
      final higher = guess < target;
      setState(() {
        _firstGuess = guess;
        _isHigher = higher;
        _attempt = 2;
        _hint = higher ? 'C’EST PLUS ! ⬆️' : 'C’EST MOINS ! ⬇️';
        _statusMessage =
            '$_currentGuesser, 2e essai (${higher ? ">" : "<"} ${_valueLabel(guess)})';
      });
      return;
    }

    FiestaFeedback.vibrateError();
    final diff = (guess - target).abs();
    final loser = _currentGuesser;

    setState(() {
      _sipsTracker[loser] = (_sipsTracker[loser] ?? 0) + diff;
      _cardRevealed = true;
      _dealerPeeking = false;
      _roundOver = true;
      _cardsPlayed++;
      _hint = 'RATÉ !';
      _nextGuesser();
      _statusMessage =
          '$loser boit $diff ${diff <= 1 ? "gorgée" : "gorgées"} 🍻 • $_currentDealer garde la couronne ($_dealerHits/$_hitsToDethrone)';
    });
    _syncMixSips();
    _showTurnChangeBadge('🎯 Au tour de $_currentGuesser');
    _showToast('💥 $loser prend $diff gorgée(s) ! 🍺', const Color(0xFFFF2A75));
  }

  bool _isValueDisabled(int value) {
    if (_roundOver) return true;
    if (_attempt == 2 && _firstGuess != null && _isHigher != null) {
      return _isHigher! ? value <= _firstGuess! : value >= _firstGuess!;
    }
    return false;
  }

  String _valueLabel(int v) {
    switch (v) {
      case 11:
        return 'V';
      case 12:
        return 'D';
      case 13:
        return 'R';
      case 14:
        return 'A';
      default:
        return '$v';
    }
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('📜 Règles : Le Dealer',
            style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('1. Maintiens le doigt sur la carte pour que le Dealer la voie en secret.',
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text('2. Le joueur a 2 essais pour deviner la valeur. Après le 1er essai, le jeu indique PLUS ⬆️ ou MOINS ⬇️.',
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text('3. Trouvé au 1er essai ➔ Le Dealer boit 5 gorgées. Au 2e essai ➔ 3 gorgées. Au 3e trouvé (3/3), le joueur le détrône et devient Dealer ! 👑',
                  style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('4. Raté ➔ Le joueur boit la différence entre son 2e essai et la vraie carte. Le Dealer reste en place.',
                  style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Compris !', style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLeaderboardDialog() {
    final sortedEntries = _sipsTracker.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🏆 Compteur de Gorgées',
            style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sortedEntries.length,
            itemBuilder: (context, index) {
              final entry = sortedEntries[index];
              final isDealer = entry.key == _currentDealer;
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: index == 0 ? const Color(0xFFFFB800) : Colors.white10,
                  ),
                ),
                child: Row(
                  children: [
                    PlayerAvatar(
                      name: entry.key,
                      size: 32,
                      borderColor: index == 0 ? const Color(0xFFFFB800) : _season.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${index + 1}. ${entry.key}${isDealer ? " 👑" : ""}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${entry.value} 🍺',
                      style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  void _showAddPlayerDialog() {
    final newPlayerCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('👤 Ajouter un joueur',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: newPlayerCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Nom du nouveau joueur...',
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _season.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final name = newPlayerCtrl.text.trim();
              if (name.isEmpty) return;
              if (_players.any((p) => p.toLowerCase() == name.toLowerCase())) return;

              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _DealerSavedPlayers.save(_players);

              final mix = FiestaMixManager.instance;
              if (mix.isActive && !mix.isCompleted) {
                if (!mix.players.contains(name)) mix.players.add(name);
                mix.totalSips.putIfAbsent(name, () => 0);
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ajouter',
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _updateTilt(Offset localPosition, Size size) {
    final dx = (localPosition.dx / size.width) - 0.5;
    final dy = (localPosition.dy / size.height) - 0.5;
    setState(() {
      _rotateY = dx * 0.16;
      _rotateX = -dy * 0.16;
    });
  }

  void _resetTilt() {
    setState(() {
      _rotateX = 0.0;
      _rotateY = 0.0;
    });
  }

  Widget _buildGuessButton(int value, SeasonConfig s) {
    const successColor = Color(0xFF10B981);
    final isFirst = _firstGuess == value;
    final disabled = _isUiLocked || _isValueDisabled(value);
    final isRevealedMatch = _roundOver && _currentCard?.value == value;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: SizedBox(
          height: 62,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.zero,
              backgroundColor: isRevealedMatch
                  ? successColor.withValues(alpha: 0.35)
                  : isFirst
                      ? s.primary.withValues(alpha: 0.25)
                      : s.surface.withValues(alpha: 0.92),
              foregroundColor: Colors.white,
              disabledBackgroundColor: isRevealedMatch
                  ? successColor.withValues(alpha: 0.35)
                  : Colors.white.withValues(alpha: 0.05),
              disabledForegroundColor: isRevealedMatch ? Colors.white : Colors.white24,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isRevealedMatch
                      ? successColor
                      : disabled
                          ? Colors.white.withValues(alpha: 0.08)
                          : s.primary.withValues(alpha: 0.55),
                ),
              ),
            ),
            onPressed: disabled ? null : () => _makeGuess(value),
            child: Text(
              _valueLabel(value),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final primary = s.primary;
    const dangerColor = Color(0xFFFF2A75);
    const successColor = Color(0xFF10B981);

    Color hintColor = primary;
    if (_hint != null && _hint!.startsWith('TROUVÉ')) hintColor = successColor;
    if (_hint == 'DÉTRÔNÉ ! 👑') hintColor = successColor;
    if (_hint == 'RATÉ !') hintColor = dangerColor;

    final String roundText = widget.maxCards == null
        ? 'CARTE ${_cardsPlayed + 1} • ∞'
        : 'CARTE ${_cardsPlayed + 1} / ${widget.maxCards}';

    return Scaffold(
      backgroundColor: s.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              s.backgroundAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    s.backgroundBottom.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: _isUiLocked ? null : () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '🃏 Le Dealer',
                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                roundText,
                                style: TextStyle(
                                  color: s.primary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                            icon: Icon(Icons.help_outline_rounded, color: s.primary),
                            onPressed: _isUiLocked ? null : _showRulesDialog),
                        IconButton(
                            icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF10B981)),
                            onPressed: _isUiLocked ? null : _showAddPlayerDialog),
                        IconButton(
                            icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)),
                            onPressed: _isUiLocked ? null : _showLeaderboardDialog),
                        IconButton(
                          icon: const Icon(Icons.stop_circle_outlined, color: Color(0xFFFF2A75)),
                          tooltip: 'Arrêter la partie',
                          onPressed: _isUiLocked ? null : _finishGame,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _RoleBadge(
                            role: '👑 Dealer',
                            name: _currentDealer,
                            sips: _sipsTracker[_currentDealer] ?? 0,
                            color: primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _RoleBadge(
                            role: '🎯 Joueur',
                            name: _currentGuesser,
                            sips: _sipsTracker[_currentGuesser] ?? 0,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                    if (_turnChangeBadge != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: primary.withValues(alpha: 0.85), width: 1.4),
                        ),
                        child: Text(
                          _turnChangeBadge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size = Size(constraints.maxWidth, constraints.maxHeight);
                          final tiltMatrix = Matrix4.identity()
                            ..setEntry(3, 2, 0.0014)
                            ..rotateX(_rotateX)
                            ..rotateY(_rotateY);

                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MouseRegion(
                                  onHover: (e) => _updateTilt(e.localPosition, size),
                                  onExit: (_) => _resetTilt(),
                                  child: GestureDetector(
                                    onPanUpdate: (d) => _updateTilt(d.localPosition, size),
                                    onPanEnd: (_) => _resetTilt(),
                                    onTapDown: (_) {
                                      if (!_isUiLocked && !_roundOver) {
                                        FiestaFeedback.vibrateLight();
                                        setState(() => _dealerPeeking = true);
                                      }
                                    },
                                    onTapUp: (_) => setState(() => _dealerPeeking = false),
                                    onTapCancel: () {
                                      _resetTilt();
                                      setState(() => _dealerPeeking = false);
                                    },
                                    child: TweenAnimationBuilder<Matrix4>(
                                      duration: const Duration(milliseconds: 160),
                                      curve: Curves.easeOutCubic,
                                      tween: Matrix4Tween(begin: tiltMatrix, end: tiltMatrix),
                                      builder: (context, matrix, child) => Transform(
                                        alignment: Alignment.center,
                                        transform: matrix,
                                        child: child,
                                      ),
                                      child: AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 300),
                                        transitionBuilder: (child, anim) {
                                          final rotate = Tween(begin: math.pi / 2, end: 0.0).animate(
                                            CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
                                          );
                                          return AnimatedBuilder(
                                            animation: rotate,
                                            child: child,
                                            builder: (context, child) {
                                              return Transform(
                                                alignment: Alignment.center,
                                                transform: Matrix4.identity()
                                                  ..setEntry(3, 2, 0.0014)
                                                  ..rotateY(rotate.value),
                                                child: child,
                                              );
                                            },
                                          );
                                        },
                                        child: (_cardRevealed || _dealerPeeking) && _currentCard != null
                                            ? _CardFront(
                                                key: ValueKey(_cardRevealed ? 'front_final' : 'front_peek'),
                                                card: _currentCard!,
                                                borderColor: _cardRevealed ? hintColor : primary,
                                              )
                                            : _CardBack(
                                                key: const ValueKey('back'),
                                                dealerName: _currentDealer,
                                                attempt: _attempt,
                                                hits: _dealerHits,
                                                hitsTarget: _hitsToDethrone,
                                                primary: primary,
                                                surface: s.surface,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                if (_hint != null)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: hintColor.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: hintColor),
                                    ),
                                    child: Text(
                                      _hint!,
                                      style: TextStyle(
                                        color: hintColor,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    _statusMessage,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      shadows: [Shadow(color: Colors.black87, blurRadius: 8)],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    if (!_roundOver) ...[
                      Row(
                        children: [
                          for (int v = 2; v <= 8; v++) _buildGuessButton(v, s),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Spacer(flex: 1),
                          for (int v = 9; v <= 14; v++)
                            Expanded(flex: 2, child: _buildGuessButton(v, s)),
                          const Spacer(flex: 1),
                        ],
                      ),
                    ] else
                      _DealerButton3D(
                        label: (widget.maxCards != null && _cardsPlayed >= widget.maxCards!)
                            ? 'VOIR LE CLASSEMENT 🏆'
                            : 'CARTE SUIVANTE 🃏',
                        color: primary,
                        textColor: Colors.black,
                        onTap: _drawNextCard,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (_toastMessage != null)
            Positioned.fill(
              child: AbsorbPointer(
                absorbing: true,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.35),
                  alignment: Alignment.center,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 28),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                    decoration: BoxDecoration(
                      color: _toastColor,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: _toastColor.withValues(alpha: 0.6),
                          blurRadius: 30,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Text(
                      _toastMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ),
            ),
          if (_showTurnWatermark)
            Positioned.fill(
              child: AbsorbPointer(
                absorbing: true,
                child: AnimatedOpacity(
                  opacity: _showTurnWatermark ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.42),
                    alignment: Alignment.center,
                    child: AnimatedScale(
                      scale: _showTurnWatermark ? 1.0 : 0.82,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PlayerAvatar(
                            name: _turnWatermarkName.isEmpty ? _currentDealer : _turnWatermarkName,
                            size: 86,
                            borderColor: s.primary,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'AU TOUR DE',
                            style: TextStyle(
                              color: s.primary.withValues(alpha: 0.9),
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            (_turnWatermarkName.isEmpty ? _currentDealer : _turnWatermarkName).toUpperCase(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;
  final String name;
  final int sips;
  final Color color;

  const _RoleBadge({
    required this.role,
    required this.name,
    required this.sips,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                role,
                style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 12),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '🍺 $sips',
                  style: const TextStyle(
                    color: Color(0xFFFCD34D),
                    fontWeight: FontWeight.w900,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              PlayerAvatar(
                name: name,
                size: 28,
                borderColor: color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  final _PlayingCard card;
  final Color borderColor;

  const _CardFront({
    super.key,
    required this.card,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    const double depth = 8.0;
    final textColor = card.isRed ? Colors.red.shade700 : const Color(0xFF0F172A);
    return SizedBox(
      width: 236,
      height: 330,
      child: Stack(
        children: [
          Positioned(
            top: depth,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: borderColor.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: depth,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: borderColor, width: 3.5),
                boxShadow: [
                  BoxShadow(
                    color: borderColor.withValues(alpha: 0.45),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 14,
                    left: 16,
                    child: Column(
                      children: [
                        Text(card.label,
                            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: textColor)),
                        Text(card.suit, style: TextStyle(fontSize: 24, color: textColor)),
                      ],
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(card.label,
                            style: TextStyle(fontSize: 92, fontWeight: FontWeight.w900, color: textColor)),
                        Text(card.suit, style: TextStyle(fontSize: 68, color: textColor)),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    right: 16,
                    child: Transform.rotate(
                      angle: math.pi,
                      child: Column(
                        children: [
                          Text(card.label,
                              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: textColor)),
                          Text(card.suit, style: TextStyle(fontSize: 24, color: textColor)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  final String dealerName;
  final int attempt;
  final int hits;
  final int hitsTarget;
  final Color primary;
  final Color surface;

  const _CardBack({
    super.key,
    required this.dealerName,
    required this.attempt,
    required this.hits,
    required this.hitsTarget,
    required this.primary,
    required this.surface,
  });

  @override
  Widget build(BuildContext context) {
    const double depth = 8.0;
    return SizedBox(
      width: 236,
      height: 330,
      child: Stack(
        children: [
          Positioned(
            top: depth,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: depth,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 1.1,
                  colors: [
                    primary.withValues(alpha: 0.3),
                    surface,
                    const Color(0xFF090717),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: primary.withValues(alpha: 0.75), width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.32),
                    blurRadius: 26,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 192,
                  height: 280,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PlayerAvatar(
                        name: dealerName,
                        size: 72,
                        borderColor: primary,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'DEALER',
                        style: TextStyle(
                          color: primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          dealerName.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            shadows: [
                              Shadow(color: Colors.black87, blurRadius: 10),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Essai $attempt / 2 • Trouvé $hits/$hitsTarget',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '👁️ Maintiens\npour voir',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DealerButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _DealerButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_DealerButton3D> createState() => _DealerButton3DState();
}

class _DealerButton3DState extends State<_DealerButton3D> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    const double depth = 5.0;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: SizedBox(
        height: 58,
        child: Stack(
          children: [
            Positioned(
              top: depth,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              top: _pressed ? depth : 0,
              left: 0,
              right: 0,
              bottom: _pressed ? 0 : depth,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ), 
    );
  }
}