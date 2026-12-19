import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../fiesta_feedback.dart';
import '../season_theme.dart';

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
  static const int _maxListenSeconds = 10;
  static const String _vercelApiUrl = 'https://fiesta-box.vercel.app/api/preview';

  static const List _difficultyOptions = [
    {'id': 'Tout', 'color': Color(0xFF38BDF8)},
    {'id': 'Facile', 'color': Color(0xFF10B981)},
    {'id': 'Moyen', 'color': Color(0xFFF59E0B)},
    {'id': 'Difficile', 'color': Color(0xFFFF2A75)},
  ];

  static const List _themeOptions = [
    {'id': 'Tout', 'title': 'Mélange total', 'icon': '🎲', 'desc': 'Tous les thèmes mélangés'},
    {'id': 'Musique', 'title': 'Musique', 'icon': '🎵', 'desc': 'Hits FR, rock, rap, années 80'},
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

  bool _gameStarted = false;
  String _selectedTheme = 'Tout';
  String _selectedDifficulty = 'Tout';
  late List<_BlindTrack> _queue;
  int _index = 0;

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
  int _secondsLeft = _maxListenSeconds;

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
  }

  @override
  void dispose() {
    _listenTimer?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadJsonCatalog() async {
    try {
      final raw = await rootBundle.loadString('assets/data/blind_test.json');
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .map((e) => _BlindTrack.fromJson(e as Map<String, dynamic>))
          .where((t) => t.title.isNotEmpty)
          .toList();

      if (!mounted) return;
      setState(() {
        _allTracks = parsed;
        _loadingCatalog = false;
        if (parsed.isEmpty) {
          _catalogError = 'Aucune musique trouvée dans assets/data/blind_test.json';
        }
      });
    } catch (e) {
      debugPrint('BLIND TEST JSON ERROR: $e');
      if (!mounted) return;
      setState(() {
        _loadingCatalog = false;
        _catalogError = 'Fichier assets/data/blind_test.json introuvable ou invalide.';
      });
    }
  }

  Future<String?> _fetchFreshPreviewUrl(String query) async {
    final cleanQuery = query.replaceAll('’', "'").replaceAll('‘', "'").trim();

    // 1. Sur le Web (Chrome local + Vercel) : passe par l'API Vercel (zéro CORS)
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

    // 2. Appel direct Deezer en priorité (App mobile iOS/Android + fallback local si besoin)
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

    // 3. Fallback iTunes Search API (store FR)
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

  int _countForTheme(String themeId) {
    return _allTracks.where((t) {
      final matchTheme = themeId == 'Tout' || t.theme == themeId;
      final matchDiff = _selectedDifficulty == 'Tout' || t.difficulty == _selectedDifficulty;
      return matchTheme && matchDiff;
    }).length;
  }

  void _startGame() {
    if (_allTracks.isEmpty) return;
    FiestaFeedback.vibrateMedium();
    final filtered = _allTracks.where((t) {
      final matchTheme = _selectedTheme == 'Tout' || t.theme == _selectedTheme;
      final matchDiff = _selectedDifficulty == 'Tout' || t.difficulty == _selectedDifficulty;
      return matchTheme && matchDiff;
    }).toList();

    if (filtered.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Aucune musique dans "$_selectedTheme" en niveau "$_selectedDifficulty".',
          ),
        ),
      );
      return;
    }

    _queue = List.of(filtered)..shuffle(_random);
    _index = 0;
    _scoreA = 0;
    _scoreB = 0;
    _sipsA = 0;
    _sipsB = 0;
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

  Future<void> _loadCurrentTrack() async {
    _stopTimer();
    await _player.stop();
    if (!mounted) return;

    final track = _queue[_index];
    setState(() {
      _loading = true;
      _playing = false;
      _hasStartedPlaying = false;
      _revealed = false;
      _roundAnswered = false;
      _roundVerdict = null;
      _secondsLeft = _maxListenSeconds;
      _error = null;
      _currentTrack = track;
      _currentPreviewUrl = null;
    });

    final freshUrl = await _fetchFreshPreviewUrl(track.query);
    if (!mounted) return;

    if (freshUrl == null) {
      setState(() {
        _loading = false;
        _error = 'Extrait audio indisponible pour ce titre.';
      });
      return;
    }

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
          setState(() => _secondsLeft = _maxListenSeconds);
        }
        await _player.play(UrlSource(_currentPreviewUrl!));
        _hasStartedPlaying = true;
      } else {
        await _player.resume();
      }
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
      debugPrint('PLAY ERROR: $e');
      if (!mounted) return;
      setState(() {
        _error = 'Erreur audio : $e';
        _playing = false;
      });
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
        _roundVerdict = 'Équipe B gagne ! Équipe A boit 1 gorgées 🍺';
      } else {
        _sipsA += 1;
        _sipsB += 1;
        _roundVerdict = 'Personne n’a trouvé ! Tout le monde boit 1 gorgées 🍻';
      }
    });
  }

  void _nextTrack() {
    FiestaFeedback.vibrateLight();
    _index++;
    if (_index >= _queue.length) {
      _queue.shuffle(_random);
      _index = 0;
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
                    _roundVerdict = null;
                  }),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ]
            : null,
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Difficulté des musiques',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: _difficultyOptions.map((diff) {
              final id = diff['id'] as String;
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
                      padding: const EdgeInsets.symmetric(vertical: 11),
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
                      child: Text(
                        id,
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
          const SizedBox(height: 20),
          const Text(
            'Choisis ta catégorie',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              itemCount: _themeOptions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final opt = _themeOptions[i];
                final id = opt['id']!;
                final selected = _selectedTheme == id;
                final count = _countForTheme(id);

                return GestureDetector(
                  onTap: () {
                    FiestaFeedback.vibrateLight();
                    setState(() => _selectedTheme = id);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selected
                          ? s.primary.withValues(alpha: 0.22)
                          : s.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? s.primary : Colors.white.withValues(alpha: 0.12),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(opt['icon']!, style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${opt['title']} ($count)',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                opt['desc']!,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 12.5,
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
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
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
    final current = _queue[_index];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
      child: Column(
        children: [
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
                    '${current.theme.toUpperCase()} • ${current.difficulty.toUpperCase()}',
                    style: TextStyle(
                      color: primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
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
                      width: 116,
                      height: 116,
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
                        size: 60,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '$_secondsLeft s',
                    style: TextStyle(
                      color: _secondsLeft <= 3 ? const Color(0xFFFF2A75) : Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black54, blurRadius: 8),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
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
                                  fontSize: 23,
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
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  shadows: [Shadow(color: Colors.black87, blurRadius: 10)],
                                ),
                              ),
                            ],
                          ),
                        )
                      : const Text(
                          '10 secondes d’écoute.\nQui a trouvé le titre ou l’artiste ?',
                          key: ValueKey('hid'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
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
          const SizedBox(height: 14),
          if (!_roundAnswered && !_loading && _error == null) ...[
            const Text(
              'QUELLE ÉQUIPE A EU BON ?',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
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
                onPressed: () => _awardWinner(null),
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
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _nextTrack,
                child: const Text(
                  'MANCHE SUIVANTE',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                ),
              ),
            ),
          ],
        ],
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