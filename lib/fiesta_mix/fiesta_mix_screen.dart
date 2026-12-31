import 'package:material_ui/material_ui.dart';
import '../fiesta_feedback.dart';
import '../game_end_screen.dart';
import '../season_theme.dart';
import '../select_players_screen.dart';
import 'fiesta_mix_manager.dart';

Future<bool> confirmDoubleQuit(
  BuildContext context, {
  required Color surfaceColor,
  required Color accentColor,
  required String title,
  required String firstMessage,
}) async {
  final firstConfirm = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
      content: Text(
        firstMessage,
        style: const TextStyle(color: Colors.white70, height: 1.4),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Continuer', style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: Colors.black,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text(
            'Oui, arrêter',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
  if (firstConfirm != true || !context.mounted) return false;

  final secondConfirm = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text(
        'Confirmation finale',
        style: TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.w900),
      ),
      content: const Text(
        'Dernière vérification : la session sera fermée et le cumul en cours sera perdu si tu quittes maintenant.',
        style: TextStyle(color: Colors.white70, height: 1.4),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF2A75),
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text(
            'Quitter définitivement',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
  return secondConfirm == true;
}

class FiestaMixScreen extends StatefulWidget {
  final SeasonConfig season;
  final List<dynamic> allGames;
  final bool isPremium;
  final VoidCallback? onRequirePremium;

  const FiestaMixScreen({
    super.key,
    required this.season,
    required this.allGames,
    this.isPremium = false,
    this.onRequirePremium,
  });

  @override
  State<FiestaMixScreen> createState() => _FiestaMixScreenState();
}

class _FiestaMixScreenState extends State<FiestaMixScreen> {
  static const Map<String, String> _defaultRules = {
    'action_verite': 'Choisis Action ou Vérité : réussis pour distribuer, refuse pour boire.',
    'tu_preferes': 'Votez en groupe : la minorité boit les gorgées indiquées.',
    'chrono': '3 réponses valides en 5 secondes pour distribuer, sinon tu bois.',
    'undercover': 'Débattez et votez pour éliminer les imposteurs sans révéler ton mot.',
    'defi_ou_lautre': 'Accepte le défi visible ou tente l’autre (mystère) pour l’enjeu.',
    'tremie': '1-2 = Trémie, 3 = fait boire la Trémie, doubles = distribue & rejoue.',
    'bizkit': '7 = Bizkit, 9 = gauche, 11 = droite, 1-2 = Bizkitman, doubles = distribue.',
    'pyramide': '4 tours de distribution puis révèle la pyramide de bas en haut.',
    'quitte_ou_double': 'Réussis pour quitter et encaisser, ou double la cagnotte.',
    'autoroute': 'Devine plus haut ou plus bas sur 7 cartes pour distribuer.',
    'cercle_maudit': 'Lance ton jeton sur le cercle et applique l’effet de la carte touchée.',
    'dealer': 'Le joueur devine la carte en 2 essais ; sinon le Dealer garde sa couronne.',
    'paroles': 'Complète les paroles avant la coupure pour distribuer.',
    'blind_test': 'Trouve le titre ou l’artiste avant la fin de l’extrait.',
    'bombe': 'Réponds au thème et passe le téléphone avant l’explosion.',
    'roulette': 'Tourne la roue et applique l’effet de la case.',
    'tribunal': 'L’accusé plaide 20s ; le jury vote Coupable ou Innocent.',
    'kinito': 'Bluffe sur ton score de dés (21 = Kinito) ; le perdant boit et relance.',
  };

  final FiestaMixManager _mix = FiestaMixManager.instance;
  FiestaMixMode _selectedMode = FiestaMixMode.fiveMinutes;
  bool _sessionStarted = false;
  bool _isGameRunning = false;
  bool _isTransitioningToNext = false;
  bool _isCheckingMixQuota = false;
  Duration _remainingFreeCooldown = Duration.zero;
  Map<String, int>? _frozenFinalSips;

  @override
  void initState() {
    super.initState();
    _refreshCooldown();
  }

  Future<void> _refreshCooldown() async {
    if (widget.isPremium) {
      if (mounted) setState(() => _remainingFreeCooldown = Duration.zero);
      return;
    }
    final rem = await FiestaMixManager.timeUntilNextFreeMix();
    if (mounted) setState(() => _remainingFreeCooldown = rem);
  }

  @override
  void dispose() {
    if (!_isGameRunning && !_mix.isCompleted) {
      _mix.stopSession();
    }
    super.dispose();
  }

  Future<bool> _canStartMix() async {
    if (_isCheckingMixQuota) return false;
    setState(() => _isCheckingMixQuota = true);

    try {
      final canPlay = await FiestaMixManager.canStartFreeMix(
        isPremium: widget.isPremium,
      );
      await _refreshCooldown();
      if (!canPlay) {
        final formatted = FiestaMixManager.formatRemainingDuration(
          _remainingFreeCooldown,
        );
        if (!mounted) return false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Essai gratuit déjà utilisé ! Libération dans $formatted. Passe VIP pour jouer en illimité 👑',
            ),
            backgroundColor: widget.season.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        widget.onRequirePremium?.call();
        return false;
      }
      return true;
    } finally {
      if (mounted) setState(() => _isCheckingMixQuota = false);
    }
  }

  Future<void> _handleReplayMix() async {
    final allowed = await _canStartMix();
    if (!allowed || !mounted) return;
    setState(() {
      _sessionStarted = false;
      _frozenFinalSips = null;
    });
    _openPlayerSetup();
  }

  void _openPlayerSetup() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectPlayersScreen(
          title: '🎲 Joueurs Fiesta Mix',
          startButtonLabel: 'LANCER LE MIX 🎲',
          onStart: (players, _) async {
            final allowed = await _canStartMix();
            if (!allowed || !context.mounted) return;

            _frozenFinalSips = null;
            _mix.startSession(
              players: players,
              games: widget.allGames
                  .whereType()
                  .map((g) => Map<String, dynamic>.from(g))
                  .toList(),
              mode: _selectedMode,
            );
            if (_mix.queue.isEmpty) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Aucun jeu disponible pour le Mix.')),
              );
              return;
            }

            if (!widget.isPremium) {
              await FiestaMixManager.markFreeMixUsed();
              await _refreshCooldown();
            }

            if (!context.mounted) return;
            Navigator.pop(context); // Ferme SelectPlayersScreen
            setState(() => _sessionStarted = true);
            await _launchCurrentGame();
          },
        ),
      ),
    );
  }

  Future<void> _launchCurrentGame() async {
    final game = _mix.currentGame;
    if (game == null || _mix.isCompleted || _isGameRunning) return;

    setState(() => _isGameRunning = true);
    FiestaFeedback.vibrateMedium();

    _mix.startTimerForCurrentGame(
      onExpired: () {
        if (!mounted) return;
        FiestaFeedback.vibrateError();
        _mix.finishCurrentGame(context);
      },
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => game['screen'] as Widget,
      ),
    );

    _mix.cancelTimer();
    if (!mounted) return;
    setState(() {
      _isGameRunning = false;
      if (_mix.isCompleted && _frozenFinalSips == null) {
        _frozenFinalSips = Map<String, int>.from(_mix.summarySips);
      }
    });
  }

  Future<void> _nextGame() async {
    if (_isGameRunning || _isTransitioningToNext) return;
    setState(() => _isTransitioningToNext = true);

    await Future.delayed(const Duration(milliseconds: 0));
    if (!mounted) return;

    final hasNext = _mix.advanceToNext();
    setState(() => _isTransitioningToNext = false);

    if (hasNext) {
      await _launchCurrentGame();
    }
  }

  void _quitMix() {
    _mix.stopSession();
    Navigator.pop(context);
  }

  Future<void> _confirmAndQuitMix() async {
    final ok = await confirmDoubleQuit(
      context,
      surfaceColor: widget.season.surface,
      accentColor: widget.season.primary,
      title: 'Arrêter le Mode Aléatoire ?',
      firstMessage: 'Tu vas quitter la session Fiesta Mix en cours.',
    );
    if (!ok || !mounted) return;
    _quitMix();
  }

  String? _resolveGameAsset(Map<dynamic, dynamic> game) {
    for (final key in const ['image', 'asset', 'banner', 'imageAsset']) {
      final val = game[key];
      if (val is String && val.trim().isNotEmpty) {
        return val.trim();
      }
    }
    return null;
  }

  String _resolveGameRule(Map<dynamic, dynamic> game) {
    for (final key in const ['rule', 'rules', 'howToPlay']) {
      final val = game[key];
      if (val is String && val.trim().isNotEmpty) {
        return val.trim();
      }
    }
    final key = (game['key'] ?? game['gameKey'] ?? '').toString().toLowerCase();
    if (_defaultRules.containsKey(key)) {
      return _defaultRules[key]!;
    }
    final title = (game['title'] ?? '').toString().toLowerCase();
    for (final entry in _defaultRules.entries) {
      if (title.contains(entry.key.replaceAll('_', ' '))) {
        return entry.value;
      }
    }
    return 'Joue ton tour et applique les gorgées en jeu.';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.season;

    if (_sessionStarted && _mix.isCompleted) {
      _frozenFinalSips ??= Map<String, int>.from(_mix.summarySips);
      return GameEndScreen(
        gameTitle: '🎲 Fiesta Mix (${_mix.gamesCompleted}/${_mix.queue.length} jeux)',
        gameKey: 'fiesta_mix',
        sipsTracker: Map<String, int>.from(_frozenFinalSips!),
        season: s,
        isMixFinalSummary: true,
        onReplay: _handleReplayMix,
      );
    }

    return Scaffold(
      backgroundColor: s.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          '🎲 Mode Aléatoire',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          if (_sessionStarted)
            IconButton(
              tooltip: 'Quitter le Mode Aléatoire',
              onPressed: _isTransitioningToNext ? null : _confirmAndQuitMix,
              icon: const Icon(Icons.close_rounded),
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
                    s.backgroundBottom.withValues(alpha: 0.94),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: _sessionStarted ? _buildTransitionView(s) : _buildSetupView(s),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupView(SeasonConfig s) {
    final bool hasCooldown =
        !widget.isPremium && _remainingFreeCooldown > Duration.zero;
    final String formattedCooldown =
        FiestaMixManager.formatRemainingDuration(_remainingFreeCooldown);

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enchaîne les ${widget.allGames.length} jeux !',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Les jeux payants sont aussi inclus en aperçu gratuit pendant la session.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 14,
            ),
          ),
          if (hasCooldown) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFFFB800).withValues(alpha: 0.24),
                    const Color(0xFFFF2A75).withValues(alpha: 0.16),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFFFB800),
                  width: 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFB800).withValues(alpha: 0.25),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text('⏳', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ESSAI GRATUIT UTILISÉ',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Libération dans $formattedCooldown',
                          style: const TextStyle(
                            color: Color(0xFFFFB800),
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onRequirePremium != null)
                    TextButton(
                      onPressed: widget.onRequirePremium,
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFFACC15),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'VIP',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          const Text(
            'RYTHME DE LA SOIRÉE',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          _ModeCard(
            season: s,
            icon: '⏱️',
            title: '5 min par jeu',
            desc: 'Le jeu s’arrête automatiquement après 5 minutes et passe au suivant.',
            selected: _selectedMode == FiestaMixMode.fiveMinutes,
            onTap: () => setState(() => _selectedMode = FiestaMixMode.fiveMinutes),
          ),
          const SizedBox(height: 12),
          _ModeCard(
            season: s,
            icon: '🔄',
            title: '1 tour par joueur',
            desc: 'Chaque joueur joue une manche puis on enchaîne avec le jeu suivant.',
            selected: _selectedMode == FiestaMixMode.oneRoundPerPlayer,
            onTap: () => setState(() => _selectedMode = FiestaMixMode.oneRoundPerPlayer),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: hasCooldown ? const Color(0xFFFACC15) : s.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: _isCheckingMixQuota
                  ? null
                  : (hasCooldown ? () => widget.onRequirePremium?.call() : _openPlayerSetup),
              child: Text(
                hasCooldown ? 'PASSER VIP POUR REJOUER 👑' : 'CHOISIR LES JOUEURS',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransitionView(SeasonConfig s) {
    final current = _mix.currentGame;
    final totalGames = _mix.queue.length;
    final completedGames = _mix.gamesCompleted.clamp(0, totalGames);
    final nextIndex = (_mix.currentIndex + 1).clamp(0, totalGames - 1);
    final next = _mix.queue[nextIndex];
    final isProGame = current?['isPro'] == true;
    final nextAsset = _resolveGameAsset(next);
    final nextIcon = (next['icon'] as String?) ?? '🎲';
    final nextRule = _resolveGameRule(next);

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: s.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: s.primary.withValues(alpha: 0.55)),
            ),
            child: Text(
              'JEU $completedGames / $totalGames TERMINÉ',
              style: TextStyle(
                color: s.primary,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            current?['title'] ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (isProGame && widget.onRequirePremium != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: widget.onRequirePremium,
              icon: const Icon(
                Icons.workspace_premium_rounded,
                color: Color(0xFFFACC15),
                size: 18,
              ),
              label: const Text(
                'Tu as aimé ? Débloquer ce jeu en illimité',
                style: TextStyle(
                  color: Color(0xFFFACC15),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'PROCHAIN JEU TIRÉ AU SORT',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                      shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (nextAsset != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        nextAsset,
                        width: 176,
                        height: 176,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Text(
                          nextIcon,
                          style: const TextStyle(fontSize: 74),
                        ),
                      ),
                    )
                  else
                    Text(
                      nextIcon,
                      style: const TextStyle(fontSize: 74),
                    ),
                  const SizedBox(height: 18),
                  Text(
                    next['title'] ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black, blurRadius: 12)],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    next['subtitle'] ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      shadows: const [Shadow(color: Colors.black, blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '📜 $nextRule',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFFFACC15).withValues(alpha: 0.95),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                      shadows: const [Shadow(color: Colors.black, blurRadius: 8)],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: s.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: (_isGameRunning || _isTransitioningToNext) ? null : _nextGame,
              child: Text(
                _isTransitioningToNext
                    ? 'PRÉPARATION DU JEU...'
                    : 'LANCER LE JEU SUIVANT 🚀',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: _isTransitioningToNext ? null : _confirmAndQuitMix,
            child: const Text(
              'Arrêter le Mode Aléatoire',
              style: TextStyle(color: Colors.white60),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final SeasonConfig season;
  final String icon;
  final String title;
  final String desc;
  final bool selected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.season,
    required this.icon,
    required this.title,
    required this.desc,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? season.primary.withValues(alpha: 0.2)
              : season.surface.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? season.primary
                : Colors.white.withValues(alpha: 0.12),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    desc,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? season.primary : Colors.white30,
            ),
          ],
        ),
      ),
    );
  }
}