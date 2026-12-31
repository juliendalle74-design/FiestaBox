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
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../season_theme.dart';
import '../select_players_screen.dart';

class _BlindTrack {
  final String theme;
  final String label;
  final String title;
  final String artist;
  final String difficulty;
  final String query;

  const _BlindTrack({
    required this.theme,
    required this.label,
    required this.title,
    required this.artist,
    required this.difficulty,
    required this.query,
  });

  factory _BlindTrack.fromJson(Map<String, dynamic> json) {
    final title = ((json['title'] as String?) ?? '').trim();
    final artist = ((json['artist'] as String?) ?? '').trim();
    final rawQuery = ((json['query'] as String?) ?? '').trim();
    return _BlindTrack(
      theme: ((json['theme'] as String?) ?? 'Musique').trim(),
      label: ((json['label'] as String?) ?? 'Musique').trim(),
      title: title,
      artist: artist,
      difficulty: ((json['difficulty'] as String?) ?? 'Moyen').trim(),
      query: rawQuery.isNotEmpty ? rawQuery : '$artist $title'.trim(),
    );
  }
}

class BlindTestScreen extends StatefulWidget {
  const BlindTestScreen({super.key});

  @override
  State<BlindTestScreen> createState() => _BlindTestScreenState();
}

class _BlindTestScreenState extends State<BlindTestScreen> {
  static const int _maxConsecutiveSkips = 10;
  static const String _vercelApiUrl = 'https://fiesta-box.vercel.app/api/preview';
  static const String _playersKey = 'fiesta_saved_players';
  static const List<int> _trackLimitOptions = [50, 100, 150];

  static const List<String> _catalogFiles = [
    'assets/data/blind_test/dessins_animes.json',
    'assets/data/blind_test/disney.json',
    'assets/data/blind_test/films.json',
    'assets/data/blind_test/jeux_video.json',
    'assets/data/blind_test/musique.json',
    'assets/data/blind_test/pubs.json',
    'assets/data/blind_test/series.json',
  ];

  static const List<Map<String, dynamic>> _difficultyOptions = [
    {'id': 'Tout', 'color': Color(0xFF38BDF8), 'sec': 'Auto'},
    {'id': 'Facile', 'color': Color(0xFF10B981), 'sec': '20s'},
    {'id': 'Moyen', 'color': Color(0xFFF59E0B), 'sec': '15s'},
    {'id': 'Difficile', 'color': Color(0xFFFF2A75), 'sec': '10s'},
  ];

  static const List<Map<String, dynamic>> _themeOptions = [
    {'id': 'Tout', 'title': 'Mélange total', 'icon': '🎲', 'desc': 'Tous les thèmes mélangés'},
    {'id': 'Musique', 'title': 'Musique', 'icon': '🎵', 'desc': 'Hits FR, rap, pop, funk, années 80...'},
    {'id': 'Séries', 'title': 'Séries & Animés', 'icon': '📺', 'desc': 'Génériques cultes de séries'},
    {'id': 'Disney', 'title': 'Disney', 'icon': '🏰', 'desc': 'Les classiques incontournables'},
    {'id': 'Dessins Animés', 'title': 'Dessins Animés', 'icon': '🧸', 'desc': 'Génériques cultes en français'},
    {'id': 'Films', 'title': 'Films', 'icon': '🎬', 'desc': 'Bandes originales de cinéma'},
    {'id': 'Jeux Vidéo', 'title': 'Jeux Vidéo', 'icon': '🎮', 'desc': 'Bandes originales gaming'},
    {'id': 'Pubs', 'title': 'Pubs Cultes', 'icon': '📢', 'desc': 'Les jingles inoubliables'},
  ];

  final Random _random = Random();
  final AudioPlayer _player = AudioPlayer();
  SeasonConfig get _season => SeasonManager.getCurrentSeason();

  List<_BlindTrack> _allTracks = [];
  bool _loadingCatalog = true;
  String? _catalogError;

  bool _isTeamMode = true;
  final List<String> _players = [];
  final Map<String, int> _playerScores = {};
  final Map<String, int> _playerSips = {};

