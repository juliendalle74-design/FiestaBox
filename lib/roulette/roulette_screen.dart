import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../season_theme.dart';
import '../select_players_screen.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';

// ==========================================
// 0. UTILITAIRES PARTAGÉS (JOUEURS & THÈME)
// ==========================================
class _RouletteSavedPlayers {
  static const String _key = 'fiesta_saved_players';

  static Future<void> save(List<String> players) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, players);
  }
}

Future<SeasonConfig> _loadRouletteSeason() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('selected_season');
  if (saved != null) {
    final appSeason = AppSeason.values.firstWhere(
      (e) => e.name == saved,
      orElse: () => AppSeason.auto,
    );
    return SeasonManager.getSeason(appSeason);
  }
  return SeasonManager.getCurrentSeason();
}

Color _parseHexColor(String hex, {Color fallback = const Color(0xFF7C3AED)}) {
  try {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    } else if (clean.length == 8) {
      return Color(int.parse(clean, radix: 16));
    }
  } catch (_) {}
  return fallback;
}

/// Nettoie les entités HTML issues de Google Translate (ex: &#160;).
String _cleanHtmlEntities(String text) {
  return text
      .replaceAll('&#160;', ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// Extrait un nombre de gorgées depuis le label ou le détail (fallback = 2).
int _extractSipsFromText(String label, String detail, {int fallback = 2}) {
  final matchLabel = RegExp(r'\d+').firstMatch(label);
  if (matchLabel != null) {
    final v = int.tryParse(matchLabel.group(0)!);
    if (v != null && v > 0 && v <= 15) return v;
  }
  final matchDetail =
      RegExp(r'(\d+)\s*(?:grosse[s]?\s*)?gorg[ée]e', caseSensitive: false)
          .firstMatch(detail);
  if (matchDetail != null) {
    final v = int.tryParse(matchDetail.group(1)!);
    if (v != null && v > 0 && v <= 15) return v;
  }
  return fallback;
}

String _getSliceEmoji(String label, {String? jsonEmoji}) {
  if (jsonEmoji != null && jsonEmoji.trim().isNotEmpty) {
    return jsonEmoji.trim();
  }
  final upper = label.toUpperCase();
  if (upper.contains('DONNE')) return '👉';
  if (upper.contains('CUL SEC')) return '💥';
  if (upper.contains('BOIS')) return '🍺';
  if (upper.contains('TOUS')) return '🍻';
  if (upper.contains('DUEL')) return '⚔️';
  if (upper.contains('RÈGLE') || upper.contains('REGLE')) return '📜';
  if (upper.contains('VOISIN')) return '↔️';
  if (upper.contains('IMMUNIT')) return '🛡️';
  if (upper.contains('VOIX')) return '🎤';
  if (upper.contains('EXPRESS')) return '⚡';
  if (upper.contains('VÉRITÉ') || upper.contains('VERITE')) return '🔥';
  if (upper.contains('DÉFI') || upper.contains('DEFI')) return '🎲';
  if (upper.contains('CIBLE')) return '🎯';
  return '🎲';
}

String _getShortHint(String label) {
  final upper = label.toUpperCase().trim();
  if (upper.length <= 12) return upper;
  return '${upper.substring(0, 11)}…';
}

// ==========================================
// 1. MODÈLE DE CASE DE LA ROULETTE
// ==========================================
class _WheelSlice {
  final String label;
  final String detail;
  final Color color;
  final String emoji;
  final int sips;

  const _WheelSlice(
    this.label,
    this.detail,
    this.color, {
    this.emoji = '',
    this.sips = 0,
  });

  int get effectiveSips =>
      sips > 0 ? sips : _extractSipsFromText(label, detail, fallback: 2);
  String get displayEmoji => _getSliceEmoji(label, jsonEmoji: emoji);
  String get shortHint => _getShortHint(label);
}

// ==========================================
// 2. CONFIGURATION INITIALE (CENTRALISÉE + 10 / 20 / 30 CASES)
// ==========================================
class RouletteScreen extends StatefulWidget {
  const RouletteScreen({super.key});

  @override
  State<RouletteScreen> createState() => _RouletteScreenState();
}

class _RouletteScreenState extends State<RouletteScreen> {
  int _selectedCount = 10; // 10, 20 ou 30 cases

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SelectPlayersScreen(
          title: '🎡 Roulette de la Malédiction',
          startButtonLabel: 'LANCER ($_selectedCount CASES) 🎡',
          minPlayers: 2,
          onStart: (players, _) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RouletteGameBoard(
                  initialPlayers: players,
                  initialSliceCount: _selectedCount,
                ),
              ),
            );
          },
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 92,
          child: Material(
            color: Colors.transparent,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [10, 20, 30].map((count) {
                final selected = _selectedCount == count;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ChoiceChip(
                    label: Text(
                      '$count cases',
                      style: TextStyle(
                        color: selected ? Colors.black : Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    selected: selected,
                    selectedColor: const Color(0xFFFACC15),
                    backgroundColor: Colors.black.withValues(alpha: 0.65),
                    onSelected: (_) => setState(() => _selectedCount = count),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 3. PLATEAU PRINCIPAL DE LA ROULETTE
// ==========================================
class RouletteGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final int initialSliceCount;
  final SeasonConfig? season;

  const RouletteGameBoard({
    super.key,
    required this.initialPlayers,
    this.initialSliceCount = 10,
    this.season,
  });

  @override
  State<RouletteGameBoard> createState() => _RouletteGameBoardState();
}

class _RouletteGameBoardState extends State<RouletteGameBoard>
    with SingleTickerProviderStateMixin {
  final math.Random _rand = math.Random();
  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  late final AnimationController _controller;
  Animation<double>? _animation;
  double _currentAngle = 0.0;
  bool _isSpinning = false;
  bool _isResultDialogOpen = false;
  bool _isDistributionOpen = false;
  bool _navigatedToEnd = false;
  _WheelSlice? _result;
  int _resultIndex = -1;
  int _currentPlayerIndex = 0;

  // Filigrane "AU TOUR DE X"
  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  // Toast de confirmation
  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  final List<_WheelSlice> _defaultSlices = const [
    _WheelSlice('DONNE 3', 'Distribue 3 gorgées à qui tu veux !', Color(0xFFE11D48), sips: 3),
    _WheelSlice('BOIS 2', 'Santé ! Tu bois 2 gorgées.', Color(0xFF7C3AED), sips: 2),
    _WheelSlice('TOUS SAUF TOI', 'Tout le groupe boit 1 gorgée sauf toi !', Color(0xFF0EA5E9), sips: 1),
    _WheelSlice('DUEL PFC', 'Duel Pierre-Feuille-Ciseaux : le perdant boit 4 gorgées.', Color(0xFFF59E0B), sips: 4),
    _WheelSlice('NOUVELLE RÈGLE', 'Invente une règle valable jusqu’à la fin de la partie.', Color(0xFF10B981), sips: 2),
    _WheelSlice('VOISINS', 'Tes voisins de gauche et de droite boivent 2 gorgées.', Color(0xFFEC4899), sips: 2),
    _WheelSlice('CUL SEC !', 'Courage… cul sec ou 5 grosses gorgées.', Color(0xFFDC2626), sips: 5),
    _WheelSlice('IMMUNITÉ', 'Tu es immunisé pour le prochain tour !', Color(0xFF14B8A6), sips: 0),
  ];

  late List<_WheelSlice> _slices;

  bool get _isUiLocked =>
      _isSpinning ||
      _isResultDialogOpen ||
      _isDistributionOpen ||
      _toastMessage != null ||
      _showTurnWatermark;

  String get _currentPlayer =>
      _players.isEmpty ? 'Joueur 1' : _players[_currentPlayerIndex % _players.length];
  String get _prevPlayer =>
      _players[(_currentPlayerIndex - 1 + _players.length) % _players.length];
  String get _nextPlayer =>
      _players[(_currentPlayerIndex + 1) % _players.length];

  /// Tire aléatoirement un adversaire différent du joueur actif.
  String _pickRandomOpponent(String current) {
    final others = _players.where((p) => p != current).toList();
    if (others.isEmpty) return current;
    return others[_rand.nextInt(others.length)];
  }

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (final p in _players) {
      _sipsTracker[p] = 0;
    }

    _slices = _buildSlicesFromPool(List.from(_defaultSlices));

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..addListener(() {
        if (_animation != null && mounted) {
          setState(() => _currentAngle = _animation!.value);
        }
      });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        HapticFeedback.heavyImpact();
        _computeResult();
      }
    });

    _init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentPlayer);
      }
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _syncMixSips() {
    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      mix.recordCurrentGameSips(Map<String, int>.from(_sipsTracker));
    }
  }

  List<_WheelSlice> _buildSlicesFromPool(List<_WheelSlice> pool) {
    final shuffled = List<_WheelSlice>.from(pool)..shuffle(_rand);
    final result = <_WheelSlice>[];
    for (int i = 0; i < widget.initialSliceCount; i++) {
      result.add(shuffled[i % shuffled.length]);
    }
    return result;
  }

  Future<void> _init() async {
    if (widget.season == null) {
      final season = await _loadRouletteSeason();
      if (mounted) setState(() => _season = season);
    }
    await _loadSlicesFromJson();
    await PlayerAvatarService.loadAll();
    if (mounted) setState(() {});
  }

  Future<void> _loadSlicesFromJson() async {
    try {
      final raw = await rootBundle.loadString('data/roulette.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final rawSlices = data['slices'] as List?;
      debugPrint('✅ roulette.json chargé : ${rawSlices?.length ?? 0} cases trouvées');

      if (rawSlices != null && rawSlices.isNotEmpty) {
        final loaded = rawSlices.whereType().map((item) {
          final map = Map<String, dynamic>.from(item);
          final label = _cleanHtmlEntities((map['label'] ?? 'DÉFI').toString());
          final detail = _cleanHtmlEntities((map['detail'] ?? '').toString());
          final rawSips = map['sips'];
          final parsedSips = rawSips is int
              ? rawSips
              : int.tryParse(rawSips?.toString() ?? '') ??
                  _extractSipsFromText(label, detail, fallback: 2);

          return _WheelSlice(
            label,
            detail,
            _parseHexColor((map['color'] ?? '#7C3AED').toString()),
            emoji: (map['emoji'] ?? '').toString(),
            sips: parsedSips,
          );
        }).toList();
        if (mounted && loaded.isNotEmpty) {
          setState(() {
            _slices = _buildSlicesFromPool(loaded);
          });
        }
      }
    } catch (e) {
      debugPrint('❌ ERREUR chargement data/roulette.json : $e');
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

  void _removeCurrentSliceAndAdvance() {
    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _finishGame();
      return;
    }

    if (mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer) {
      _syncMixSips();
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) return;
    }
    if (_resultIndex >= 0 && _resultIndex < _slices.length) {
      setState(() {
        _slices.removeAt(_resultIndex);
        _resultIndex = -1;
        _result = null;
      });
    } else {
      setState(() => _result = null);
    }

    if (_slices.isEmpty) {
      _finishGame();
      return;
    }

    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
    });
    _triggerTurnWatermark(_currentPlayer);
  }

  void _showToastAndAdvance(String msg, {Color color = const Color(0xFFFF2A75)}) {
    _toastTimer?.cancel();
    setState(() {
      _toastMessage = msg;
      _toastColor = color;
    });
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
      _removeCurrentSliceAndAdvance();
    });
  }

  void _spin() {
    if (_isUiLocked || _slices.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _isSpinning = true;
      _result = null;
      _resultIndex = -1;
    });

    final extraTurns = (5 + _rand.nextInt(4)) * 2 * math.pi;
    final randomOffset = _rand.nextDouble() * 2 * math.pi;
    final target = _currentAngle + extraTurns + randomOffset;

    _animation = Tween<double>(begin: _currentAngle, end: target).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
    );
    _controller
      ..reset()
      ..forward();
  }

  void _computeResult() {
    if (_slices.isEmpty) return;
    final sliceAngle = (2 * math.pi) / _slices.length;
    final normalized =
        (2 * math.pi - (_currentAngle % (2 * math.pi))) % (2 * math.pi);
    final index = (normalized / sliceAngle).floor() % _slices.length;
    final slice = _slices[index];

    setState(() {
      _isSpinning = false;
      _resultIndex = index;
      _result = slice;
    });

    _showResultOverlay(slice);
  }

  bool _isAutoEffectSlice(_WheelSlice slice) {
    final upper = slice.label.toUpperCase();
    return upper.contains('DONNE') ||
        upper.startsWith('BOIS ') ||
        upper.contains('TOUS SAUF TOI') ||
        upper.contains('VOISINS') ||
        upper.contains('CUL SEC') ||
        upper.contains('DUEL') ||
        upper.contains('IMMUNITÉ') ||
        upper.contains('IMMUNITE');
  }

  void _showResultOverlay(_WheelSlice slice) {
    final p = _currentPlayer;
    final upper = slice.label.toUpperCase();
    final isAuto = _isAutoEffectSlice(slice);
    final isDuel = upper.contains('DUEL');
    final int sips = slice.effectiveSips;
    final String? opponent = isDuel ? _pickRandomOpponent(p) : null;

    _isResultDialogOpen = true;
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Résultat Roulette',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, _, _) => const SizedBox.shrink(),
      transitionBuilder: (ctx, animation, _, _) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.78, end: 1.0).animate(curved),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_season.surface, const Color(0xFF0A0818)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: slice.color, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: slice.color.withValues(alpha: 0.45),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isDuel && opponent != null) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            PlayerAvatar(
                                name: p, size: 52, borderColor: slice.color),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'VS',
                                style: TextStyle(
                                  color: Color(0xFFFACC15),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            PlayerAvatar(
                                name: opponent,
                                size: 52,
                                borderColor: slice.color),
                          ],
                        ),
                      ] else ...[
                        PlayerAvatar(
                          name: p,
                          size: 56,
                          borderColor: slice.color,
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        slice.displayEmoji,
                        style: const TextStyle(fontSize: 36),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        slice.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: slice.color,
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isDuel && opponent != null
                            ? '$p affronte $opponent !\n${slice.detail}'
                            : slice.detail,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      if (!isAuto) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: slice.color.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Si tu refuses : $sips gorgée(s) 🍺',
                            style: TextStyle(
                              color: slice.color,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      if (isAuto)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: slice.color,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              _isResultDialogOpen = false;
                              Navigator.pop(ctx);
                              _applySliceEffect(slice, duelOpponent: opponent);
                            },
                            child: Text(
                              isDuel
                                  ? 'DÉSIGNER LE PERDANT ⚔️'
                                  : 'APPLIQUER & SUIVANT ➜',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        )
                      else ...[
                        // Bouton RÉUSSI / FAIT
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981),
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              _isResultDialogOpen = false;
                              Navigator.pop(ctx);
                              _showToastAndAdvance(
                                '✅ $p a relevé le défi !',
                                color: const Color(0xFF10B981),
                              );
                            },
                            child: const Text(
                              'FAIT / RÉUSSI ✅',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Bouton REFUSÉ -> AJOUTE LES GORGÉES AU COMPTEUR
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE11D48),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              _isResultDialogOpen = false;
                              Navigator.pop(ctx);
                              setState(() {
                                _sipsTracker[p] =
                                    (_sipsTracker[p] ?? 0) + sips;
                              });
                              _syncMixSips();
                              _showToastAndAdvance(
                                '🍺 $p boit $sips gorgée(s) !',
                                color: const Color(0xFFE11D48),
                              );
                            },
                            child: Text(
                              'REFUSÉ : JE BOIS $sips 🍺',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ).then((_) {
      _isResultDialogOpen = false;
    });
  }

  void _applySliceEffect(_WheelSlice slice, {String? duelOpponent}) {
    final p = _currentPlayer;
    final upper = slice.label.toUpperCase();
    final int numVal = slice.effectiveSips;

    if (upper.contains('DONNE')) {
      _showDistributionDialog(p, numVal);
    } else if (upper.startsWith('BOIS ')) {
      _sipsTracker[p] = (_sipsTracker[p] ?? 0) + numVal;
      _syncMixSips();
      _showToastAndAdvance('🍺 $p boit $numVal gorgée(s) !');
    } else if (upper.contains('TOUS SAUF TOI')) {
      for (final player in _players) {
        if (player != p) {
          _sipsTracker[player] = (_sipsTracker[player] ?? 0) + 1;
        }
      }
      _syncMixSips();
      _showToastAndAdvance('🍻 Tout le monde boit sauf $p !');
    } else if (upper.contains('VOISINS')) {
      final prev = _prevPlayer;
      final next = _nextPlayer;
      _sipsTracker[prev] = (_sipsTracker[prev] ?? 0) + 2;
      if (next != prev) {
        _sipsTracker[next] = (_sipsTracker[next] ?? 0) + 2;
      }
      _syncMixSips();
      _showToastAndAdvance('↔️ $prev et $next boivent 2 gorgées !');
    } else if (upper.contains('CUL SEC')) {
      _sipsTracker[p] = (_sipsTracker[p] ?? 0) + 5;
      _syncMixSips();
      _showToastAndAdvance('💥 $p : CUL SEC ! 🍺');
    } else if (upper.contains('DUEL')) {
      final opponent = duelOpponent ?? _pickRandomOpponent(p);
      _showDuelLoserDialog(p, opponent, numVal);
    } else if (upper.contains('IMMUNITÉ') || upper.contains('IMMUNITE')) {
      _showToastAndAdvance('🛡️ $p est immunisé !',
          color: const Color(0xFF14B8A6));
    } else {
      _removeCurrentSliceAndAdvance();
    }
  }

  /// Affiche les 2 adversaires tirés au sort pour le duel.
  void _showDuelLoserDialog(String player1, String player2, int penalty) {
    final duelists = [player1, if (player2 != player1) player2];
    _isDistributionOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '⚔️ Qui a perdu le Duel ?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFF59E0B),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: duelists.map((player) {
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: ListTile(
                leading: PlayerAvatar(
                  name: player,
                  size: 38,
                  borderColor: const Color(0xFFF59E0B),
                ),
                title: Text(
                  player,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                trailing: Text(
                  '+$penalty 🍺',
                  style: const TextStyle(
                    color: Color(0xFFFACC15),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                onTap: () {
                  setState(() {
                    _sipsTracker[player] =
                        (_sipsTracker[player] ?? 0) + penalty;
                  });
                  _syncMixSips();
                  _isDistributionOpen = false;
                  Navigator.pop(ctx);
                  _showToastAndAdvance(
                      '⚔️ $player perd le duel et boit $penalty gorgées !');
                },
              ),
            );
          }).toList(),
        ),
      ),
    ).then((_) {
      _isDistributionOpen = false;
    });
  }

  void _showDistributionDialog(String giver, int sipsToGive) {
    final Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = sipsToGive;
    const Color accent = Color(0xFF10B981);

    _isDistributionOpen = true;

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Distribution',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, _, _) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, _, _) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.78, end: 1.0).animate(curved),
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return Center(
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 24),
                      constraints: const BoxConstraints(maxWidth: 460),
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_season.surface, const Color(0xFF0A0818)],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                            color: accent.withValues(alpha: 0.85), width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('👉', style: TextStyle(fontSize: 38)),
                          const SizedBox(height: 6),
                          const Text(
                            'DISTRIBUTION !',
                            style: TextStyle(
                              color: accent,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$giver distribue $sipsToGive gorgée(s)',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            remainingSips == 0
                                ? 'Toutes les gorgées sont distribuées ✅'
                                : 'Restant à donner : $remainingSips 🍺',
                            style: TextStyle(
                              color: remainingSips == 0
                                  ? accent
                                  : const Color(0xFFFFB800),
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.of(context).size.height * 0.42,
                            ),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: _players.length,
                              itemBuilder: (context, index) {
                                final player = _players[index];
                                final assigned = distribution[player]!;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: assigned > 0
                                          ? accent.withValues(alpha: 0.65)
                                          : Colors.white.withValues(alpha: 0.08),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      PlayerAvatar(
                                        name: player,
                                        size: 36,
                                        borderColor: assigned > 0
                                            ? accent
                                            : Colors.white24,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          player,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: assigned > 0
                                                ? FontWeight.w900
                                                : FontWeight.w600,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: assigned > 0
                                            ? () => setDialogState(() {
                                                  distribution[player] =
                                                      assigned - 1;
                                                  remainingSips++;
                                                })
                                            : null,
                                        child: Container(
                                          width: 34,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: assigned > 0
                                                ? Colors.white
                                                    .withValues(alpha: 0.14)
                                                : Colors.white
                                                    .withValues(alpha: 0.04),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            Icons.remove_rounded,
                                            color: assigned > 0
                                                ? Colors.white
                                                : Colors.white24,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 30,
                                        child: Text(
                                          '$assigned',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: assigned > 0
                                                ? accent
                                                : Colors.white54,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: remainingSips > 0
                                            ? () => setDialogState(() {
                                                  distribution[player] =
                                                      assigned + 1;
                                                  remainingSips--;
                                                })
                                            : null,
                                        child: Container(
                                          width: 34,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: remainingSips > 0
                                                ? accent
                                                : Colors.white
                                                    .withValues(alpha: 0.06),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            Icons.add_rounded,
                                            color: remainingSips > 0
                                                ? Colors.black
                                                : Colors.white24,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: remainingSips == 0
                                    ? accent
                                    : Colors.grey.shade700,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: remainingSips == 0
                                  ? () {
                                      setState(() {
                                        distribution.forEach((p, sips) {
                                          _sipsTracker[p] =
                                              (_sipsTracker[p] ?? 0) + sips;
                                        });
                                      });
                                      _syncMixSips();
                                      _isDistributionOpen = false;
                                      Navigator.pop(context);
                                      _removeCurrentSliceAndAdvance();
                                    }
                                  : null,
                              child: const Text(
                                'VALIDER & SUIVANT 🚀',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    ).then((_) {
      _isDistributionOpen = false;
    });
  }

  void _finishGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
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
          gameTitle: '🎡 Roulette de la Malédiction',
          gameKey: 'roulette',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => RouletteGameBoard(
                  initialPlayers: _players,
                  initialSliceCount: widget.initialSliceCount,
                  season: _season,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('📜 Règles : Roulette',
            style: TextStyle(
                color: _season.primary, fontWeight: FontWeight.bold)),
        content: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('• À ton tour, appuie sur la roue pour la faire tourner.',
                style: TextStyle(color: Colors.white70, height: 1.4)),
            Text('• Sur un Défi ou une Vérité : réussis-le ou bois les gorgées indiquées.',
                style: TextStyle(color: Colors.white70, height: 1.4)),
            Text('• Chaque case jouée est retirée de la roue.',
                style: TextStyle(color: Colors.white70, height: 1.4)),
            Text('• Quand il n’y a plus aucune case, la partie se termine !',
                style: TextStyle(
                    color: Color(0xFFFFB800),
                    height: 1.4,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Compris !',
                style: TextStyle(
                    color: _season.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLeaderboardDialog() {
    final sorted = _sipsTracker.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🏆 Compteur de Gorgées',
            style: TextStyle(
                color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sorted.length,
            itemBuilder: (context, index) {
              final entry = sorted[index];
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: index == 0
                          ? const Color(0xFFFFB800)
                          : Colors.white10),
                ),
                child: Row(
                  children: [
                    PlayerAvatar(
                      name: entry.key,
                      size: 32,
                      borderColor: index == 0
                          ? const Color(0xFFFFB800)
                          : _season.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${index + 1}. ${entry.key}',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: index == 0
                                ? FontWeight.bold
                                : FontWeight.normal),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text('${entry.value} 🍺',
                        style: TextStyle(
                            color: _season.primary,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Fermer', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  void _showAddPlayerDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('👤 Ajouter un joueur',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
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
            child:
                const Text('Annuler', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _season.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              if (_players.any((p) => p.toLowerCase() == name.toLowerCase())) {
                return;
              }
              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _RouletteSavedPlayers.save(_players);

              final mix = FiestaMixManager.instance;
              if (mix.isActive && !mix.isCompleted) {
                if (!mix.players.contains(name)) mix.players.add(name);
                mix.totalSips.putIfAbsent(name, () => 0);
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ajouter',
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;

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
                    s.backgroundBottom.withValues(alpha: 0.90),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                child: Column(
                  children: [
                    // HEADER UNIFIÉ
                    Row(
                      children: [
                        IconButton(
                          onPressed: _isUiLocked ? null : () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.18)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '🎡 Roulette',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${_slices.length} / ${widget.initialSliceCount} CASES • ${_players.length} JOUEURS',
                                style: const TextStyle(
                                  color: Color(0xFFFFB800),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.help_outline_rounded, color: s.primary),
                          onPressed: _isUiLocked ? null : _showRulesDialog,
                        ),
                        IconButton(
                          icon: const Icon(Icons.person_add_alt_1_rounded,
                              color: Color(0xFF10B981)),
                          onPressed: _isUiLocked ? null : _showAddPlayerDialog,
                        ),
                        IconButton(
                          icon: const Icon(Icons.emoji_events_outlined,
                              color: Color(0xFFFFB800)),
                          onPressed: _isUiLocked ? null : _showLeaderboardDialog,
                        ),
                        IconButton(
                          icon: const Icon(Icons.stop_circle_outlined,
                              color: Color(0xFFFF2A75)),
                          tooltip: 'Arrêter la partie',
                          onPressed: _isUiLocked ? null : _finishGame,
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // JOUEUR ACTIF
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        PlayerAvatar(
                          name: _currentPlayer,
                          size: 38,
                          borderColor: s.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Tour de ${_currentPlayer.toUpperCase()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Roue + pointeur fin à droite (style fête foraine)
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Stack(
                            alignment: Alignment.centerRight,
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: GestureDetector(
                                  onTap: _isUiLocked ? null : _spin,
                                  child: Transform.rotate(
                                    angle: _currentAngle,
                                    child: CustomPaint(
                                      painter: _WheelPainter(
                                        _slices,
                                        const Color(0xFFDC2626),
                                        const Color(0xFFFACC15),
                                      ),
                                      child: const SizedBox.expand(),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -12,
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    size: const Size(44, 34),
                                    painter: _PointerPainter(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Résultat
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _result != null
                            ? _result!.color.withValues(alpha: 0.2)
                            : Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _result != null
                              ? _result!.color
                              : s.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        _isSpinning
                            ? 'La roue tourne...'
                            : (_result?.label ??
                                'Appuie sur la roue pour tourner 🎡'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: s.primary,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _isUiLocked ? null : _spin,
                        child: Text(
                          _isSpinning ? 'EN COURS...' : 'TOURNER LA ROUE',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // TOAST TEMPORAIRE
          if (_toastMessage != null)
            Positioned.fill(
              child: AbsorbPointer(
                absorbing: true,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.45),
                  alignment: Alignment.center,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 28),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: _toastColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      _toastMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // FILIGRANE "AU TOUR DE X"
          if (_showTurnWatermark && _players.isNotEmpty)
            Positioned.fill(
              child: AbsorbPointer(
                absorbing: true,
                child: AnimatedOpacity(
                  opacity: _showTurnWatermark ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.35),
                    alignment: Alignment.center,
                    child: AnimatedScale(
                      scale: _showTurnWatermark ? 1.0 : 0.82,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PlayerAvatar(
                            name: _turnWatermarkName.isEmpty
                                ? _currentPlayer
                                : _turnWatermarkName,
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
                            (_turnWatermarkName.isEmpty
                                    ? _currentPlayer
                                    : _turnWatermarkName)
                                .toUpperCase(),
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

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final tabRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.56, h * 0.08, w * 0.44, h * 0.84),
      topRight: const Radius.circular(3),
      bottomRight: const Radius.circular(3),
    );
    canvas.drawRRect(
      tabRect,
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawRRect(
      tabRect,
      Paint()
        ..color = const Color(0xFF991B1B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final needlePath = Path()
      ..moveTo(0, h / 2)
      ..lineTo(w * 0.92, h * 0.34)
      ..lineTo(w * 0.92, h * 0.66)
      ..close();

    canvas.drawShadow(needlePath, Colors.black.withValues(alpha: 0.45), 3, false);
    canvas.drawPath(needlePath, Paint()..color = Colors.white);

    canvas.drawCircle(
      Offset(w * 0.80, h / 2),
      2.6,
      Paint()..color = const Color(0xFF1F2937),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WheelPainter extends CustomPainter {
  final List<_WheelSlice> slices;
  final Color centerColor;
  final Color borderColor;
  _WheelPainter(this.slices, this.centerColor, this.borderColor);

  @override
  void paint(Canvas canvas, Size size) {
    if (slices.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 2;
    final rimThickness = outerRadius * 0.085;
    final wheelRadius = outerRadius - rimThickness;
    final rect = Rect.fromCircle(center: center, radius: wheelRadius);
    final sliceAngle = (2 * math.pi) / slices.length;

    canvas.drawCircle(
      center,
      outerRadius,
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()
        ..color = const Color(0xFF991B1B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final bulbCount = math.max(12, slices.length);
    final bulbRadius = outerRadius - rimThickness / 2;
    for (int i = 0; i < bulbCount; i++) {
      final angle = i * ((2 * math.pi) / bulbCount);
      final bx = center.dx + math.cos(angle) * bulbRadius;
      final by = center.dy + math.sin(angle) * bulbRadius;
      canvas.drawCircle(
        Offset(bx, by),
        rimThickness * 0.28,
        Paint()..color = Colors.white.withValues(alpha: 0.92),
      );
    }

    final double fontSize = slices.length > 20
        ? 7.5
        : slices.length > 12
            ? 8.8
            : 10.5;
    final double badgeRadius = slices.length > 20
        ? wheelRadius * 0.095
        : wheelRadius * 0.12;

    for (int i = 0; i < slices.length; i++) {
      final startAngle = i * sliceAngle;
      final midAngle = startAngle + sliceAngle / 2;
      final slice = slices[i];

      canvas.drawArc(
        rect,
        startAngle,
        sliceAngle,
        true,
        Paint()
          ..color = slice.color
          ..style = PaintingStyle.fill,
      );

      canvas.drawArc(
        rect,
        startAngle,
        sliceAngle,
        true,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(midAngle);

      final emojiX = wheelRadius * 0.80;
      canvas.drawCircle(
        Offset(emojiX, 0),
        badgeRadius,
        Paint()..color = Colors.white.withValues(alpha: 0.26),
      );
      final emojiTp = TextPainter(
        text: TextSpan(
          text: slice.displayEmoji,
          style: TextStyle(fontSize: badgeRadius * 1.18),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      emojiTp.paint(
        canvas,
        Offset(emojiX - emojiTp.width / 2, -emojiTp.height / 2),
      );

      final textTp = TextPainter(
        text: TextSpan(
          text: slice.shortHint,
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 3,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: wheelRadius * 0.42);

      textTp.paint(
        canvas,
        Offset(wheelRadius * 0.25, -textTp.height / 2),
      );

      canvas.restore();
    }

    final centerR = wheelRadius * 0.20;
    canvas.drawCircle(
      center,
      centerR,
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawCircle(
      center,
      centerR,
      Paint()
        ..color = const Color(0xFF991B1B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      center,
      centerR * 0.78,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final starTp = TextPainter(
      text: TextSpan(
        text: '★',
        style: TextStyle(
          color: const Color(0xFFFEE2E2),
          fontSize: centerR * 1.15,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    starTp.paint(
      canvas,
      Offset(center.dx - starTp.width / 2, center.dy - starTp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      oldDelegate.slices.length != slices.length ||
      oldDelegate.slices != slices ||
      oldDelegate.borderColor != borderColor;
}