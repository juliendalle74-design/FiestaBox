import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';
import '../season_theme.dart';
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../select_players_screen.dart';
import '../packs_vip/cinema_clap_mini_game.dart';
import '../packs_vip/casino_slot_mini_game.dart';
import '../packs_vip/pirate_chest_mini_game.dart';
import '../packs_vip/y2k_disc_mini_game.dart';
import '../packs_vip/campus_grade_mini_game.dart';
import '../packs_vip/voyage_passport_mini_game.dart';
import '../packs_vip/apocalypse_radar_mini_game.dart';
import '../packs_vip/penalty_mini_game.dart';

// ==========================================
// 0. UTILITAIRES PARTAGÉS (JOUEURS)
// ==========================================
class _SeasonSavedPlayers {
  static const String _key = 'fiesta_saved_players';

  static Future<void> save(List<String> players) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, players);
  }
}

// ==========================================
// 1. MODÈLE DE CARTE SAISONNIÈRE / PACK VIP
// ==========================================
class SeasonCard {
  final String id;
  final String type; // DÉFI, QUIZ, RÈGLE, VOTE, MIME, BLUFF, DUEL, CHRONO, VRAI_FAUX, BOMBE
  final String text;
  final int sips;
  final List<String>? options; // Propositions pour les Quiz QCM
  final int? answer; // Index de la bonne réponse (0 à 3) pour QCM
  final bool? boolAnswer; // Réponse booléenne pour VRAI_FAUX / BLUFF
  final int? duration; // Durée en secondes pour CHRONO / MIME
  final String? image; // URL d'image optionnelle

  SeasonCard({
    required this.id,
    required this.type,
    required this.text,
    required this.sips,
    this.options,
    this.answer,
    this.boolAnswer,
    this.duration,
    this.image,
  });

  bool get isQcm => options != null && options!.length >= 2 && answer != null;
  bool get hasImage => image != null && image!.isNotEmpty;

  factory SeasonCard.fromJson(Map<String, dynamic> json) {
    final rawAnswer = json['answer'];
    return SeasonCard(
      id: json['id']?.toString() ?? '',
      type: (json['type']?.toString() ?? 'DÉFI').toUpperCase(),
      text: (json['text']?.toString() ?? '')
          .replaceFirst(RegExp(r'^J-\d+\s*[:\-–—]\s*', caseSensitive: false), '')
          .replaceAll(RegExp(r'\s*\(Round\s*\d+\)\s*$', caseSensitive: false), ''),
      sips: json['sips'] is int ? json['sips'] : 2,
      options: json['options'] is List
          ? (json['options'] as List).map((e) => e.toString()).toList()
          : null,
      answer: rawAnswer is int ? rawAnswer : null,
      boolAnswer: rawAnswer is bool ? rawAnswer : null,
      duration: json['duration'] is int ? json['duration'] : null,
      image: json['image']?.toString(),
    );
  }
}

// ==========================================
// 2. PAGE D'ACCUEIL / RÈGLES SAISON (AVANT JOUEURS)
// ==========================================
class SeasonEventSetupScreen extends StatefulWidget {
  final SeasonConfig season;
  final String? jsonUrl;

  const SeasonEventSetupScreen({
    super.key,
    required this.season,
    this.jsonUrl,
  });

  @override
  State<SeasonEventSetupScreen> createState() => _SeasonEventSetupScreenState();
}

class _SeasonEventSetupScreenState extends State<SeasonEventSetupScreen> {
  static const List<int?> _limitOptions = [50, 100, 150, null];
  int? _selectedLimit = 50;
  bool _isOpeningPlayers = false;

  bool get _isVipPack => widget.season.badgeText == 'PACK VIP';