  bool _gameStarted = false;
  final Set<String> _selectedThemes = {'Tout'};
  final Set<String> _selectedLabels = {};
  String _selectedDifficulty = 'Tout';
  int _selectedTrackLimit = 50;

  List<_BlindTrack> _pool = [];
  int _poolIndex = 0;
  int _playedCount = 0;
  int _targetCount = 50;
  int _consecutiveSkips = 0;
  int _requestToken = 0;
  int _currentPlayerIndex = 0;

  int _scoreA = 0;
  int _scoreB = 0;
  int _sipsA = 0;
  int _sipsB = 0;
  String? _roundVerdict;

  bool _loading = false;
  bool _playing = false;
  bool _hasStartedPlaying = false;
  bool _revealed = false;
  bool _roundAnswered = false;
  bool _navigatedToEnd = false;
  String? _error;

  _BlindTrack? _currentTrack;
  String? _currentPreviewUrl;
  Timer? _listenTimer;
  int _secondsLeft = 15;

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  bool get _isUiLocked => _toastMessage != null || _showTurnWatermark;

  String get _currentPlayer =>
      _players.isEmpty ? 'Joueur 1' : _players[_currentPlayerIndex % _players.length];

  int _listenDurationFor(_BlindTrack? track) {
    final diff = _selectedDifficulty != 'Tout'
        ? _selectedDifficulty
        : (track?.difficulty ?? 'Moyen');
    switch (diff) {
      case 'Facile':
        return 20;
      case 'Difficile':
        return 10;
      case 'Moyen':
      default:
        return 15;
    }
  }

