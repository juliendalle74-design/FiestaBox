import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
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
    final title = (json['title'] as String?) ?? '';
    final artist = (json['artist'] as String?) ?? '';
    return _BlindTrack(
      theme: (json['theme'] as String?) ?? 'Musique',
      label: (json['label'] as String?) ?? 'Musique',
      title: title,
      artist: artist,
      difficulty: (json['difficulty'] as String?) ?? 'Moyen',
      query: (json['query'] as String?) ?? '$artist $title',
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
    'assets/data/blind_test/disney.json',
    'assets/data/blind_test/films.json',
    'assets/data/blind_test/jeux_video.json',
    'assets/data/blind_test/musique.json',
    'assets/data/blind_test/noel.json',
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
    {'id': 'Films', 'title': 'Films', 'icon': '🎬', 'desc': 'Bandes originales de cinéma'},
    {'id': 'Jeux Vidéo', 'title': 'Jeux Vidéo', 'icon': '🎮', 'desc': 'Bandes originales gaming'},
    {'id': 'Pubs', 'title': 'Pubs Cultes', 'icon': '📢', 'desc': 'Les jingles inoubliables'},
    {'id': 'Noël', 'title': 'Spécial Noël', 'icon': '🎄', 'desc': 'Classiques des fêtes'},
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
  String? _error;

  _BlindTrack? _currentTrack;
  String? _currentPreviewUrl;
  Timer? _listenTimer;
  int _secondsLeft = 15;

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
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
        ),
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
    _listenTimer?.cancel();
    _player.dispose();
    super.dispose();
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
    });
  }

  void _openPlayerSelector() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectPlayersScreen(
          title: '🎵 Joueurs Blind Test',
          startButtonLabel: 'VALIDER LES JOUEURS ✅',
          onStart: (players, _) {
            setState(() {
              _players
                ..clear()
                ..addAll(players);
            });
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  Future<void> _loadJsonCatalog() async {
    try {
      final List <_BlindTrack> parsed = [];
      for (final path in _catalogFiles) {
        final raw = await rootBundle.loadString(path);
        final list = jsonDecode(raw) as List<dynamic>;
        parsed.addAll(
          list
              .map((e) => _BlindTrack.fromJson(e as Map<String, dynamic>))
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
        final results = (data['data'] as List<dynamic>?) ?? [];
        if (results.isNotEmpty) {
          final preview = (results.first as Map<String, dynamic>)['preview'] as String?;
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
        final results = (data['results'] as List<dynamic>?) ?? [];
        for (final item in results) {
          final preview = (item as Map<String, dynamic>)['previewUrl'] as String?;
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
    _loadCurrentTrack();
  }

  void _backToCategories() {
    _stopTimer();
    _player.stop();
    setState(() {
      _gameStarted = false;
      _playing = false;
    });
  }

  void _stopTimer() {
    _listenTimer?.cancel();
    _listenTimer = null;
  }

  Future<void> _silentSkipToNext() async {
    _consecutiveSkips++;
    if (_consecutiveSkips >= _maxConsecutiveSkips) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _playing = false;
        _error = 'Impossible de charger les extraits audio pour le moment.\nVérifie ta connexion et réessaie.';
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
    _stopTimer();
    await _player.stop();
    if (!mounted) return;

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
    if (!mounted) return;

    if (freshUrl == null) {
      debugPrint('SILENT SKIP (no previewUrl): ${track.query}');
      await _silentSkipToNext();
      return;
    }

    _consecutiveSkips = 0;
    _currentPreviewUrl = freshUrl;
    setState(() => _loading = false);
  }

  Future<void> _togglePlay() async {
    if (_currentTrack == null || _currentPreviewUrl == null) return;
    if (_playing) {
      _stopTimer();
      await _player.pause();
      setState(() => _playing = false);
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
    } catch (e) {
      debugPrint('SILENT SKIP (play error): $e');
      if (!mounted) return;
      _stopTimer();
      setState(() {
        _loading = true;
        _playing = false;
      });
      await _silentSkipToNext();
    }
  }

  Future<void> _awardWinner(String? team) async {
    _stopTimer();
    await _player.pause();
    FiestaFeedback.vibrateMedium();
    setState(() {
      _playing = false;
      _revealed = true;
      _roundAnswered = true;
      if (team == 'A') {
        _scoreA++;
        _sipsB += 1;
        _roundVerdict = 'Équipe A gagne ! Équipe B boit 1 gorgée 🍺';
      } else if (team == 'B') {
        _scoreB++;
        _sipsA += 1;
        _roundVerdict = 'Équipe B gagne ! Équipe A boit 1 gorgée 🍺';
      } else {
        _sipsA += 1;
        _sipsB += 1;
        _roundVerdict = 'Personne n’a trouvé ! Tout le monde boit 1 gorgée 🍻';
      }
    });
  }

  Future<void> _awardPlayerWinner(String? winner) async {
    _stopTimer();
    await _player.pause();
    FiestaFeedback.vibrateMedium();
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
        _roundVerdict = '$winner gagne 1 point ! Les autres boivent 1 gorgée 🍺';
      } else {
        for (final p in _players) {
          _playerSips[p] = (_playerSips[p] ?? 0) + 1;
        }
        _roundVerdict = 'Personne n’a trouvé ! Tout le monde boit 1 gorgée 🍻';
      }
    });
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
                    .where((e) =>
                        e.key.toLowerCase().contains(searchQuery.toLowerCase()))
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
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '${_allTracks.length} musiques',
                            style: TextStyle(
                              color: s.primary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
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
                        onChanged: (val) =>
                            setModalState(() => searchQuery = val.trim()),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const Divider(color: Colors.white10, height: 1),
                          itemBuilder: (_, i) {
                            final entry = filtered[i];
                            return ListTile(
                              dense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              title: Text(
                                entry.key,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: s.primary.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${entry.value}',
                                  style: TextStyle(
                                    color: s.primary,
                                    fontWeight: FontWeight.w900,
                                  ),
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
    final ranking = _players.toList()
      ..sort((a, b) => (_playerScores[b] ?? 0).compareTo(_playerScores[a] ?? 0));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🏆 Classement', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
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
                    PlayerAvatar(
                      name: p,
                      size: 32,
                      borderColor: index == 0 ? const Color(0xFFFFB800) : _season.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${index + 1}. $p',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text('$pts pt${pts > 1 ? "s" : ""} • 🍺 $sips',
                        style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold, fontSize: 12.5)),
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

  void _endGame() {
    _stopTimer();
    _player.stop();
    final Map<String, int> finalSips = _isTeamMode
        ? {'Équipe A': _sipsA, 'Équipe B': _sipsB}
        : Map<String, int>.from(_playerSips);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameEndScreen(
          gameTitle: 'Blind Test',
          gameKey: 'blind_test',
          sipsTracker: finalSips,
          season: _season,
          onReplay: () {
            Navigator.pop(context);
            _startGame();
          },
        ),
      ),
    );
  }

  void _nextTrack() {
    FiestaFeedback.vibrateLight();
    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _stopTimer();
      _player.stop();
      mix.finishCurrentGame(context);
      return;
    }

    if (mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer) {
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) {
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
                if (!_isTeamMode)
                  IconButton(
                    tooltip: 'Classement',
                    onPressed: _showLeaderboardDialog,
                    icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)),
                  ),
                IconButton(
                  tooltip: 'Changer de catégorie',
                  onPressed: _backToCategories,
                  icon: const Icon(Icons.category_rounded),
                ),
                IconButton(
                  tooltip: 'Réinitialiser les scores',
                  onPressed: () => setState(() {
                    _scoreA = 0;
                    _scoreB = 0;
                    _sipsA = 0;
                    _sipsB = 0;
                    for (final p in _players) {
                      _playerScores[p] = 0;
                      _playerSips[p] = 0;
                    }
                    _roundVerdict = null;
                  }),
                  icon: const Icon(Icons.refresh_rounded),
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
            child: _gameStarted ? _buildGameView(s) : _buildSetupView(s),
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
          child: Text(
            _catalogError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      );
    }

    final showMusicLabels =
        _selectedThemes.contains('Musique') && _availableMusicLabels.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mode de jeu',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ModeToggleButton(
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
              const SizedBox(width: 10),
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
                onPressed: _openPlayerSelector,
                icon: Icon(Icons.group_rounded, color: s.primary),
                label: Text(
                  _players.isEmpty
                      ? 'Sélectionner les joueurs (min. 2)'
                      : 'Gérer les joueurs (${_players.length})',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Text(
            'Nombre d’extraits',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Row(
            children: _trackLimitOptions.map((limit) {
              final selected = _selectedTrackLimit == limit;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    onTap: () {
                      FiestaFeedback.vibrateLight();
                      setState(() => _selectedTrackLimit = limit);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? s.primary.withValues(alpha: 0.28)
                            : s.surface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? s.primary : Colors.white.withValues(alpha: 0.14),
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        '$limit extraits',
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          const Text(
            'Difficulté des musiques',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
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
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    onTap: () {
                      FiestaFeedback.vibrateLight();
                      setState(() => _selectedDifficulty = id);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? color.withValues(alpha: 0.28)
                            : s.surface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? color : Colors.white.withValues(alpha: 0.14),
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            id,
                            style: TextStyle(
                              color: selected ? Colors.white : Colors.white70,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            sec,
                            style: TextStyle(
                              color: selected ? color : Colors.white38,
                              fontWeight: FontWeight.w900,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Choisis tes catégories',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                ..._themeOptions.map((opt) {
                  final id = opt['id']!;
                  final selected = _selectedThemes.contains(id);
                  final count = _countForTheme(id);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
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
                                  if (_selectedThemes.isEmpty) {
                                    _selectedThemes.add('Tout');
                                  }
                                } else {
                                  _selectedThemes.add(id);
                                }
                                if (!_selectedThemes.contains('Musique')) {
                                  _selectedLabels.clear();
                                }
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: selected
                                  ? s.primary.withValues(alpha: 0.22)
                                  : s.surface.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected ? s.primary : Colors.white.withValues(alpha: 0.12),
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(opt['icon']!, style: const TextStyle(fontSize: 26)),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${opt['title']} ($count)',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        opt['desc']!,
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.65),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                                  color: selected ? s.primary : Colors.white30,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (id == 'Musique' && showMusicLabels) ...[
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 2),
                            child: Text(
                              _selectedLabels.isEmpty
                                  ? 'Styles de musique (tous inclus)'
                                  : 'Styles sélectionnés (${_selectedLabels.length})',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _availableMusicLabels.map((label) {
                              final isSel = _selectedLabels.contains(label);
                              final lCount = _countForLabel(label);
                              return FilterChip(
                                label: Text('$label ($lCount)'),
                                selected: isSel,
                                selectedColor: s.primary.withValues(alpha: 0.35),
                                checkmarkColor: Colors.white,
                                backgroundColor: s.surface.withValues(alpha: 0.8),
                                labelStyle: TextStyle(
                                  color: isSel ? Colors.white : Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                                side: BorderSide(
                                  color: isSel ? s.primary : Colors.white24,
                                ),
                                onSelected: (val) {
                                  FiestaFeedback.vibrateLight();
                                  setState(() {
                                    if (val) {
                                      _selectedLabels.add(label);
                                    } else {
                                      _selectedLabels.remove(label);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: _startGame,
              child: const Text(
                'LANCER LA PARTIE',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, letterSpacing: 0.8),
              ),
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
                Expanded(
                  child: _ScoreCard(
                    label: 'Équipe A',
                    score: _scoreA,
                    sips: _sipsA,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ScoreCard(
                    label: 'Équipe B',
                    score: _scoreB,
                    sips: _sipsB,
                    color: teamBColor,
                  ),
                ),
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
                  return Container(
                    padding: const EdgeInsets.only(left: 5, right: 10),
                    decoration: BoxDecoration(
                      color: s.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: primary.withValues(alpha: 0.45)),
                    ),
                    child: Row(
                      children: [
                        PlayerAvatar(name: p, size: 32, borderColor: primary),
                        const SizedBox(width: 7),
                        Text(
                          '$p : $pts pt${pts > 1 ? "s" : ""} • 🍺 $sips',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                        ),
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
                    'EXTRAIT ${_playedCount + 1}/$_targetCount • ${current.label.toUpperCase()} • ${current.difficulty.toUpperCase()}',
                    style: TextStyle(
                      color: primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_loading)
                  CircularProgressIndicator(color: primary)
                else if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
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
                          BoxShadow(
                            color: (_secondsLeft == 0 ? Colors.black : primary)
                                .withValues(alpha: _playing ? 0.55 : 0.3),
                            blurRadius: _playing ? 32 : 18,
                            spreadRadius: _playing ? 6 : 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        _playing
                            ? Icons.pause_rounded
                            : (_secondsLeft == 0
                                ? Icons.replay_rounded
                                : Icons.play_arrow_rounded),
                        size: 58,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '$_secondsLeft s',
                    style: TextStyle(
                      color: _secondsLeft <= 3 ? const Color(0xFFFF2A75) : Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
                    ),
                  ),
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
                              Text(
                                _currentTrack!.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  shadows: [Shadow(color: Colors.black87, blurRadius: 10)],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _currentTrack!.artist,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF6EE7B7),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  shadows: [Shadow(color: Colors.black87, blurRadius: 10)],
                                ),
                              ),
                            ],
                          ),
                        )
                      : Text(
                          '$listenDuration secondes d’écoute.\nQui a trouvé le titre ou l’artiste ?',
                          key: const ValueKey('hid'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.4,
                            shadows: [Shadow(color: Colors.black87, blurRadius: 8)],
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!_roundAnswered && !_loading && _error == null) ...[
            Text(
              _isTeamMode ? 'QUELLE ÉQUIPE A EU BON ?' : 'QUI A TROUVÉ ?',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            if (_isTeamMode)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: teamBColor,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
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
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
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
                child: Text(
                  _roundVerdict!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLastTrack ? const Color(0xFFFFB800) : const Color(0xFF10B981),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _nextTrack,
                child: Text(
                  isLastTrack ? 'VOIR LE CLASSEMENT FINAL 🏆' : 'MANCHE SUIVANTE',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                ),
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

  const _ModeToggleButton({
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
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.28) : surface.withValues(alpha: 0.82),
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

class _ScoreCard extends StatelessWidget {
  final String label;
  final int score;
  final int sips;
  final Color color;

  const _ScoreCard({
    required this.label,
    required this.score,
    required this.sips,
    required this.color,
  });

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
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '🍺 $sips ${sips <= 1 ? "gorgée" : "gorgées"}',
              style: const TextStyle(
                color: Color(0xFFFCD34D),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}