  void _openPlayerSelection() {
    if (_isOpeningPlayers) return;
    setState(() => _isOpeningPlayers = true);

    final s = widget.season;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectPlayersScreen(
          title: '${s.icon} Mode ${s.name}',
          startButtonLabel: 'LANCER L\'ÉVÉNEMENT ${s.icon}',
          limitLabel: 'LIMITE DE MANCHES',
          limitOptions: _limitOptions,
          initialLimit: _selectedLimit,
          onStart: (players, limit) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SeasonEventGameBoard(
                  initialPlayers: players,
                  season: s,
                  maxRounds: limit,
                  jsonUrl: widget.jsonUrl,
                ),
              ),
            );
          },
        ),
      ),
    ).whenComplete(() {
      if (mounted) setState(() => _isOpeningPlayers = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.season;
    final daysLeft = SeasonManager.daysRemaining(s.season);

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
                    Colors.black.withValues(alpha: 0.42),
                    s.backgroundBottom.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isOpeningPlayers,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(alpha: 0.45),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${s.icon} Mode ${s.name}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: s.surface.withValues(alpha: 0.78),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: s.primary.withValues(alpha: 0.55), width: 1.6),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${s.icon} ${s.name}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    s.subtitle,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.85),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _MetaPill(label: '👥 2+ joueurs', color: s.primary),
                                      _MetaPill(
                                        label: _isVipPack ? '👑 Pack VIP' : '🎯 +20 défis / jour',
                                        color: const Color(0xFF10B981),
                                      ),
                                      _MetaPill(
                                        label: _isVipPack
                                            ? '♾️ Pack permanent'
                                            : (daysLeft == 0 ? '⏳ Jour J' : '⏳ J-$daysLeft restants'),
                                        color: const Color(0xFFFFB800),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'COMMENT JOUER',
                                    style: TextStyle(
                                      color: s.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _isVipPack
                                        ? '• Chaque pack VIP possède sa propre mécanique interactive (Tir au but, Mime, Bluff, Duel, Chrono, Vrai/Faux, Bombe).'
                                        : '• +20 nouveaux défis ajoutés et cumulés chaque jour jusqu\'au Jour J.',
                                    style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.45),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    '• Réussis l\'épreuve pour distribuer les gorgées, sinon bois la pénalité.',
                                    style: TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.45),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'LIMITE DE MANCHES',
                              style: TextStyle(
                                color: s.primary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: _limitOptions.map((limit) {
                                final isSel = _selectedLimit == limit;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: GestureDetector(
                                      onTap: () => setState(() => _selectedLimit = limit),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isSel ? s.primary : s.surface.withValues(alpha: 0.78),
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(
                                            color: isSel ? Colors.white : Colors.white24,
                                            width: isSel ? 1.8 : 1,
                                          ),
                                        ),
                                        child: Text(
                                          limit == null ? '∞' : '$limit',
                                          style: TextStyle(
                                            color: isSel ? Colors.black : Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SeasonButton3D(
                      label: _isOpeningPlayers ? 'CHARGEMENT...' : 'CHOISIR LES JOUEURS & LANCER ${s.icon}',
                      color: s.primary,
                      textColor: Colors.black,
                      onTap: _openPlayerSelection,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final Color color;

  const _MetaPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ==========================================
// 3. ÉCRAN PRINCIPAL DU JEU (DESIGN 3D + 8 MÉCANIQUES)
// ==========================================
class SeasonEventGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig season;
  final int? maxRounds;
  final String? jsonUrl;

  const SeasonEventGameBoard({
    super.key,
    required this.initialPlayers,
    required this.season,
    this.maxRounds,
    this.jsonUrl,
  });

  @override
  State<SeasonEventGameBoard> createState() => _SeasonEventGameBoardState();
}

class _SeasonEventGameBoardState extends State<SeasonEventGameBoard> {
  static const String _baseSaisonsUrl =
      'https://raw.githubusercontent.com/juliendalle74-design/FiestaBox/refs/heads/main/data/saisons';
  static const String _baseVipPacksUrl =
      'https://raw.githubusercontent.com/juliendalle74-design/FiestaBox/refs/heads/main/data/packs_vip';

  bool get _isVipPack => widget.season.badgeText == 'PACK VIP';

  String get _activeJsonUrl {
    if (widget.jsonUrl != null) return widget.jsonUrl!;
    if (_isVipPack) {
      final slug = _seasonKey(widget.season.name);
      return '$_baseVipPacksUrl/$slug.json';
    }
    final key = SeasonManager.jsonKeyForSeason(widget.season.season);
    return '$_baseSaisonsUrl/$key.json';
  }

  final Random _rng = Random();
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  List<SeasonCard> _cards = [];
  int _daysRemaining = 0;
  bool _isLoading = true;
  bool _isDistributionOpen = false;
  bool _navigatedToEnd = false;

  int _currentPlayerIndex = 0;
  int _roundsPlayed = 0;
  SeasonCard? _currentCard;

  // Mini-jeu déclencheur pour tous les Packs VIP
  bool _showMiniGame = false;
  // Multiplicateur ×2 déclenché par un JACKPOT (3 symboles identiques) au Casino
  bool _isJackpotDouble = false;
  // Note sur 5 tirée par le mini-jeu Campus (devient l'enjeu de gorgées de la manche)
  int? _campusGradeSips;

  // État QCM / VRAI_FAUX
  int? _selectedOptionIndex;
  bool? _selectedBoolAnswer;
  bool _isCheckingQcm = false;
  Timer? _qcmTimer;

  // État MIME / BLUFF (révélation secrète)
  bool _isSecretRevealed = false;

  // État DUEL
  String? _duelOpponent;

  // État CHRONO / BOMBE
  bool _isTimerRunning = false;
  bool _isTimerFinished = false;
  int _timerTotalSeconds = 5;
  int _timerRemainingSeconds = 5;
  Timer? _mechanicTimer;

  // Filigrane "AU TOUR DE X"
  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  double _rotateX = 0.0;
  double _rotateY = 0.0;

  bool get _isUiLocked =>
      _isCheckingQcm ||
      _isDistributionOpen ||
      _toastMessage != null ||
      _showTurnWatermark;

  String get _currentPlayer =>
      _players.isEmpty ? 'Joueur 1' : _players[_currentPlayerIndex % _players.length];

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    for (final p in _players) {
      _sipsTracker[p] = 0;
    }
    _daysRemaining = _isVipPack ? 0 : SeasonManager.daysRemaining(widget.season.season);
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentPlayer);
      }
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _qcmTimer?.cancel();
    _watermarkTimer?.cancel();
    _mechanicTimer?.cancel();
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
    _watermarkTimer = Timer(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      setState(() => _showTurnWatermark = false);
    });
  }

  void _showToast(String msg, {Color color = const Color(0xFFFF2A75)}) {
    _toastTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _toastMessage = msg;
      _toastColor = color;
    });
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
    });
  }

  String _seasonKey(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[àâä]'), 'a')
        .replaceAll(RegExp(r'[îï]'), 'i')
        .replaceAll(RegExp(r'[ôö]'), 'o')
        .replaceAll(RegExp(r'[ùûü]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  String _normalizeText(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[àâä]'), 'a')
        .replaceAll(RegExp(r'[îï]'), 'i')
        .replaceAll(RegExp(r'[ôö]'), 'o')
        .replaceAll(RegExp(r'[ùûü]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  String get _storageKey {
    final slug = _seasonKey(widget.season.name);
    if (_isVipPack) return 'vip_$slug';
    return SeasonManager.jsonKeyForSeason(widget.season.season);
  }

  List<SeasonCard> _parseCardList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType()
        .map((e) => SeasonCard.fromJson(Map<String, dynamic>.from(e)))
        .where((c) => c.text.trim().isNotEmpty)
        .toList();
  }

  void _addUniqueCards(
    List<SeasonCard> target,
    List<SeasonCard> candidates,
    Set<String> seenIds,
    Set<String> seenTexts,
  ) {
    for (final card in candidates) {
      final normText = _normalizeText(card.text);
      if (card.id.isNotEmpty && seenIds.contains(card.id)) continue;
      if (!card.hasImage && normText.isNotEmpty && seenTexts.contains(normText)) continue;
      target.add(card);
      if (card.id.isNotEmpty) seenIds.add(card.id);
      if (!card.hasImage && normText.isNotEmpty) seenTexts.add(normText);
    }
  }

  List<SeasonCard> _extractCardsForSeason(Map<String, dynamic> decoded, String key) {
    final entry = decoded[key] ?? decoded['default'];

    if (entry is List) {
      final merged = <SeasonCard>[];
      _addUniqueCards(merged, _parseCardList(entry), <String>{}, <String>{});
      return merged;
    }

    if (entry is Map) {
      final map = Map<String, dynamic>.from(entry);
      final pool = _parseCardList(map['pool']);
      final merged = <SeasonCard>[];
      final seenIds = <String>{};
      final seenTexts = <String>{};

      if (_isVipPack) {
        if (pool.isNotEmpty) {
          _addUniqueCards(merged, pool, seenIds, seenTexts);
          return merged;
        }
        final byDayRaw = map['by_day'];
        if (byDayRaw is Map) {
          for (final v in byDayRaw.values) {
            _addUniqueCards(merged, _parseCardList(v), seenIds, seenTexts);
          }
          if (merged.isNotEmpty) return merged;
        }
        return const [];
      }

      final byDayRaw = map['by_day'];
      final byDay = byDayRaw is Map ? Map<String, dynamic>.from(byDayRaw) : const <String, dynamic>{};

      final unlockedDays = byDay.keys
          .map((k) => int.tryParse(k.toString()))
          .whereType<int>()
          .where((day) => day >= _daysRemaining)
          .toList()
        ..sort((a, b) => b.compareTo(a));

      for (final day in unlockedDays) {
        _addUniqueCards(merged, _parseCardList(byDay['$day']), seenIds, seenTexts);
      }

      _addUniqueCards(merged, pool, seenIds, seenTexts);

      if (merged.isNotEmpty) return merged;
    }

    return const [];
  }

  Future<void> _loadData() async {
    await PlayerAvatarService.loadAll();
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'cache_${_activeJsonUrl.hashCode}';
    String? rawJson;

    try {
      final res = await http.get(Uri.parse(_activeJsonUrl)).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        rawJson = utf8.decode(res.bodyBytes);
        await prefs.setString(cacheKey, rawJson);
      }
    } catch (_) {
      rawJson = prefs.getString(cacheKey);
    }

    if (rawJson != null) {
      try {
        final decoded = jsonDecode(rawJson);
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          final slug = _seasonKey(widget.season.name);
          final primaryKey = _isVipPack
              ? slug
              : SeasonManager.jsonKeyForSeason(widget.season.season);

          if (map.containsKey('by_day') || map.containsKey('pool')) {
            _cards = _extractCardsForSeason({primaryKey: map}, primaryKey);
          } else {
            _cards = _extractCardsForSeason(map, primaryKey);
            if (_cards.isEmpty && !_isVipPack) {
              _cards = _extractCardsForSeason(map, slug);
            }
          }
        }
      } catch (_) {}
    }

    if (_cards.isEmpty) {
      _cards = [
        SeasonCard(
          id: 'fb_1',
          type: 'DÉFI',
          text: 'Fais un toast spécial ${widget.season.name} et distribue 2 gorgées !',
          sips: 2,
        ),
        SeasonCard(
          id: 'fb_2',
          type: 'QUIZ',
          text: 'Cite 3 choses typiques de ${widget.season.name} en moins de 5 secondes.',
          sips: 3,
        ),
        SeasonCard(
          id: 'fb_3',
          type: 'VOTE',
          text: 'Qui aime le plus ${widget.season.name} ici ? La personne désignée boit 2 gorgées.',
          sips: 2,
        ),
      ];
    }

    await _pickNextCard();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickNextCard() async {
    _mechanicTimer?.cancel();
    final prefs = await SharedPreferences.getInstance();
    final seenKey = _isVipPack
        ? 'seen_season_$_storageKey'
        : 'seen_season_${_storageKey}_d$_daysRemaining';
    final seen = prefs.getStringList(seenKey) ?? [];

    var available = _cards.where((c) => !seen.contains(c.id)).toList();
    if (available.isEmpty) {
      await prefs.remove(seenKey);
      seen.clear();
      available = List.from(_cards);
    }

    final isVoyage = _seasonKey(widget.season.name) == 'voyage';
    SeasonCard picked;
    if (isVoyage) {
      final flags = available.where((c) => c.id.startsWith('voy_flag_')).toList();
      final others = available.where((c) => !c.id.startsWith('voy_flag_')).toList();

      if (flags.isNotEmpty && others.isNotEmpty) {
        final pickFlag = _rng.nextDouble() < 0.20; // 20% de drapeaux
        final pool = pickFlag ? flags : others;
        picked = pool[_rng.nextInt(pool.length)];
      } else {
        picked = available[_rng.nextInt(available.length)];
      }
    } else {
      picked = available[_rng.nextInt(available.length)];
    }
    if (picked.id.isNotEmpty) {
      seen.add(picked.id);
      await prefs.setStringList(seenKey, seen);
    }

    String? opponent;
    if (picked.type == 'DUEL' && _players.length >= 2) {
      final others = _players.where((p) => p != _currentPlayer).toList();
      opponent = others[_rng.nextInt(others.length)];
    }

    final defaultDur = picked.type == 'MIME' ? 15 : 5;
    final dur = picked.duration ?? defaultDur;

    if (mounted) {
      setState(() {
        _currentCard = picked;
        _selectedOptionIndex = null;
        _selectedBoolAnswer = null;
        _isCheckingQcm = false;
        _isSecretRevealed = false;
        _duelOpponent = opponent;
        _isTimerRunning = false;
        _isTimerFinished = false;
        _timerTotalSeconds = dur;
        _timerRemainingSeconds = dur;
        _showMiniGame = _isVipPack;
        _isJackpotDouble = false;
        _campusGradeSips = null;
      });
    }
  }

  Widget _buildVipMiniGame(String slug, Key key) {
    switch (slug) {
      case 'football':
        return PenaltyMiniGame(key: key, onResult: _onPenaltyResult);
      case 'cinema':
        return CinemaClapMiniGame(key: key, onResult: _onPenaltyResult);
      case 'casino':
        return CasinoSlotMiniGame(
          key: key,
          onResult: _onPenaltyResult,
          onJackpot: () => setState(() => _isJackpotDouble = true),
        );
      case 'pirate':
        return PirateChestMiniGame(key: key, onResult: _onPenaltyResult);
      case 'annees_2000':
        return Y2KDiscMiniGame(key: key, onResult: _onPenaltyResult);
      case 'campus':
        return CampusGradeMiniGame(
          key: key,
          onResult: _onPenaltyResult,
          onGrade: (note) => setState(() => _campusGradeSips = note),
        );
      case 'voyage':
        return VoyagePassportMiniGame(key: key, onResult: _onPenaltyResult);
      case 'apocalypse':
        return ApocalypseRadarMiniGame(key: key, onResult: _onPenaltyResult);
      default:
        return const SizedBox.shrink();
    }
  }

  int get _activeSips {
    final int baseSips = _campusGradeSips ?? (_currentCard?.sips ?? 2);
    return baseSips * (_isJackpotDouble ? 2 : 1);
  }

  void _startCountdownTimer() {
    if (_isTimerRunning || _isTimerFinished) return;
    HapticFeedback.selectionClick();
    setState(() {
      _isTimerRunning = true;
      _timerRemainingSeconds = _timerTotalSeconds;
    });
    _mechanicTimer?.cancel();
    _mechanicTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_timerRemainingSeconds <= 1) {
        timer.cancel();
        HapticFeedback.heavyImpact();
        setState(() {
          _timerRemainingSeconds = 0;
          _isTimerRunning = false;
          _isTimerFinished = true;
        });
      } else {
        setState(() => _timerRemainingSeconds--);
      }
    });
  }

  void _startBombTimer() {
    if (_isTimerRunning || _isTimerFinished) return;
    final secretDuration = 6 + _rng.nextInt(11); // Entre 6 et 16s
    HapticFeedback.mediumImpact();
    setState(() {
      _isTimerRunning = true;
      _timerRemainingSeconds = secretDuration;
    });
    _mechanicTimer?.cancel();
    _mechanicTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_timerRemainingSeconds <= 1) {
        timer.cancel();
        HapticFeedback.vibrate();
        setState(() {
          _timerRemainingSeconds = 0;
          _isTimerRunning = false;
          _isTimerFinished = true;
        });
        _showBombVictimPicker();
      } else {
        HapticFeedback.lightImpact();
        setState(() => _timerRemainingSeconds--);
      }
    });
  }

  void _onPenaltyResult(bool isSuccess) {
    if (!mounted) return;
    if (isSuccess) {
      setState(() => _showMiniGame = false);
    } else {
      _onCardRefused();
    }
  }

  void _onQcmOptionSelected(int index) {
    if (_isUiLocked || _currentCard == null) return;
    final card = _currentCard!;
    final isCorrect = index == card.answer;

    setState(() {
      _selectedOptionIndex = index;
      _isCheckingQcm = true;
    });

    _qcmTimer?.cancel();
    _qcmTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _isCheckingQcm = false);
      if (isCorrect) {
        _onCardSuccess();
      } else {
        _onCardRefused();
      }
    });
  }

  void _onBoolOptionSelected(bool value) {
    if (_isUiLocked || _currentCard == null) return;
    final expected = _currentCard!.boolAnswer ?? true;
    final isCorrect = value == expected;

    setState(() {
      _selectedBoolAnswer = value;
      _isCheckingQcm = true;
    });

    _qcmTimer?.cancel();
    _qcmTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _isCheckingQcm = false);
      if (isCorrect) {
        _onCardSuccess();
      } else {
        _onCardRefused();
      }
    });
  }

  void _onDuelResult(bool currentPlayerWon) {
    if (_isUiLocked || _currentCard == null) return;
    final loser = currentPlayerWon ? (_duelOpponent ?? _currentPlayer) : _currentPlayer;
    final penalty = _activeSips;
    _sipsTracker[loser] = (_sipsTracker[loser] ?? 0) + penalty;
    _syncMixSips();

    _showToast("⚔️ $loser perd le duel et prend $penalty gorgée(s) ! 🍺");

    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
      _nextPlayer();
    });
  }

  void _finishGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _toastTimer?.cancel();
    _qcmTimer?.cancel();
    _watermarkTimer?.cancel();
    _mechanicTimer?.cancel();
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
          gameTitle: '${widget.season.icon} Mode ${widget.season.name}',
          gameKey: 'season_$_storageKey',
          sipsTracker: Map.from(_sipsTracker),
          season: widget.season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => SeasonEventGameBoard(
                  initialPlayers: _players,
                  season: widget.season,
                  maxRounds: widget.maxRounds,
                  jsonUrl: widget.jsonUrl,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _nextPlayer() {
    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _finishGame();
      return;
    }

    _roundsPlayed++;
    if (mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer) {
      _syncMixSips();
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) return;
    }

    if (widget.maxRounds != null && _roundsPlayed >= widget.maxRounds!) {
      _finishGame();
      return;
    }
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
    });
    _triggerTurnWatermark(_currentPlayer);
    _pickNextCard();
  }

  void _onCardRefused() {
    if (_isUiLocked) return;
    _mechanicTimer?.cancel();
    final player = _currentPlayer;
    final penalty = _activeSips;
    _sipsTracker[player] = (_sipsTracker[player] ?? 0) + penalty;
    _syncMixSips();

    _showToast("💥 $player prend $penalty gorgée(s) ! 🍺");

    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
      _nextPlayer();
    });
  }
  void _showBombVictimPicker() {
    if (_isUiLocked || _currentCard == null) return;
    final int penalty = _activeSips;
    _isDistributionOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: widget.season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '💥 BOOM ! Qui avait la bombe ?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFF2A75),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'La victime boit $penalty gorgée(s) !',
                style: const TextStyle(color: Colors.white70, fontSize: 13.5),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.42,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _players.length,
                  itemBuilder: (context, index) {
                    final player = _players[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: ListTile(
                        leading: PlayerAvatar(
                          name: player,
                          size: 36,
                          borderColor: const Color(0xFFFF2A75),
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
                          _sipsTracker[player] =
                              (_sipsTracker[player] ?? 0) + penalty;
                          _syncMixSips();
                          Navigator.pop(ctx);
                          _isDistributionOpen = false;

                          _showToast(
                            '💥 $player prend $penalty gorgée(s) ! 🍺',
                            color: const Color(0xFFFF2A75),
                          );
                          _toastTimer?.cancel();
                          _toastTimer = Timer(const Duration(seconds: 2), () {
                            if (!mounted) return;
                            setState(() => _toastMessage = null);
                            _nextPlayer();
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      _isDistributionOpen = false;
    });
  }

  void _onCardSuccess() {
    if (_isUiLocked) return;
    _mechanicTimer?.cancel();
    final winner = _currentPlayer;
    final int sipsToGive = _activeSips;
    final Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = sipsToGive;
    const Color accent = Color(0xFF10B981);

    _isDistributionOpen = true;

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Distribution',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.75, end: 1.0).animate(curved),
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                const double depth = 8.0;
                return Center(
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Stack(
                        children: [
                          Positioned(
                            top: depth,
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(bottom: depth),
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [widget.season.surface, const Color(0xFF0A0818)],
                              ),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: accent.withValues(alpha: 0.85), width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.35),
                                  blurRadius: 30,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🎉', style: TextStyle(fontSize: 44)),
                                const SizedBox(height: 6),
                                Text(
                                  _isJackpotDouble ? 'JACKPOT ×2 !' : 'RÉUSSI !',
                                  style: const TextStyle(
                                    color: accent,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$winner distribue $sipsToGive gorgée(s)',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 14),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: remainingSips == 0
                                        ? accent.withValues(alpha: 0.25)
                                        : const Color(0xFFFFB800).withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: remainingSips == 0 ? accent : const Color(0xFFFFB800),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    remainingSips == 0
                                        ? 'Toutes les gorgées sont distribuées ✅'
                                        : 'Restant à donner : $remainingSips 🍺',
                                    style: TextStyle(
                                      color: remainingSips == 0 ? accent : const Color(0xFFFFB800),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: MediaQuery.of(context).size.height * 0.48,
                                  ),
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: _players.length,
                                    itemBuilder: (context, index) {
                                      final player = _players[index];
                                      final assigned = distribution[player]!;

                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                                              borderColor: assigned > 0 ? accent : Colors.white24,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                player,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: assigned > 0 ? FontWeight.w900 : FontWeight.w600,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: assigned > 0
                                                  ? () {
                                                      setDialogState(() {
                                                        distribution[player] = assigned - 1;
                                                        remainingSips++;
                                                      });
                                                    }
                                                  : null,
                                              child: Container(
                                                width: 34,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: assigned > 0
                                                      ? Colors.white.withValues(alpha: 0.14)
                                                      : Colors.white.withValues(alpha: 0.04),
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: assigned > 0 ? Colors.white38 : Colors.white12,
                                                  ),
                                                ),
                                                child: Icon(
                                                  Icons.remove_rounded,
                                                  color: assigned > 0 ? Colors.white : Colors.white24,
                                                  size: 22,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 32,
                                              child: Text(
                                                '$assigned',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: assigned > 0 ? accent : Colors.white54,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 19,
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: remainingSips > 0
                                                  ? () {
                                                      setDialogState(() {
                                                        distribution[player] = assigned + 1;
                                                        remainingSips--;
                                                      });
                                                    }
                                                  : null,
                                              child: Container(
                                                width: 34,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: remainingSips > 0
                                                      ? accent
                                                      : Colors.white.withValues(alpha: 0.06),
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: Icon(
                                                  Icons.add_rounded,
                                                  color: remainingSips > 0 ? Colors.black : Colors.white24,
                                                  size: 22,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Opacity(
                                  opacity: remainingSips == 0 ? 1.0 : 0.45,
                                  child: _SeasonButton3D(
                                    label: 'VALIDER & SUIVANT 🚀',
                                    color: remainingSips == 0 ? accent : Colors.grey.shade700,
                                    textColor: Colors.black,
                                    onTap: () {
                                      if (remainingSips != 0) return;
                                      setState(() {
                                        distribution.forEach((p, sips) {
                                          _sipsTracker[p] = (_sipsTracker[p] ?? 0) + sips;
                                        });
                                      });
                                      _syncMixSips();
                                      _isDistributionOpen = false;
                                      Navigator.pop(context);
                                      _nextPlayer();
                                    },
                                  ),
                                ),
                              ],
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

  List<Widget> _buildPackRules() {
    switch (_seasonKey(widget.season.name)) {
      case 'football':
        return const [
          Text(
            "1. Tir au but : choisis 1 des 5 anneaux rouges dans la cage.",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 6),
          Text(
            "• BUT ! ➔ Tu débloques la carte du tour.\n• ARRÊTÉ ! ➔ Tu bois la pénalité direct 💥",
            style: TextStyle(color: Color(0xFF4ADE80), height: 1.45, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "2. Réponds juste / réussis la carte pour distribuer les gorgées, sinon bois la pénalité.",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
        ];
      case 'pirate':
        return const [
          Text(
            "1. À l'abordage : choisis 1 des 3 coffres au trésor.",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 6),
          Text(
            "• Coffre d'OR (2/3) ➔ Place au Duel !\n• Coffre PIÈGE (1/3) ➔ Tu bois direct 💥",
            style: TextStyle(color: Color(0xFFFDE047), height: 1.45, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "2. En Duel, le perdant désigné par la table boit les gorgées indiquées.",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
        ];
      case 'casino':
        return const [
          Text(
            "1. Appuie sur la machine à sous pour lancer les 3 rouleaux :",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 6),
          Text(
            "• 3 identiques (JACKPOT) ➔ Tu joues le Bluff avec les gorgées ×2 ! 🔥\n• 2 identiques (PAIRE) ➔ Tu débloques la carte Bluff.\n• 3 différents ➔ Tu bois la pénalité direct 💥",
            style: TextStyle(color: Color(0xFFFCD34D), height: 1.45, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "2. Sur la carte Bluff, cache l'écran pour lire ta consigne secrète (Dis la vérité ou Mens !).",
            style: TextStyle(color: Colors.white70, height: 1.45),
          ),
        ];
      case 'cinema':
        return const [
          Text(
            "1. Tape sur le clap de cinéma pour découvrir la contrainte de ton mime.",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 6),
          Text(
            "2. Cache l'écran pour voir le film secret, puis lance le chrono de 15s.",
            style: TextStyle(color: Color(0xFFFDA4AF), height: 1.4, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "• Deviné à temps ➔ Tu distribues 🎉\n• Raté / Temps écoulé ➔ Tu bois 💥",
            style: TextStyle(color: Colors.white70, height: 1.45),
          ),
        ];
      case 'annees_2000':
        return const [
          Text(
            "1. Tape pour arrêter le CD rétro et charger le défi nostalgie.",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 6),
          Text(
            "2. Lance le chrono et donne toutes les réponses demandées avant la fin du temps !",
            style: TextStyle(color: Color(0xFFF9A8D4), height: 1.4, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "• Réussi ➔ Tu distribues 🎉\n• Perdu ➔ Tu bois la pénalité 💥",
            style: TextStyle(color: Colors.white70, height: 1.45),
          ),
        ];
      case 'campus':
        return const [
          Text(
            "1. Interro surprise : tape pour découvrir ta note sur 5.",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 6),
          Text(
            "2. Ta note devient l'enjeu de la manche sur l'affirmation VRAI / FAUX.",
            style: TextStyle(color: Color(0xFF7DD3FC), height: 1.4, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "• Bonne réponse ➔ Tu distribues ce nombre de gorgées 🎉\n• Mauvaise réponse ➔ Tu les bois 💥",
            style: TextStyle(color: Colors.white70, height: 1.45),
          ),
        ];
      case 'voyage':
        return const [
          Text(
            "1. Tape pour tamponner ton passeport et découvrir ton escale.",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 6),
          Text(
            "2. Réponds au Quiz QCM (capitales, pays, monuments, continents).",
            style: TextStyle(color: Color(0xFF5EEAD4), height: 1.4, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "• Bonne réponse ➔ Tu distribues 🎉\n• Mauvaise réponse ➔ Tu bois 💥",
            style: TextStyle(color: Colors.white70, height: 1.45),
          ),
        ];
      case 'apocalypse':
        return const [
          Text(
            "1. Scanne la zone avec le radar avant que la bombe ne s'allume.",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 6),
          Text(
            "2. Allume la mèche, donne une réponse sur le thème et passe vite le téléphone !",
            style: TextStyle(color: Color(0xFFF87171), height: 1.4, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "• Celui qui a le téléphone quand ça fait BOOM 💥 boit la pénalité !",
            style: TextStyle(color: Colors.white70, height: 1.45),
          ),
        ];
      default:
        return const [
          Text(
            "1. Suis la mécanique de la carte affichée (QCM, Mime, Bluff, Duel, Chrono, Vrai/Faux ou Bombe).",
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 8),
          Text(
            "2. Réussi / Bonne réponse ➔ Le joueur distribue le nombre de gorgées indiquées ! 🎉",
            style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "3. Refusé / Mauvaise réponse / Boom ➔ Il boit lui-même la pénalité ! 💥",
            style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold),
          ),
        ];
    }
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: widget.season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          '📜 Règles : Mode ${widget.season.name}',
          style: TextStyle(color: widget.season.primary, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: _buildPackRules(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Compris !', style: TextStyle(color: widget.season.primary, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showLeaderboardDialog() {
    var sortedEntries = _sipsTracker.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: widget.season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🏆 Compteur de Gorgées', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sortedEntries.length,
            itemBuilder: (context, index) {
              var entry = sortedEntries[index];
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: index == 0 ? const Color(0xFFFFB800) : Colors.white10),
                ),
                child: Row(
                  children: [
                    PlayerAvatar(
                      name: entry.key,
                      size: 32,
                      borderColor: index == 0 ? const Color(0xFFFFB800) : widget.season.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "${index + 1}. ${entry.key}",
                        style: TextStyle(color: Colors.white, fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text("${entry.value} 🍺", style: TextStyle(color: widget.season.primary, fontWeight: FontWeight.bold)),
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
          )
        ],
      ),
    );
  }

  void _showAddPlayerDialog() {
    final TextEditingController newPlayerCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: widget.season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('👤 Ajouter un joueur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: newPlayerCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Nom du nouveau joueur...",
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
              backgroundColor: widget.season.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final String name = newPlayerCtrl.text.trim();
              if (name.isEmpty) return;
              if (_players.any((p) => p.toLowerCase() == name.toLowerCase())) return;

              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _SeasonSavedPlayers.save(_players);

              final mix = FiestaMixManager.instance;
              if (mix.isActive && !mix.isCompleted) {
                if (!mix.players.contains(name)) mix.players.add(name);
                mix.totalSips.putIfAbsent(name, () => 0);
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ajouter', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'QUIZ':
        return const Color(0xFF00F0FF);
      case 'RÈGLE':
        return const Color(0xFFA855F7);
      case 'VOTE':
        return const Color(0xFFFFB800);
      case 'MIME':
        return const Color(0xFFF43F5E);
      case 'BLUFF':
        return const Color(0xFFF59E0B);
      case 'DUEL':
        return const Color(0xFFEAB308);
      case 'CHRONO':
        return const Color(0xFFEC4899);
      case 'VRAI_FAUX':
        return const Color(0xFF38BDF8);
      case 'BOMBE':
        return const Color(0xFFEF4444);
      default:
        return widget.season.primary;
    }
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

  @override
  Widget build(BuildContext context) {
    final s = widget.season;
    if (_isLoading || _currentCard == null) {
      return Scaffold(
        backgroundColor: s.background,
        body: Center(child: CircularProgressIndicator(color: s.primary)),
      );
    }

    final card = _currentCard!;
    final color = _typeColor(card.type);
    final player = _currentPlayer;
    final String prefix = _isVipPack ? 'PACK VIP' : 'J-$_daysRemaining';
    final String roundText = widget.maxRounds == null
        ? '$prefix • MANCHE ${_roundsPlayed + 1} • ∞'
        : '$prefix • MANCHE ${_roundsPlayed + 1} / ${widget.maxRounds}';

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
                    s.backgroundBottom.withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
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
                              Text(
                                '${s.icon} Mode ${s.name}',
                                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                roundText,
                                style: TextStyle(
                                  color: s.primary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(icon: Icon(Icons.help_outline_rounded, color: s.primary), onPressed: _isUiLocked ? null : _showRulesDialog),
                        IconButton(icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF10B981)), onPressed: _isUiLocked ? null : _showAddPlayerDialog),
                        IconButton(icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)), onPressed: _isUiLocked ? null : _showLeaderboardDialog),
                        IconButton(
                          icon: const Icon(Icons.stop_circle_outlined, color: Color(0xFFFF2A75)),
                          tooltip: 'Arrêter la partie',
                          onPressed: _isUiLocked ? null : _finishGame,
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PlayerAvatar(
                            name: player,
                            size: 46,
                            borderColor: color,
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              card.type == 'DUEL' && _duelOpponent != null
                                  ? '${player.toUpperCase()} VS ${_duelOpponent!.toUpperCase()}'
                                  : player.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: card.type == 'DUEL' ? 22 : 28,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.3,
                                shadows: [
                                  Shadow(color: color.withValues(alpha: 0.9), blurRadius: 18),
                                  const Shadow(color: Colors.black, blurRadius: 8),
                                ],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _showMiniGame && _isVipPack
                          ? Center(
                              child: _buildVipMiniGame(
                                _seasonKey(s.name),
                                ValueKey('vip_mini_${_roundsPlayed}_$_currentPlayerIndex'),
                              ),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final size = Size(constraints.maxWidth, constraints.maxHeight);
                                final tiltMatrix = Matrix4.identity()
                                  ..setEntry(3, 2, 0.0014)
                                  ..rotateX(_rotateX)
                                  ..rotateY(_rotateY);

                                return MouseRegion(
                                  onHover: (e) => _updateTilt(e.localPosition, size),
                                  onExit: (_) => _resetTilt(),
                                  child: GestureDetector(
                                    onPanUpdate: (d) => _updateTilt(d.localPosition, size),
                                    onPanEnd: (_) => _resetTilt(),
                                    onTapCancel: _resetTilt,
                                    child: TweenAnimationBuilder<Matrix4>(
                                      duration: const Duration(milliseconds: 160),
                                      curve: Curves.easeOutCubic,
                                      tween: Matrix4Tween(begin: tiltMatrix, end: tiltMatrix),
                                      builder: (context, matrix, child) => Transform(
                                        alignment: Alignment.center,
                                        transform: matrix,
                                        child: child,
                                      ),
                                      child: _buildCard3D(card, color, s),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 16),
                    if (!_showMiniGame) _buildActionControls(card, color),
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
                  color: Colors.black.withValues(alpha: 0.45),
                  alignment: Alignment.center,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 28),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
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
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ),
            ),
          if (_showTurnWatermark && _players.isNotEmpty)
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
                            name: _turnWatermarkName.isEmpty ? player : _turnWatermarkName,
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
                            (_turnWatermarkName.isEmpty ? player : _turnWatermarkName).toUpperCase(),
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

  Widget _buildActionControls(SeasonCard card, Color color) {
    if (card.isQcm) return _buildQcmOptions(card);

    switch (card.type) {
      case 'VRAI_FAUX':
        final expected = card.boolAnswer ?? true;
        Color trueColor = const Color(0xFF10B981);
        Color falseColor = const Color(0xFFFF2A75);
        if (_isCheckingQcm) {
          trueColor = expected ? const Color(0xFF10B981) : (_selectedBoolAnswer == true ? const Color(0xFFFF2A75) : Colors.grey.shade800);
          falseColor = !expected ? const Color(0xFF10B981) : (_selectedBoolAnswer == false ? const Color(0xFFFF2A75) : Colors.grey.shade800);
        }
        return Row(
          children: [
            Expanded(
              child: _SeasonButton3D(
                label: 'VRAI ✅',
                color: trueColor,
                textColor: Colors.black,
                onTap: () => _onBoolOptionSelected(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SeasonButton3D(
                label: 'FAUX ❌',
                color: falseColor,
                textColor: Colors.white,
                onTap: () => _onBoolOptionSelected(false),
              ),
            ),
          ],
        );

      case 'DUEL':
        final opp = _duelOpponent ?? 'Adversaire';
        return Row(
          children: [
            Expanded(
              child: _SeasonButton3D(
                label: '$_currentPlayer GAGNE 🏆',
                color: const Color(0xFF10B981),
                textColor: Colors.black,
                onTap: () => _onDuelResult(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SeasonButton3D(
                label: '$opp GAGNE ⚔️',
                color: color,
                textColor: Colors.black,
                onTap: () => _onDuelResult(false),
              ),
            ),
          ],
        );

      case 'MIME':
        if (!_isSecretRevealed) {
          return _SeasonButton3D(
            label: '👀 VOIR LE FILM (CACHE L\'ÉCRAN)',
            color: color,
            textColor: Colors.white,
            onTap: () => setState(() => _isSecretRevealed = true),
          );
        }
        if (!_isTimerRunning && !_isTimerFinished) {
          return _SeasonButton3D(
            label: '⏱️ LANCER LE CHRONO (${_timerTotalSeconds}s)',
            color: color,
            textColor: Colors.white,
            onTap: _startCountdownTimer,
          );
        }
        return Row(
          children: [
            Expanded(
              child: _SeasonButton3D(
                label: 'RATÉ 💥',
                color: const Color(0xFFFF2A75),
                textColor: Colors.white,
                onTap: _onCardRefused,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SeasonButton3D(
                label: 'DEVINÉ 🎉',
                color: const Color(0xFF10B981),
                textColor: Colors.black,
                onTap: _onCardSuccess,
              ),
            ),
          ],
        );

      case 'BLUFF':
        if (!_isSecretRevealed) {
          return _SeasonButton3D(
            label: '🤫 VOIR MA RÉPONSE SECRÈTE',
            color: color,
            textColor: Colors.black,
            onTap: () => setState(() => _isSecretRevealed = true),
          );
        }
        return Row(
          children: [
            Expanded(
              child: _SeasonButton3D(
                label: 'DÉMASQUÉ 💥',
                color: const Color(0xFFFF2A75),
                textColor: Colors.white,
                onTap: _onCardRefused,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SeasonButton3D(
                label: 'BLUFF RÉUSSI 🃏',
                color: const Color(0xFF10B981),
                textColor: Colors.black,
                onTap: _onCardSuccess,
              ),
            ),
          ],
        );

      case 'CHRONO':
        if (!_isTimerRunning && !_isTimerFinished) {
          return _SeasonButton3D(
            label: '⏱️ LANCER (${_timerTotalSeconds}s)',
            color: color,
            textColor: Colors.white,
            onTap: _startCountdownTimer,
          );
        }
        return Row(
          children: [
            Expanded(
              child: _SeasonButton3D(
                label: 'PERDU 💥',
                color: const Color(0xFFFF2A75),
                textColor: Colors.white,
                onTap: _onCardRefused,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SeasonButton3D(
                label: 'RÉUSSI 🎉',
                color: const Color(0xFF10B981),
                textColor: Colors.black,
                onTap: _onCardSuccess,
              ),
            ),
          ],
        );

      case 'BOMBE':
        if (!_isTimerRunning && !_isTimerFinished) {
          return _SeasonButton3D(
            label: '💣 ALLUMER LA MÈCHE',
            color: color,
            textColor: Colors.white,
            onTap: _startBombTimer,
          );
        }
        if (_isTimerRunning) {
          return _SeasonButton3D(
            label: '🔥 PASSE LE TÉLÉPHONE ! (TIC-TAC...)',
            color: Colors.orange.shade800,
            textColor: Colors.white,
            onTap: () => HapticFeedback.lightImpact(),
          );
        }
        return _SeasonButton3D(
          label: '💥 BOOM ! QUI AVAIT LA BOMBE ?',
          color: const Color(0xFFFF2A75),
          textColor: Colors.white,
          onTap: _showBombVictimPicker,
        );

      default:
        return Row(
          children: [
            Expanded(
              child: _SeasonButton3D(
                label: 'REFUSÉ 💥',
                color: const Color(0xFFFF2A75),
                textColor: Colors.white,
                onTap: _onCardRefused,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SeasonButton3D(
                label: 'RÉUSSI 🎉',
                color: const Color(0xFF10B981),
                textColor: Colors.black,
                onTap: _onCardSuccess,
              ),
            ),
          ],
        );
    }
  }

  Widget _buildQcmOptions(SeasonCard card) {
    final options = card.options!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < options.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(child: _buildSingleQcmButton(i, options[i], card.answer!)),
                const SizedBox(width: 10),
                if (i + 1 < options.length)
                  Expanded(child: _buildSingleQcmButton(i + 1, options[i + 1], card.answer!))
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSingleQcmButton(int index, String label, int correctIndex) {
    Color btnColor = widget.season.surface;
    Color textColor = Colors.white;

    if (_isCheckingQcm) {
      if (index == correctIndex) {
        btnColor = const Color(0xFF10B981);
        textColor = Colors.black;
      } else if (index == _selectedOptionIndex) {
        btnColor = const Color(0xFFFF2A75);
        textColor = Colors.white;
      }
    }

    return _SeasonButton3D(
      label: label,
      color: btnColor,
      textColor: textColor,
      onTap: () => _onQcmOptionSelected(index),
    );
  }

  Widget _buildCard3D(SeasonCard card, Color color, SeasonConfig season) {
    const double depth = 8.0;
    final bool hideMimeText = card.type == 'MIME' && !_isSecretRevealed;
    final bool showTimerBar = (card.type == 'CHRONO' || card.type == 'MIME') && (_isTimerRunning || _isTimerFinished);
    final int displayedSips = _activeSips;

    return Stack(
      children: [
        Positioned(
          top: depth,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.45),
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
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.3),
                radius: 1.1,
                colors: [
                  color.withValues(alpha: 0.35),
                  season.surface,
                  const Color(0xFF090717),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: color.withValues(alpha: 0.85), width: 2.2),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 24, spreadRadius: 1),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    card.isQcm ? 'QUIZ QCM' : card.type.replaceAll('_', ' / '),
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                if (showTimerBar) ...[
                  const SizedBox(height: 16),
                  Text(
                    _isTimerFinished ? '⏰ TEMPS ÉCOULÉ !' : '⏱️ $_timerRemainingSeconds s',
                    style: TextStyle(
                      color: _isTimerFinished ? const Color(0xFFFF2A75) : Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _timerTotalSeconds > 0 ? _timerRemainingSeconds / _timerTotalSeconds : 0,
                      minHeight: 8,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _isTimerFinished ? const Color(0xFFFF2A75) : color,
                      ),
                    ),
                  ),
                ],
                if (card.type == 'BOMBE' && _isTimerFinished) ...[
                  const SizedBox(height: 14),
                  const Text('💥 BOOM ! 💥', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFFEF4444))),
                ],
                if (card.type == 'DUEL' && _duelOpponent != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: color.withValues(alpha: 0.75), width: 1.4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            _currentPlayer.toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('⚔️', style: TextStyle(fontSize: 20)),
                        ),
                        Flexible(
                          child: Text(
                            _duelOpponent!.toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: color,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (card.hasImage && !hideMimeText) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 165),
                      width: double.infinity,
                      color: Colors.black.withValues(alpha: 0.35),
                      child: Image.network(
                        card.image!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const SizedBox(
                            height: 140,
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Color(0xFF5EEAD4),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (_, _, _) => const SizedBox(
                          height: 100,
                          child: Center(
                            child: Icon(
                              Icons.public_rounded,
                              color: Colors.white38,
                              size: 42,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Text(
                  hideMimeText ? '🙈 Mot secret caché !\nNe montre pas l\'écran aux autres.' : card.text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: hideMimeText ? Colors.white60 : Colors.white,
                    fontSize: card.hasImage ? 18 : 22,
                    fontWeight: FontWeight.w900,
                    height: 1.35,
                    shadows: const [Shadow(color: Colors.black87, blurRadius: 12)],
                  ),
                ),
                if (card.type == 'BLUFF' && _isSecretRevealed) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: (card.boolAnswer ?? true)
                          ? const Color(0xFF10B981).withValues(alpha: 0.25)
                          : const Color(0xFFFF2A75).withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: (card.boolAnswer ?? true) ? const Color(0xFF10B981) : const Color(0xFFFF2A75),
                      ),
                    ),
                    child: Text(
                      (card.boolAnswer ?? true) ? 'SECRET : DIS LA VÉRITÉ ✅' : 'SECRET : MENS ! 🤥',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _isJackpotDouble ? const Color(0xFFEF4444) : const Color(0xFFFFB800),
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    _isJackpotDouble
                        ? '🔥 JACKPOT ×2 ! Enjeu : $displayedSips gorgée(s)'
                        : (_campusGradeSips != null
                            ? '📝 Note $_campusGradeSips/5 • Enjeu : $displayedSips gorgée(s)'
                            : '🍺 Enjeu : $displayedSips gorgée(s)'),
                    style: TextStyle(
                      color: _isJackpotDouble ? const Color(0xFFFCA5A5) : const Color(0xFFFFB800),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 4. BOUTON 3D STYLE FIESTABOX
// ==========================================
class _SeasonButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _SeasonButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_SeasonButton3D> createState() => _SeasonButton3DState();
}

class _SeasonButton3DState extends State<_SeasonButton3D> {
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
        height: 54,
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
                  borderRadius: BorderRadius.circular(16),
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
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1,
                  ),
                ),
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: widget.textColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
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