  int get _currentMaxSeconds => _listenDurationFor(_currentTrack);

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
    _loadJsonCatalog();
    _loadPlayers();
  }

  @override
  void dispose() {
    _requestToken++;
    _stopTimer();
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _player.dispose();
    super.dispose();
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

  Map<String, int> _currentSipsMap() {
    return _isTeamMode
        ? {'Équipe A': _sipsA, 'Équipe B': _sipsB}
        : Map<String, int>.from(_playerSips);
  }

  void _syncMixSips(Map<String, int> sips) {
    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      mix.recordCurrentGameSips(Map<String, int>.from(sips));
    }
  }

  Future<void> _loadPlayers() async {
    await PlayerAvatarService.loadAll();
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_playersKey) ?? [];
    if (!mounted) return;
    setState(() {
      _players
        ..clear()
        ..addAll(saved);
      for (final p in _players) {
        _playerScores.putIfAbsent(p, () => 0);
        _playerSips.putIfAbsent(p, () => 0);
      }
    });
  }

  Future<void> _savePlayers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_playersKey, List<String>.from(_players));
  }

  void _openPlayerSelector() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectPlayersScreen(
          title: '🎵 Joueurs Blind Test',
          startButtonLabel: 'VALIDER LES JOUEURS ✅',
          onStart: (players, _) async {
            setState(() {
              _players
                ..clear()
                ..addAll(players);
              for (final p in _players) {
                _playerScores.putIfAbsent(p, () => 0);
                _playerSips.putIfAbsent(p, () => 0);
              }
            });
            await _savePlayers();
            if (!mounted) return;
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  Future<void> _loadJsonCatalog() async {
    try {
      final List<_BlindTrack> parsed = [];
      for (final path in _catalogFiles) {
        final raw = await rootBundle.loadString(path);
        final list = jsonDecode(raw) as List<dynamic>;
        parsed.addAll(
          list
              .whereType<Map<String, dynamic>>()
              .map((e) => _BlindTrack.fromJson(Map<String, dynamic>.from(e)))
              .where((t) => t.title.isNotEmpty),
        );
      }

      if (!mounted) return;
      setState(() {
        _allTracks = parsed;
        _loadingCatalog = false;
        if (parsed.isEmpty) {
          _catalogError = 'Aucune musique trouvée dans assets/data/blind_test/';
        }
      });
    } catch (e) {
      debugPrint('BLIND TEST JSON ERROR: $e');
      if (!mounted) return;
      setState(() {
        _loadingCatalog = false;
        _catalogError = 'Erreur de chargement des fichiers assets/data/blind_test/.';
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
        debugPrint('VERCEL API ERROR: $e');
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
      debugPrint('DEEZER LIVE FETCH ERROR: $e');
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
      debugPrint('ITUNES FETCH ERROR: $e');
    }

    return null;
  }

  List<String> get _availableMusicLabels {
    final labels = _allTracks
        .where((t) => t.theme == 'Musique')
        .map((t) => t.label.trim())
        .where((l) => l.isNotEmpty && l.toLowerCase() != 'musique')
        .toSet()
        .toList()
      ..sort();
    return labels;
  }

  bool _matchesSelection(_BlindTrack t) {
    final matchDiff =
        _selectedDifficulty == 'Tout' || t.difficulty == _selectedDifficulty;
    if (!matchDiff) return false;

    final matchTheme =
        _selectedThemes.contains('Tout') || _selectedThemes.contains(t.theme);
    if (!matchTheme) return false;

    if (_selectedLabels.isNotEmpty && t.theme == 'Musique') {
      return _selectedLabels.contains(t.label.trim());
    }
    return true;
  }

  int _countForTheme(String themeId) {
    return _allTracks.where((t) {
      final matchTheme = themeId == 'Tout' || t.theme == themeId;
      final matchDiff =
          _selectedDifficulty == 'Tout' || t.difficulty == _selectedDifficulty;
      return matchTheme && matchDiff;
    }).length;
  }

  int _countForLabel(String label) {
    return _allTracks.where((t) {
      final matchTheme = t.theme == 'Musique';
      final matchLabel = t.label.trim() == label;
      final matchDiff =
          _selectedDifficulty == 'Tout' || t.difficulty == _selectedDifficulty;
      return matchTheme && matchLabel && matchDiff;
    }).length;
  }

  void _startGame() {
    if (_allTracks.isEmpty) return;
    if (!_isTeamMode && _players.length < 2) {
      _openPlayerSelector();
      return;
    }

    FiestaFeedback.vibrateMedium();
    final filtered = _allTracks.where(_matchesSelection).toList();

    if (filtered.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Aucune musique trouvée pour cette sélection en niveau "$_selectedDifficulty".',
          ),
        ),
      );
      return;
    }

    _pool = List.of(filtered)..shuffle(_random);
    _poolIndex = 0;
    _playedCount = 0;
    _targetCount = min(_selectedTrackLimit, _pool.length);
    _consecutiveSkips = 0;
    _currentPlayerIndex = 0;
    _navigatedToEnd = false;
    _scoreA = 0;
    _scoreB = 0;
    _sipsA = 0;
    _sipsB = 0;
    _playerScores
      ..clear()
      ..addEntries(_players.map((p) => MapEntry(p, 0)));
    _playerSips
      ..clear()
      ..addEntries(_players.map((p) => MapEntry(p, 0)));
    _roundVerdict = null;
    setState(() => _gameStarted = true);

    if (!_isTeamMode && _players.isNotEmpty) {
      _triggerTurnWatermark(_currentPlayer);
    }
    _loadCurrentTrack();
  }

  void _stopTimer() {
    _listenTimer?.cancel();
    _listenTimer = null;
  }

  Future<void> _silentSkipToNext(int token) async {
    if (token != _requestToken || !mounted) return;
    _consecutiveSkips++;
    if (_consecutiveSkips >= _maxConsecutiveSkips) {
      setState(() {
        _loading = false;
        _playing = false;
        _error =
            'Impossible de charger les extraits audio pour le moment.\nVérifie ta connexion et réessaie.';
      });
      return;
    }

    _poolIndex++;
    if (_poolIndex >= _pool.length) {
      _endGame();
      return;
    }
    await _loadCurrentTrack();
  }

  Future<void> _loadCurrentTrack() async {
    final token = ++_requestToken;
    _stopTimer();
    await _player.stop();
    if (!mounted || token != _requestToken) return;

    if (_poolIndex >= _pool.length || _playedCount >= _targetCount) {
      _endGame();
      return;
    }

    final track = _pool[_poolIndex];
    setState(() {
      _loading = true;
      _playing = false;
      _hasStartedPlaying = false;
      _revealed = false;
      _roundAnswered = false;
      _roundVerdict = null;
      _secondsLeft = _listenDurationFor(track);
      _error = null;
      _currentTrack = track;
      _currentPreviewUrl = null;
    });

    final freshUrl = await _fetchFreshPreviewUrl(track.query);
    if (!mounted || token != _requestToken) return;

    if (freshUrl == null) {
      await _silentSkipToNext(token);
      return;
    }

    _consecutiveSkips = 0;
    setState(() {
      _currentPreviewUrl = freshUrl;
      _loading = false;
    });
  }

  Future<void> _togglePlay() async {
    if (_isUiLocked || _currentTrack == null || _currentPreviewUrl == null) return;
    if (_playing) {
      _stopTimer();
      await _player.pause();
      if (mounted) setState(() => _playing = false);
      return;
    }

    try {
      FiestaFeedback.vibrateLight();
      if (!_hasStartedPlaying || _secondsLeft == 0) {
        if (_secondsLeft == 0) {
          setState(() => _secondsLeft = _currentMaxSeconds);
        }
        final isM4a = _currentPreviewUrl!.toLowerCase().contains('.m4a');
        await _player.play(
          UrlSource(
            _currentPreviewUrl!,
            mimeType: isM4a ? 'audio/mp4' : 'audio/mpeg',
          ),
        );
        _hasStartedPlaying = true;
      } else {
        await _player.resume();
      }
      if (!mounted) return;
      setState(() => _playing = true);

      _stopTimer();
      _listenTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_secondsLeft <= 1) {
          timer.cancel();
          await _player.pause();
          FiestaFeedback.vibrateError();
          setState(() {
            _secondsLeft = 0;
            _playing = false;
            _revealed = true;
          });
        } else {
          setState(() => _secondsLeft--);
        }
      });
    } catch (_) {
      if (!mounted) return;
      _stopTimer();
      setState(() {
        _loading = true;
        _playing = false;
      });
      await _silentSkipToNext(_requestToken);
    }
  }

  Future<void> _awardWinner(String? team) async {
    if (_isUiLocked || _roundAnswered) return;
    _stopTimer();
    await _player.pause();
    FiestaFeedback.vibrateMedium();

    final String verdict;
    final Color toastColor;
    if (team == 'A') {
      verdict = 'Équipe A gagne ! Équipe B boit 1 gorgée 🍺';
      toastColor = const Color(0xFF10B981);
    } else if (team == 'B') {
      verdict = 'Équipe B gagne ! Équipe A boit 1 gorgée 🍺';
      toastColor = const Color(0xFF10B981);
    } else {
      verdict = 'Personne n’a trouvé ! Tout le monde boit 1 gorgée 🍻';
      toastColor = const Color(0xFFFF2A75);
    }

    setState(() {
      _playing = false;
      _revealed = true;
      _roundAnswered = true;
      if (team == 'A') {
        _scoreA++;
        _sipsB += 1;
      } else if (team == 'B') {
        _scoreB++;
        _sipsA += 1;
      } else {
        _sipsA += 1;
        _sipsB += 1;
      }
      _roundVerdict = verdict;
    });

    _syncMixSips(_currentSipsMap());
    _showToast(verdict, color: toastColor);
  }

  Future<void> _awardPlayerWinner(String? winner) async {
    if (_isUiLocked || _roundAnswered) return;
    _stopTimer();
    await _player.pause();
    FiestaFeedback.vibrateMedium();

    final String verdict;
    final Color toastColor;
    if (winner != null) {
      verdict = '$winner gagne 1 point ! Les autres boivent 1 gorgée 🍺';
      toastColor = const Color(0xFF10B981);
    } else {
      verdict = 'Personne n’a trouvé ! Tout le monde boit 1 gorgée 🍻';
      toastColor = const Color(0xFFFF2A75);
    }

    setState(() {
      _playing = false;
      _revealed = true;
      _roundAnswered = true;
      if (winner != null) {
        _playerScores[winner] = (_playerScores[winner] ?? 0) + 1;
        for (final p in _players) {
          if (p != winner) {
            _playerSips[p] = (_playerSips[p] ?? 0) + 1;
          }
        }
      } else {
        for (final p in _players) {
          _playerSips[p] = (_playerSips[p] ?? 0) + 1;
        }
      }
      _roundVerdict = verdict;
    });

    _syncMixSips(_currentSipsMap());
    _showToast(verdict, color: toastColor);
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          '📜 Règles : Blind Test',
          style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold),
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1. Lance l’extrait et écoute le chrono (10s, 15s ou 20s selon la difficulté).',
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                '2. Trouve le titre ou l’artiste : l’équipe ou le joueur gagnant marque 1 point et les autres boivent 1 gorgée 🍺.',
                style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                '3. Si personne ne trouve : tout le monde boit 1 gorgée 🍻.',
                style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold),
              ),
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

  void _showAddPlayerDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('👤 Ajouter un joueur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                _playerScores[name] = 0;
                _playerSips[name] = 0;
                if (_isTeamMode) {
                  _isTeamMode = false;
                }
              });
              await _savePlayers();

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

  void _showArtistsStatsSheet() {
    final Map<String, int> counts = {};
    for (final t in _allTracks) {
      final artist = t.artist.split(' • ').first.trim();
      if (artist.isEmpty) continue;
      counts[artist] = (counts[artist] ?? 0) + 1;
    }

    final sortedArtists = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    String searchQuery = '';
    final s = _season;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: s.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = searchQuery.isEmpty
                ? sortedArtists
                : sortedArtists
                    .where((e) => e.key.toLowerCase().contains(searchQuery.toLowerCase()))
                    .toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.78,
              minChildSize: 0.45,
              maxChildSize: 0.92,
              expand: false,
              builder: (_, scrollController) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Artistes (${sortedArtists.length})',
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            '${_allTracks.length} musiques',
                            style: TextStyle(color: s.primary, fontSize: 13.5, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Rechercher un artiste (ex: SCH, Jul...)',
                          hintStyle: const TextStyle(color: Colors.white54),
                          prefixIcon: const Icon(Icons.search, color: Colors.white54),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.08),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        ),
                        onChanged: (val) => setModalState(() => searchQuery = val.trim()),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const Divider(color: Colors.white10, height: 1),
                          itemBuilder: (_, i) {
                            final entry = filtered[i];
                            return ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                              title: Text(
                                entry.key,
                                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: s.primary.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${entry.value}',
                                  style: TextStyle(color: s.primary, fontWeight: FontWeight.w900),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _showLeaderboardDialog() {
    if (_isTeamMode) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: _season.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('🏆 Compteur de Gorgées', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ScoreCard(label: 'Équipe A', score: _scoreA, sips: _sipsA, color: _season.primary),
              const SizedBox(height: 10),
              _ScoreCard(label: 'Équipe B', score: _scoreB, sips: _sipsB, color: const Color(0xFFF59E0B)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer', style: TextStyle(color: Colors.white70))),
          ],
        ),
      );
      return;
    }

    final ranking = _players.toList()
      ..sort((a, b) => (_playerSips[b] ?? 0).compareTo(_playerSips[a] ?? 0));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🏆 Compteur de Gorgées', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: ranking.length,
            itemBuilder: (context, index) {
              final p = ranking[index];
              final pts = _playerScores[p] ?? 0;
              final sips = _playerSips[p] ?? 0;
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: index == 0 ? const Color(0xFFFFB800) : Colors.white10),
                ),
                child: Row(
                  children: [
                    PlayerAvatar(name: p, size: 32, borderColor: index == 0 ? const Color(0xFFFFB800) : _season.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${index + 1}. $p ($pts pt${pts > 1 ? "s" : ""})',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text('$sips 🍺', style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer', style: TextStyle(color: Colors.white70))),
        ],
      ),
    );
  }

  void _endGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _requestToken++;
    _stopTimer();
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _player.stop();

    final finalSips = _currentSipsMap();
    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      mix.recordCurrentGameSips(finalSips);
      mix.finishCurrentGame(context);
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameEndScreen(
          gameTitle: 'Blind Test',
          gameKey: 'blind_test',
          sipsTracker: finalSips,
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const BlindTestScreen()),
            );
          },
        ),
      ),
    );
  }

  void _nextTrack() {
    if (_isUiLocked) return;
    FiestaFeedback.vibrateLight();
    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _endGame();
      return;
    }

    if (mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer) {
      _syncMixSips(_currentSipsMap());
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) {
        _requestToken++;
        _stopTimer();
        _player.stop();
        return;
      }
    }

    _playedCount++;
    _poolIndex++;
    if (_playedCount >= _targetCount || _poolIndex >= _pool.length) {
      _endGame();
      return;
    }
    _consecutiveSkips = 0;
    if (!_isTeamMode && _players.isNotEmpty) {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _triggerTurnWatermark(_currentPlayer);
    }
    _loadCurrentTrack();
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;

    return Scaffold(
      backgroundColor: s.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Blind Test', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: _gameStarted
            ? [
                IconButton(
                  tooltip: 'Règles',
                  onPressed: _isUiLocked ? null : _showRulesDialog,
                  icon: Icon(Icons.help_outline_rounded, color: s.primary),
                ),
                IconButton(
                  tooltip: 'Ajouter un joueur',
                  onPressed: _isUiLocked ? null : _showAddPlayerDialog,
                  icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF10B981)),
                ),
                IconButton(
                  tooltip: 'Classement',
                  onPressed: _isUiLocked ? null : _showLeaderboardDialog,
                  icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)),
                ),
                IconButton(
                  tooltip: 'Arrêter la partie',
                  onPressed: _isUiLocked ? null : _endGame,
                  icon: const Icon(Icons.stop_circle_outlined, color: Color(0xFFFF2A75)),
                ),
              ]
            : [
                if (!_loadingCatalog && _allTracks.isNotEmpty)
                  IconButton(
                    tooltip: 'Artistes & nombre de musiques',
                    onPressed: _showArtistsStatsSheet,
                    icon: const Icon(Icons.info_outline_rounded),
                  ),
              ],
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
                    s.backgroundBottom.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: _gameStarted ? _buildGameView(s) : _buildSetupView(s),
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
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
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
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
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
                            name: _turnWatermarkName.isEmpty ? _currentPlayer : _turnWatermarkName,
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
                            (_turnWatermarkName.isEmpty ? _currentPlayer : _turnWatermarkName).toUpperCase(),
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

  Widget _buildSetupView(SeasonConfig s) {
    if (_loadingCatalog) {
      return Center(child: CircularProgressIndicator(color: s.primary));
    }
    if (_catalogError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_catalogError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16)),
        ),
      );
    }

    final showMusicLabels = _selectedThemes.contains('Musique') && _availableMusicLabels.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _ModeToggleButton(
                  label: '👥 Équipes',
                  selected: _isTeamMode,
                  color: s.primary,
                  surface: s.surface,
                  onTap: () {
                    FiestaFeedback.vibrateLight();
                    setState(() => _isTeamMode = true);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ModeToggleButton(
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
            ],
          ),
          if (!_isTeamMode) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: s.primary.withValues(alpha: 0.7)),
                  padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _openPlayerSelector,
                icon: Icon(Icons.group_rounded, color: s.primary, size: 18),
                label: Text(
                  _players.isEmpty ? 'Joueurs (min. 2)' : 'Joueurs (${_players.length})',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: _trackLimitOptions.map((limit) {
              final selected = _selectedTrackLimit == limit;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: GestureDetector(
                    onTap: () {
                      FiestaFeedback.vibrateLight();
                      setState(() => _selectedTrackLimit = limit);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? s.primary.withValues(alpha: 0.28) : s.surface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: selected ? s.primary : Colors.white.withValues(alpha: 0.14), width: selected ? 1.8 : 1),
                      ),
                      child: Text(
                        '$limit titres',
                        style: TextStyle(color: selected ? Colors.white : Colors.white70, fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Row(
            children: _difficultyOptions.map((diff) {
              final id = diff['id'] as String;
              final sec = diff['sec'] as String;
              final color = diff['color'] as Color;
              final selected = _selectedDifficulty == id;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: GestureDetector(
                    onTap: () {
                      FiestaFeedback.vibrateLight();
                      setState(() => _selectedDifficulty = id);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? color.withValues(alpha: 0.28) : s.surface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: selected ? color : Colors.white.withValues(alpha: 0.14), width: selected ? 1.8 : 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              id,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: selected ? Colors.white : Colors.white70, fontWeight: FontWeight.w800, fontSize: 11.5),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(sec, style: TextStyle(color: selected ? color : Colors.white38, fontWeight: FontWeight.w900, fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          const Text('Catégories', style: TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: _themeOptions.map((opt) {
                final id = opt['id'] as String;
                final selected = _selectedThemes.contains(id);
                final count = _countForTheme(id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          FiestaFeedback.vibrateLight();
                          setState(() {
                            if (id == 'Tout') {
                              _selectedThemes
                                ..clear()
                                ..add('Tout');
                              _selectedLabels.clear();
                            } else {
                              _selectedThemes.remove('Tout');
                              if (_selectedThemes.contains(id)) {
                                _selectedThemes.remove(id);
                                if (_selectedThemes.isEmpty) _selectedThemes.add('Tout');
                              } else {
                                _selectedThemes.add(id);
                              }
                              if (!_selectedThemes.contains('Musique')) _selectedLabels.clear();
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            color: selected ? s.primary.withValues(alpha: 0.22) : s.surface.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: selected ? s.primary : Colors.white.withValues(alpha: 0.12), width: selected ? 1.8 : 1),
                          ),
                          child: Row(
                            children: [
                              Text(opt['icon'] as String, style: const TextStyle(fontSize: 20)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${opt['title']} ($count)', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
                                    Text(opt['desc'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: 0.62), fontSize: 11)),
                                  ],
                                ),
                              ),
                              Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined, size: 20, color: selected ? s.primary : Colors.white30),
                            ],
                          ),
                        ),
                      ),
                      if (id == 'Musique' && showMusicLabels) ...[
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 5,
                          runSpacing: 4,
                          children: _availableMusicLabels.map((label) {
                            final isSel = _selectedLabels.contains(label);
                            final lCount = _countForLabel(label);
                            return GestureDetector(
                              onTap: () {
                                FiestaFeedback.vibrateLight();
                                setState(() {
                                  if (_selectedLabels.contains(label)) {
                                    _selectedLabels.remove(label);
                                  } else {
                                    _selectedLabels.add(label);
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isSel
                                      ? s.primary.withValues(alpha: 0.35)
                                      : s.surface.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSel ? s.primary : Colors.white24,
                                    width: isSel ? 1.5 : 1,
                                  ),
                                ),
                                child: Text(
                                  '$label ($lCount)',
                                  style: TextStyle(
                                    color: isSel ? Colors.white : Colors.white70,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: s.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _startGame,
              child: const Text('LANCER LA PARTIE', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameView(SeasonConfig s) {
    final primary = s.primary;
    const teamBColor = Color(0xFFF59E0B);
    final current = _currentTrack ?? _pool[_poolIndex];
    final isLastTrack = _playedCount + 1 >= _targetCount;
    final listenDuration = _currentMaxSeconds;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
      child: Column(
        children: [
          if (_isTeamMode)
            Row(
              children: [
                Expanded(child: _ScoreCard(label: 'Équipe A', score: _scoreA, sips: _sipsA, color: primary)),
                const SizedBox(width: 12),
                Expanded(child: _ScoreCard(label: 'Équipe B', score: _scoreB, sips: _sipsB, color: teamBColor)),
              ],
            )
          else
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _players.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final p = _players[i];
                  final pts = _playerScores[p] ?? 0;
                  final sips = _playerSips[p] ?? 0;
                  final isActive = i == (_currentPlayerIndex % _players.length);
                  return Container(
                    padding: const EdgeInsets.only(left: 5, right: 10),
                    decoration: BoxDecoration(
                      color: isActive ? primary.withValues(alpha: 0.24) : s.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: isActive ? primary : primary.withValues(alpha: 0.45), width: isActive ? 2 : 1),
                    ),
                    child: Row(
                      children: [
                        PlayerAvatar(name: p, size: 32, borderColor: primary),
                        const SizedBox(width: 7),
                        Text('$p : $pts pt${pts > 1 ? "s" : ""} • 🍺 $sips', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                      ],
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: s.surface.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primary.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    'EXTRAIT ${_playedCount + 1}/$_targetCount • ${current.theme.toUpperCase()} • ${current.difficulty.toUpperCase()}',
                    style: TextStyle(color: primary, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.0),
                  ),
                ),
                const SizedBox(height: 24),
                if (_loading)
                  CircularProgressIndicator(color: primary)
                else if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  )
                else ...[
                  GestureDetector(
                    onTap: _togglePlay,
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: _secondsLeft == 0 ? Colors.white24 : primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: (_secondsLeft == 0 ? Colors.black : primary).withValues(alpha: _playing ? 0.55 : 0.3), blurRadius: _playing ? 32 : 18, spreadRadius: _playing ? 6 : 2),
                        ],
                      ),
                      child: Icon(
                        _playing ? Icons.pause_rounded : (_secondsLeft == 0 ? Icons.replay_rounded : Icons.play_arrow_rounded),
                        size: 58,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('$_secondsLeft s', style: TextStyle(color: _secondsLeft <= 3 ? const Color(0xFFFF2A75) : Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                ],
                const SizedBox(height: 18),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _revealed && _currentTrack != null
                      ? Padding(
                          key: const ValueKey('rev'),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            children: [
                              if (_currentTrack!.theme != 'Musique') ...[
                                Text(
                                  _currentTrack!.label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: primary,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                              ],
                              Text(
                                _currentTrack!.title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _currentTrack!.theme != 'Musique' ? 18 : 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currentTrack!.artist,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF6EE7B7),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Text('$listenDuration secondes d’écoute.\nQui a trouvé le titre ou l’artiste ?', key: const ValueKey('hid'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!_roundAnswered && !_loading && _error == null) ...[
            Text(_isTeamMode ? 'QUELLE ÉQUIPE A EU BON ?' : 'QUI A TROUVÉ ?', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
            const SizedBox(height: 8),
            if (_isTeamMode)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        onPressed: () => _awardWinner('A'),
                        child: const Text('ÉQUIPE A ✓', style: TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: teamBColor, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        onPressed: () => _awardWinner('B'),
                        child: const Text('ÉQUIPE B ✓', style: TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ),
                ],
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _players.map((p) {
                  return GestureDetector(
                    onTap: () => _awardPlayerWinner(p),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: primary, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PlayerAvatar(name: p, size: 28, borderColor: primary),
                          const SizedBox(width: 6),
                          Text(p, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white70, side: const BorderSide(color: Colors.white24), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: () => _isTeamMode ? _awardWinner(null) : _awardPlayerWinner(null),
                child: const Text('PERSONNE (Révéler)', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ] else ...[
            if (_roundVerdict != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.6)),
                ),
                child: Text(_roundVerdict!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800)),
              ),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: isLastTrack ? const Color(0xFFFFB800) : const Color(0xFF10B981), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                onPressed: _nextTrack,
                child: Text(isLastTrack ? 'VOIR LE CLASSEMENT FINAL 🏆' : 'MANCHE SUIVANTE', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeToggleButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final Color surface;
  final VoidCallback onTap;

  const _ModeToggleButton({required this.label, required this.selected, required this.color, required this.surface, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.28) : surface.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : Colors.white.withValues(alpha: 0.14), width: selected ? 1.8 : 1),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.white70, fontWeight: FontWeight.w800, fontSize: 12.5)),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String label;
  final int score;
  final int sips;
  final Color color;

  const _ScoreCard({required this.label, required this.score, required this.sips, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 2),
          Text('$score', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 26)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(10)),
            child: Text('🍺 $sips ${sips <= 1 ? "gorgée" : "gorgées"}', style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 11, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}