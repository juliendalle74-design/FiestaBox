import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_feedback.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';
import '../fiesta_mix/fiesta_mix_screen.dart';
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../season_theme.dart';
import '../select_players_screen.dart';

class _NoblpSavedPlayers {
  static const String _key = 'fiesta_saved_players';

  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? const [];
  }

  static Future<void> save(List<String> players) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, players);
  }
}

Future<SeasonConfig> _loadCurrentSeason() async {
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

class _LyricCard {
  final String artist;
  final String title;
  final String query;
  final String category;
  final String start;
  final String missing;
  final int stopAtMs;
  final int sips;

  const _LyricCard({
    required this.artist,
    required this.title,
    required this.query,
    required this.category,
    required this.start,
    required this.missing,
    required this.stopAtMs,
    this.sips = 2,
  });

  factory _LyricCard.fromJson(Map<String, dynamic> json) {
    final artist = ((json['artist'] as String?) ?? '').trim();
    final title = ((json['title'] as String?) ?? '').trim();
    final rawCat = (json['category'] as String?)?.trim();
    final rawQuery = ((json['query'] as String?) ?? '').trim();
    return _LyricCard(
      artist: artist,
      title: title,
      query: rawQuery.isNotEmpty ? rawQuery : '$artist $title'.trim(),
      category: (rawCat != null && rawCat.isNotEmpty) ? rawCat : 'Variété FR',
      start: (json['start'] as String?) ?? '',
      missing: (json['missing'] as String?) ?? '',
      stopAtMs: (json['stopAtMs'] as int?) ?? 0,
      sips: (json['sips'] as int?) ?? 2,
    );
  }
}

class ParolesScreen extends StatefulWidget {
  const ParolesScreen({super.key});

  @override
  State<ParolesScreen> createState() => _ParolesScreenState();
}

class _ParolesScreenState extends State<ParolesScreen> {
  SeasonConfig _season = SeasonManager.getCurrentSeason();
  List<_LyricCard> _catalog = [];
  bool _loadingCatalog = true;
  String? _catalogError;

  bool _isTeamMode = false;
  List<String> _players = [];
  int? _selectedLimit = 30;
  String _selectedCategory = 'Tout';

  @override
  void initState() {
    super.initState();
    _initSetup();
  }

  Future<void> _initSetup() async {
    await PlayerAvatarService.loadAll();
    final season = await _loadCurrentSeason();
    final savedPlayers = await _NoblpSavedPlayers.load();

    try {
      final raw = await rootBundle.loadString('assets/data/noblp.json');
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .whereType()
          .map((e) => _LyricCard.fromJson(Map<String, dynamic>.from(e)))
          .where((c) => c.title.isNotEmpty)
          .toList();

      if (!mounted) return;
      setState(() {
        _season = season;
        _players = List.from(savedPlayers);
        _catalog = parsed;
        _loadingCatalog = false;
        if (parsed.isEmpty) {
          _catalogError = 'Aucune chanson trouvée dans assets/data/noblp.json';
        }
      });
    } catch (e) {
      debugPrint('NOBLP SETUP ERROR: $e');
      if (!mounted) return;
      setState(() {
        _season = season;
        _players = List.from(savedPlayers);
        _loadingCatalog = false;
        _catalogError = 'Fichier assets/data/noblp.json introuvable ou invalide.';
      });
    }
  }

  List<String> get _categoryOptions {
    final counts = <String, int>{};
    for (final c in _catalog) {
      final cat = c.category.trim();
      if (cat.isNotEmpty) {
        counts[cat] = (counts[cat] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ['Tout', ...sorted.map((e) => e.key)];
  }

  int _countForCategory(String category) {
    if (category == 'Tout') return _catalog.length;
    return _catalog.where((c) => c.category.trim() == category).length;
  }

  String _categoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('rap')) return '🎤';
    if (lower.contains('pop')) return '✨';
    if (lower.contains('rock')) return '🎸';
    if (lower.contains('électro') || lower.contains('electro')) return '⚡';
    return '🎶';
  }

  void _openPlayerPicker() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectPlayersScreen(
          title: '🎤 Joueurs Paroles',
          startButtonLabel: 'VALIDER LES JOUEURS ✅',
          onStart: (players, _) async {
            setState(() => _players = List.from(players));
            await _NoblpSavedPlayers.save(_players);
            if (!mounted) return;
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _launchBoard() {
    if (_catalog.isEmpty) return;

    final participants = _isTeamMode
        ? const ['Équipe A', 'Équipe B']
        : (_players.length >= 2 ? _players : const ['Joueur 1', 'Joueur 2']);

    if (!_isTeamMode && _players.length < 2) {
      _openPlayerPicker();
      return;
    }

    FiestaFeedback.vibrateMedium();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ParolesGameBoard(
          initialPlayers: participants,
          maxRounds: _selectedLimit,
          isTeamMode: _isTeamMode,
          categoryFilter: _selectedCategory == 'Tout' ? null : _selectedCategory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    const limits = <int?>[20, 40, 60, null];

    return Scaffold(
      backgroundColor: s.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          '🎤 N’oubliez pas les paroles',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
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
                    s.background.withValues(alpha: 0.72),
                    s.backgroundBottom.withValues(alpha: 0.94),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: _loadingCatalog
                ? Center(child: CircularProgressIndicator(color: s.primary))
                : _catalogError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _catalogError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Mode de jeu',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _SetupChoiceCard(
                                    label: '🙋 Individuel',
                                    selected: !_isTeamMode,
                                    color: s.primary,
                                    surface: s.surface,
                                    onTap: () {
                                      FiestaFeedback.vibrateLight();
                                      setState(() => _isTeamMode = false);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _SetupChoiceCard(
                                    label: '👥 Équipes (A / B)',
                                    selected: _isTeamMode,
                                    color: s.primary,
                                    surface: s.surface,
                                    onTap: () {
                                      FiestaFeedback.vibrateLight();
                                      setState(() => _isTeamMode = true);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            if (!_isTeamMode) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: BorderSide(color: s.primary.withValues(alpha: 0.7)),
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                  onPressed: _openPlayerPicker,
                                  icon: Icon(Icons.group_rounded, color: s.primary),
                                  label: Text(
                                    _players.length < 2
                                        ? 'Sélectionner les joueurs (min. 2)'
                                        : 'Joueurs sélectionnés (${_players.length})',
                                    style: const TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            const Text(
                              'Limite de chansons',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: limits.map((limit) {
                                final selected = _selectedLimit == limit;
                                final text = limit == null ? 'Tout (∞)' : '$limit titres';
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 3),
                                    child: GestureDetector(
                                      onTap: () {
                                        FiestaFeedback.vibrateLight();
                                        setState(() => _selectedLimit = limit);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? s.primary.withValues(alpha: 0.28)
                                              : s.surface.withValues(alpha: 0.82),
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(
                                            color: selected ? s.primary : Colors.white.withValues(alpha: 0.14),
                                            width: selected ? 2 : 1,
                                          ),
                                        ),
                                        child: Text(
                                          text,
                                          style: TextStyle(
                                            color: selected ? Colors.white : Colors.white70,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Catégories (${_catalog.length} chansons)',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Expanded(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _categoryOptions.map((category) {
                                    final isSel = _selectedCategory == category;
                                    final count = _countForCategory(category);
                                    final label = category == 'Tout'
                                        ? '🎲 Mélange total ($count)'
                                        : '${_categoryIcon(category)} $category ($count)';
                                    return FilterChip(
                                      label: Text(label),
                                      selected: isSel,
                                      selectedColor: s.primary.withValues(alpha: 0.35),
                                      checkmarkColor: Colors.white,
                                      backgroundColor: s.surface.withValues(alpha: 0.82),
                                      labelStyle: TextStyle(
                                        color: isSel ? Colors.white : Colors.white70,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                      side: BorderSide(
                                        color: isSel ? s.primary : Colors.white24,
                                      ),
                                      onSelected: (_) {
                                        FiestaFeedback.vibrateLight();
                                        setState(() => _selectedCategory = category);
                                      },
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: s.primary,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                ),
                                onPressed: _launchBoard,
                                child: const Text(
                                  'COMMENCER LA SOIRÉE 🎤',
                                  style: TextStyle(
                                    fontSize: 15.5,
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
        ],
      ),
    );
  }
}

class _SetupChoiceCard extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final Color surface;
  final VoidCallback onTap;

  const _SetupChoiceCard({
    required this.label,
    required this.selected,
    required this.color,
    required this.surface,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.28) : surface.withValues(alpha: 0.84),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : Colors.white.withValues(alpha: 0.14),
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class ParolesGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final int? maxRounds;
  final bool isTeamMode;
  final String? categoryFilter;

  const ParolesGameBoard({
    super.key,
    required this.initialPlayers,
    this.maxRounds,
    this.isTeamMode = false,
    this.categoryFilter,
  });

  @override
  State<ParolesGameBoard> createState() => _ParolesGameBoardState();
}

class _ParolesGameBoardState extends State<ParolesGameBoard> {
  static const String _vercelApiUrl = 'https://fiesta-box.vercel.app/api/preview';

  final Random _random = Random();
  final AudioPlayer _player = AudioPlayer();
  SeasonConfig _season = SeasonManager.getCurrentSeason();

  late List<String> _players;
  final Map<String, int> _sipsTracker = {};
  final Map<String, int> _teamScores = {'Équipe A': 0, 'Équipe B': 0};

  List<_LyricCard> _queue = [];
  bool _loadingCatalog = true;
  String? _catalogError;

  int _currentPlayerIndex = 0;
  int _roundsPlayed = 0;
  int _index = 0;
  int _requestToken = 0;
  bool _revealed = false;
  bool _isTransitioning = false;
  bool _isDistributionOpen = false;
  bool _navigatedToEnd = false;

  String? _currentPreviewUrl;
  bool _loadingAudio = false;
  bool _playing = false;
  bool _hasStartedPlaying = false;
  Timer? _cutTimer;

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _turnChangeBadge;
  Timer? _turnBadgeTimer;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  bool get _isUiLocked =>
      _isTransitioning ||
      _isDistributionOpen ||
      _toastMessage != null ||
      _showTurnWatermark;

  String get _currentPlayer =>
      _players.isEmpty ? 'Joueur 1' : _players[_currentPlayerIndex % _players.length];

  @override
  void initState() {
    super.initState();
    _player.setAudioContext(
      AudioContext(
        iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
        android: const AudioContextAndroid(
          usageType: AndroidUsageType.media,
          contentType: AndroidContentType.music,
          audioFocus: AndroidAudioFocus.gain,
        ),
      ),
    );
    _players = widget.isTeamMode
        ? const ['Équipe A', 'Équipe B']
        : List.from(widget.initialPlayers);
    for (final p in _players) {
      _sipsTracker[p] = 0;
    }
    _init();
  }

  @override
  void dispose() {
    _requestToken++;
    _stopCutTimer();
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _turnBadgeTimer?.cancel();
    _player.dispose();
    super.dispose();
  }

  void _stopCutTimer() {
    _cutTimer?.cancel();
    _cutTimer = null;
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

  void _showToast(String message, {Color color = const Color(0xFFFF2A75)}) {
    _toastTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _toastMessage = message;
      _toastColor = color;
    });
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
    });
  }

  Future<void> _init() async {
    await PlayerAvatarService.loadAll();
    final season = await _loadCurrentSeason();
    await _loadJsonCatalog();
    if (!mounted) return;
    setState(() => _season = season);
    if (_queue.isNotEmpty) {
      if (!widget.isTeamMode && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentPlayer);
        _showTurnChangeBadge('🎤 Au tour de $_currentPlayer');
      }
      await _prepareAudioForCurrentCard(autoPlay: false);
    }
  }

  Future<void> _loadJsonCatalog() async {
    try {
      final raw = await rootBundle.loadString('assets/data/noblp.json');
      final list = jsonDecode(raw) as List<dynamic>;
      var parsed = list
          .whereType()
          .map((e) => _LyricCard.fromJson(Map<String, dynamic>.from(e)))
          .where((c) => c.title.isNotEmpty)
          .toList();

      if (widget.categoryFilter != null && widget.categoryFilter!.isNotEmpty) {
        final filtered = parsed
            .where((c) => c.category.trim() == widget.categoryFilter!.trim())
            .toList();
        if (filtered.isNotEmpty) {
          parsed = filtered;
        }
      }

      parsed.shuffle(_random);

      if (!mounted) return;
      setState(() {
        _queue = parsed;
        _loadingCatalog = false;
        if (parsed.isEmpty) {
          _catalogError = 'Aucune chanson trouvée dans assets/data/noblp.json';
        }
      });
    } catch (e) {
      debugPrint('NOBLP JSON ERROR: $e');
      if (!mounted) return;
      setState(() {
        _loadingCatalog = false;
        _catalogError = 'Fichier assets/data/noblp.json introuvable ou invalide.';
      });
    }
  }

  Future<String?> _fetchFreshPreviewUrl(String query) async {
    final cleanQuery = query.replaceAll('’', "'").replaceAll('‘', "'").trim();
    if (cleanQuery.isEmpty) return null;

    if (kIsWeb && !_vercelApiUrl.contains('TON-SITE')) {
      try {
        final uri = Uri.parse('$_vercelApiUrl?q=${Uri.encodeComponent(cleanQuery)}');
        final res = await http.get(uri).timeout(const Duration(seconds: 8));
        if (res.statusCode == 200 && res.body.trimLeft().startsWith('{')) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final preview = data['previewUrl'] as String?;
          if (preview != null && preview.isNotEmpty) return preview;
        }
      } catch (e) {
        debugPrint('NOBLP VERCEL API ERROR: $e');
      }
    }

    try {
      final uri = Uri.parse(
        'https://api.deezer.com/search?q=${Uri.encodeComponent(cleanQuery)}&limit=1',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200 && res.body.trimLeft().startsWith('{')) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final results = (data['data'] as List?) ?? [];
        if (results.isNotEmpty && results.first is Map) {
          final first = Map<String, dynamic>.from(results.first as Map);
          final preview = first['preview'] as String?;
          if (preview != null && preview.isNotEmpty) return preview;
        }
      }
    } catch (e) {
      debugPrint('NOBLP DEEZER FETCH ERROR: $e');
    }

    try {
      final itunesUri = Uri.parse(
        'https://itunes.apple.com/search?term=${Uri.encodeComponent(cleanQuery)}&country=FR&media=music&entity=song&limit=3',
      );
      final res = await http.get(itunesUri).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200 && res.body.trimLeft().startsWith('{')) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final results = (data['results'] as List?) ?? [];
        for (final item in results) {
          if (item is! Map) continue;
          final map = Map<String, dynamic>.from(item);
          final preview = map['previewUrl'] as String?;
          if (preview != null && preview.isNotEmpty) return preview;
        }
      }
    } catch (e) {
      debugPrint('NOBLP ITUNES FETCH ERROR: $e');
    }

    return null;
  }

  Future<void> _prepareAudioForCurrentCard({bool autoPlay = false}) async {
    final token = ++_requestToken;
    _stopCutTimer();
    await _player.stop();
    if (!mounted || token != _requestToken || _queue.isEmpty) return;

    final card = _queue[_index];
    setState(() {
      _loadingAudio = true;
      _playing = false;
      _hasStartedPlaying = false;
      _currentPreviewUrl = null;
    });

    final url = await _fetchFreshPreviewUrl(card.query);
    if (!mounted || token != _requestToken) return;

    setState(() {
      _currentPreviewUrl = url;
      _loadingAudio = false;
    });

    if (autoPlay && url != null && !_revealed && !_isUiLocked) {
      await _togglePlay();
    }
  }

  Future<void> _togglePlay() async {
    if (_isUiLocked || _queue.isEmpty || _revealed) return;
    final card = _queue[_index];

    if (_playing) {
      _stopCutTimer();
      await _player.pause();
      if (mounted) setState(() => _playing = false);
      return;
    }

    final token = _requestToken;
    final url = _currentPreviewUrl ?? await _fetchFreshPreviewUrl(card.query);
    if (url == null || !mounted || token != _requestToken) return;
    _currentPreviewUrl = url;

    try {
      FiestaFeedback.vibrateLight();
      if (!_hasStartedPlaying) {
        final isM4a = url.toLowerCase().contains('.m4a');
        await _player.play(
          UrlSource(url, mimeType: isM4a ? 'audio/mp4' : 'audio/mpeg'),
        );
        _hasStartedPlaying = true;
      } else {
        await _player.resume();
      }
      if (!mounted || token != _requestToken) return;
      setState(() => _playing = true);

      final cutMs = card.stopAtMs > 0 ? card.stopAtMs : 15000;
      _stopCutTimer();
      _cutTimer = Timer(Duration(milliseconds: cutMs), () async {
        await _player.pause();
        if (!mounted || token != _requestToken) return;
        FiestaFeedback.vibrateError();
        setState(() => _playing = false);
      });
    } catch (e) {
      debugPrint('NOBLP PLAY ERROR: $e');
      if (mounted) setState(() => _playing = false);
    }
  }

  void _finishGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _requestToken++;
    _stopCutTimer();
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _turnBadgeTimer?.cancel();
    _player.stop();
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
          gameTitle: widget.isTeamMode
              ? '🎤 Paroles (A: ${_teamScores['Équipe A']} • B: ${_teamScores['Équipe B']})'
              : '🎤 N’oubliez pas les paroles',
          gameKey: 'paroles',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ParolesGameBoard(
                  initialPlayers: _players,
                  maxRounds: widget.maxRounds,
                  isTeamMode: widget.isTeamMode,
                  categoryFilter: widget.categoryFilter,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmStopGame() async {
    if (_isUiLocked) return;
    final ok = await confirmDoubleQuit(
      context,
      surfaceColor: _season.surface,
      accentColor: _season.primary,
      title: 'Arrêter la partie ?',
      firstMessage: 'Tu vas quitter N’oubliez pas les paroles.',
    );
    if (!ok || !mounted) return;
    _finishGame();
  }

  void _nextTurn({required bool failed}) {
    if (_isTransitioning || _isDistributionOpen) return;
    _isTransitioning = true;
    _requestToken++;
    _stopCutTimer();
    _player.stop();

    final currentPlayer = _currentPlayer;
    final card = _queue[_index];

    if (failed) {
      FiestaFeedback.vibrateError();
      _sipsTracker[currentPlayer] = (_sipsTracker[currentPlayer] ?? 0) + card.sips;
      _syncMixSips();
      _showToast('💥 $currentPlayer prend ${card.sips} gorgée(s) ! 🍺');
    } else {
      FiestaFeedback.vibrateMedium();
    }

    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _isTransitioning = false;
      _finishGame();
      return;
    }

    _roundsPlayed++;
    if (mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer) {
      _syncMixSips();
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) {
        _isTransitioning = false;
        return;
      }
    }

    if (widget.maxRounds != null && _roundsPlayed >= widget.maxRounds!) {
      _isTransitioning = false;
      _finishGame();
      return;
    }

    setState(() {
      _revealed = false;
      _playing = false;
      _hasStartedPlaying = false;
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _index++;
      if (_index >= _queue.length) {
        _queue.shuffle(_random);
        _index = 0;
      }
      _isTransitioning = false;
    });

    if (!widget.isTeamMode && _players.isNotEmpty) {
      _triggerTurnWatermark(_currentPlayer);
      _showTurnChangeBadge('🎤 Au tour de $_currentPlayer');
    }
    _prepareAudioForCurrentCard(autoPlay: false);
  }

  void _onSuccess() {
    if (_isUiLocked) return;
    _stopCutTimer();
    _player.pause();

    final winner = _currentPlayer;
    final card = _queue[_index];
    final int sipsToGive = card.sips;
    final Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = sipsToGive;
    const Color accent = Color(0xFF10B981);

    FiestaFeedback.vibrateMedium();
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
                return Center(
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
                      constraints: const BoxConstraints(maxWidth: 460),
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_season.surface, const Color(0xFF0A0818)],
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
                          const Text(
                            'PAROLES TROUVÉES !',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: accent,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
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
                              maxHeight: MediaQuery.of(context).size.height * 0.45,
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
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: remainingSips == 0 ? accent : Colors.grey.shade700,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              ),
                              onPressed: () {
                                if (remainingSips != 0) return;
                                setState(() {
                                  distribution.forEach((p, sips) {
                                    _sipsTracker[p] = (_sipsTracker[p] ?? 0) + sips;
                                  });
                                  if (widget.isTeamMode) {
                                    _teamScores[winner] = (_teamScores[winner] ?? 0) + 1;
                                  }
                                });
                                _syncMixSips();
                                _isDistributionOpen = false;
                                Navigator.pop(context);
                                _nextTurn(failed: false);
                              },
                              child: const Text(
                                'VALIDER & SUIVANT 🚀',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.6),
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

  Future<void> _reveal() async {
    if (_isUiLocked) return;
    _stopCutTimer();
    await _player.pause();
    FiestaFeedback.vibrateMedium();
    if (mounted) {
      setState(() {
        _playing = false;
        _revealed = true;
      });
    }
  }

  void _showLeaderboardDialog() {
    final sorted = _sipsTracker.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '🏆 Compteur de Gorgées',
          style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sorted.length,
            itemBuilder: (context, i) {
              final entry = sorted[i];
              final pts = widget.isTeamMode ? ' • ${_teamScores[entry.key] ?? 0} pt(s)' : '';
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: i == 0 ? const Color(0xFFFFB800) : Colors.white10,
                  ),
                ),
                child: Row(
                  children: [
                    PlayerAvatar(
                      name: entry.key,
                      size: 32,
                      borderColor: i == 0 ? const Color(0xFFFFB800) : _season.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${i + 1}. ${entry.key}$pts',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: i == 0 ? FontWeight.bold : FontWeight.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${entry.value} 🍺',
                      style: TextStyle(
                        color: _season.primary,
                        fontWeight: FontWeight.bold,
                      ),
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
    if (widget.isTeamMode) return;
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '👤 Ajouter un joueur',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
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
            child: const Text('Annuler', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _season.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              if (_players.any((p) => p.toLowerCase() == name.toLowerCase())) return;

              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _NoblpSavedPlayers.save(_players);

              final mix = FiestaMixManager.instance;
              if (mix.isActive && !mix.isCompleted) {
                if (!mix.players.contains(name)) mix.players.add(name);
                mix.totalSips.putIfAbsent(name, () => 0);
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text(
              'Ajouter',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final currentPlayer = _currentPlayer;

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
                    s.background.withValues(alpha: 0.65),
                    s.backgroundBottom.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: _loadingCatalog
                  ? Center(child: CircularProgressIndicator(color: s.primary))
                  : _catalogError != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _catalogError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ),
                        )
                      : _buildGameView(s),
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
                        BoxShadow(color: _toastColor.withValues(alpha: 0.55), blurRadius: 28),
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
                            name: _turnWatermarkName.isEmpty ? currentPlayer : _turnWatermarkName,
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
                            (_turnWatermarkName.isEmpty ? currentPlayer : _turnWatermarkName).toUpperCase(),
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

  Widget _buildGameView(SeasonConfig s) {
    final primary = s.primary;
    final card = _queue[_index];
    final currentPlayer = _currentPlayer;
    final roundText = widget.maxRounds == null
        ? 'TOUR ${_roundsPlayed + 1} • ∞'
        : 'TOUR ${_roundsPlayed + 1} / ${widget.maxRounds}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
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
                      '🎤 Paroles',
                      style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      roundText,
                      style: TextStyle(
                        color: primary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              if (!widget.isTeamMode)
                IconButton(
                  icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF10B981)),
                  onPressed: _isUiLocked ? null : _showAddPlayerDialog,
                ),
              IconButton(
                icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)),
                onPressed: _isUiLocked ? null : _showLeaderboardDialog,
              ),
              IconButton(
                icon: const Icon(Icons.stop_circle_outlined, color: Color(0xFFFF2A75)),
                tooltip: 'Arrêter la partie',
                onPressed: _isUiLocked ? null : _confirmStopGame,
              ),
            ],
          ),
          if (widget.isTeamMode) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _TeamBanner(
                    label: 'Équipe A',
                    score: _teamScores['Équipe A'] ?? 0,
                    sips: _sipsTracker['Équipe A'] ?? 0,
                    color: primary,
                    active: currentPlayer == 'Équipe A',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TeamBanner(
                    label: 'Équipe B',
                    score: _teamScores['Équipe B'] ?? 0,
                    sips: _sipsTracker['Équipe B'] ?? 0,
                    color: const Color(0xFFF59E0B),
                    active: currentPlayer == 'Équipe B',
                  ),
                ),
              ],
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PlayerAvatar(
                  name: currentPlayer,
                  size: 46,
                  borderColor: primary,
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    currentPlayer.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      shadows: [
                        Shadow(color: primary.withValues(alpha: 0.9), blurRadius: 18),
                        const Shadow(color: Colors.black, blurRadius: 8),
                      ],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (_turnChangeBadge != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: s.surface.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primary.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    '${card.artist} — ${card.title}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_loadingAudio)
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: primary),
                      )
                    else
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: primary.withValues(alpha: 0.75)),
                          backgroundColor: Colors.black.withValues(alpha: 0.35),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: (_isUiLocked || _currentPreviewUrl == null) ? null : _togglePlay,
                        icon: Icon(
                          _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: primary,
                        ),
                        label: Text(
                          _currentPreviewUrl == null
                              ? 'Extrait indisponible'
                              : (_playing ? 'Pause' : 'Écouter l’extrait'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  '« ${card.start} »',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    height: 1.4,
                    shadows: [Shadow(color: Colors.black87, blurRadius: 12)],
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _revealed
                      ? Container(
                          key: const ValueKey('revealed'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF10B981), width: 1.5),
                          ),
                          child: Text(
                            card.missing,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF6EE7B7),
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                        )
                      : Container(
                          key: const ValueKey('hidden'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Text(
                            '🎤  _ _ _ _ _ _ _ _  🎤',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Enjeu : ${card.sips} gorgées pour $currentPlayer 🍻',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    shadows: [Shadow(color: Colors.black87, blurRadius: 8)],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!_revealed)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: _isUiLocked ? null : _reveal,
                child: const Text(
                  'RÉVÉLER LES PAROLES',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF2A75),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: _isUiLocked ? null : () => _nextTurn(failed: true),
                      child: Text(
                        'RATÉ (+${card.sips} 🍺)',
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: _isUiLocked ? null : _onSuccess,
                      child: const Text(
                        'RÉUSSI ! 🎉',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                      ),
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

class _TeamBanner extends StatelessWidget {
  final String label;
  final int score;
  final int sips;
  final Color color;
  final bool active;

  const _TeamBanner({
    required this.label,
    required this.score,
    required this.sips,
    required this.color,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.24) : Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active ? color : Colors.white.withValues(alpha: 0.14),
          width: active ? 2 : 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 12)),
              Text('🍺 $sips', style: const TextStyle(color: Color(0xFFFCD34D), fontWeight: FontWeight.w800, fontSize: 11.5)),
            ],
          ),
          Text(
            '$score pt${score > 1 ? 's' : ''}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
          ),
        ],
      ),
    );
  }
}