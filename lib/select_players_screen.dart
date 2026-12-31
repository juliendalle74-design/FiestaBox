import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fiesta_feedback.dart';
import 'fiesta_mix/fiesta_mix_manager.dart';
import 'player_avatar.dart';
import 'season_theme.dart';

class SelectPlayersScreen extends StatefulWidget {
  final String title;
  final String startButtonLabel;
  final String? limitLabel;
  final List<int?> limitOptions;
  final int? initialLimit;
  final String? subtitle;
  final int minPlayers;
  final void Function(List<String> players, int? selectedLimit) onStart;

  const SelectPlayersScreen({
    super.key,
    required this.title,
    required this.startButtonLabel,
    required this.onStart,
    this.limitLabel,
    this.limitOptions = const [],
    this.initialLimit,
    this.subtitle,
    this.minPlayers = 2,
  });

  @override
  State<SelectPlayersScreen> createState() => _SelectPlayersScreenState();
}

class _SelectPlayersScreenState extends State<SelectPlayersScreen> {
  static const String _playersKey = 'fiesta_saved_players';

  final List<String> _players = [];
  final TextEditingController _controller = TextEditingController();
  SeasonConfig _season = SeasonManager.getCurrentSeason();
  bool _isLoading = true;
  bool _autoStarting = false;
  int? _selectedLimit;

  @override
  void initState() {
    super.initState();
    _selectedLimit = widget.initialLimit;
    _init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final mix = FiestaMixManager.instance;
    final bool isMixSetup = widget.title.contains('Fiesta Mix');

    // Si on est déjà dans une session Fiesta Mix, on saute la saisie des joueurs !
    if (mix.isActive && !isMixSetup && mix.players.length >= widget.minPlayers) {
      await PlayerAvatarService.loadAll();
      if (!mounted) return;
      setState(() => _autoStarting = true);

      final int? limit = (mix.mode == FiestaMixMode.oneRoundPerPlayer &&
              widget.limitOptions.isNotEmpty)
          ? mix.players.length
          : _selectedLimit;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onStart(List<String>.from(mix.players), limit);
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedSeason = prefs.getString('selected_season');
    final season = savedSeason != null
        ? SeasonManager.getSeason(
            AppSeason.values.firstWhere(
              (e) => e.name == savedSeason,
              orElse: () => AppSeason.auto,
            ),
          )
        : SeasonManager.getCurrentSeason();

    final savedPlayers = prefs.getStringList(_playersKey) ?? [];
    await PlayerAvatarService.loadAll();

    if (!mounted) return;
    setState(() {
      _season = season;
      _players.addAll(savedPlayers);
      _isLoading = false;
    });
  }

  Future<void> _savePlayers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_playersKey, _players);
  }

  Future<void> _addPlayer() async {
    final name = _controller.text.trim();
    if (name.isEmpty ||
        _players.any((p) => p.toLowerCase() == name.toLowerCase())) {
      return;
    }
    FiestaFeedback.vibrateLight();
    setState(() {
      _players.add(name);
      _controller.clear();
    });
    await _savePlayers();
  }

  Future<void> _removePlayer(int index) async {
    FiestaFeedback.vibrateLight();
    setState(() => _players.removeAt(index));
    await _savePlayers();
  }

  Future<void> _clearAllPlayers() async {
    FiestaFeedback.vibrateLight();
    setState(() => _players.clear());
    await _savePlayers();
  }

  Future<void> _startGame() async {
    if (_players.length < widget.minPlayers) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Il faut au moins ${widget.minPlayers} joueurs pour lancer la partie !',
          ),
          backgroundColor: _season.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }
    FiestaFeedback.vibrateMedium();
    await _savePlayers();
    if (!mounted) return;
    widget.onStart(List<String>.from(_players), _selectedLimit);
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;

    if (_autoStarting) {
      return Scaffold(
        backgroundColor: s.background,
        body: Center(
          child: CircularProgressIndicator(color: s.primary),
        ),
      );
    }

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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (_players.isNotEmpty)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_sweep_rounded,
                            color: Colors.white70,
                          ),
                          tooltip: 'Vider la liste',
                          onPressed: _clearAllPlayers,
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'JOUEURS SAUVEGARDÉS',
                    style: TextStyle(
                      color: s.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle ??
                        'Appuie sur un avatar pour changer l’emoji ou prendre une photo.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: s.surface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: s.primary.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              hintText: 'Ajouter un prénom...',
                              hintStyle: TextStyle(color: Colors.white38),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _addPlayer(),
                          ),
                        ),
                        GestureDetector(
                          onTap: _addPlayer,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [s.primary, s.secondary],
                              ),
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: Colors.black,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _isLoading
                        ? Center(
                            child: CircularProgressIndicator(color: s.primary),
                          )
                        : _players.isEmpty
                            ? Center(
                                child: Text(
                                  'Ajoutez au moins ${widget.minPlayers} joueurs.\nIls seront mémorisés pour tous les jeux !',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.55),
                                    height: 1.4,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _players.length,
                                itemBuilder: (context, index) {
                                  final name = _players[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                      color: s.surface.withValues(alpha: 0.88),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.12),
                                      ),
                                    ),
                                    child: ListTile(
                                      leading: PlayerAvatar(
                                        name: name,
                                        size: 42,
                                        borderColor: s.primary,
                                        onTap: () => PlayerAvatarService
                                            .showAvatarPickerDialog(
                                          context,
                                          playerName: name,
                                          primaryColor: s.primary,
                                          surfaceColor: s.surface,
                                          onUpdated: () => setState(() {}),
                                        ),
                                      ),
                                      title: Text(
                                        name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                        ),
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          color: Colors.white54,
                                        ),
                                        onPressed: () => _removePlayer(index),
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                  if (widget.limitOptions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      widget.limitLabel ?? 'LIMITE',
                      style: TextStyle(
                        color: s.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final option in widget.limitOptions)
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                FiestaFeedback.vibrateLight();
                                setState(() => _selectedLimit = option);
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _selectedLimit == option
                                      ? s.primary
                                      : s.surface.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _selectedLimit == option
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.14),
                                    width: _selectedLimit == option ? 1.8 : 1,
                                  ),
                                ),
                                child: Text(
                                  option == null ? '∞' : '$option',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _selectedLimit == option
                                        ? Colors.black
                                        : Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: option == null ? 18 : 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  _SelectButton3D(
                    label: widget.startButtonLabel,
                    color: s.primary,
                    textColor: Colors.black,
                    onTap: _startGame,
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

class _SelectButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _SelectButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_SelectButton3D> createState() => _SelectButton3DState();
}

class _SelectButton3DState extends State<_SelectButton3D> {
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
        height: 56,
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