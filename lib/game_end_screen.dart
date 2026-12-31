import 'package:material_ui/material_ui.dart';
import 'fiesta_mix/fiesta_mix_manager.dart';
import 'game_stats_service.dart';
import 'player_avatar.dart';
import 'season_theme.dart';

class GameEndScreen extends StatefulWidget {
  final String gameTitle;
  final String? gameKey;
  final Map<String, int> sipsTracker;
  final SeasonConfig season;
  final VoidCallback onReplay;
  final bool isMixFinalSummary;

  const GameEndScreen({
    super.key,
    required this.gameTitle,
    this.gameKey,
    required this.sipsTracker,
    required this.season,
    required this.onReplay,
    this.isMixFinalSummary = false,
  });

  @override
  State<GameEndScreen> createState() => _GameEndScreenState();
}

class _GameEndScreenState extends State<GameEndScreen> {
  int _userRating = 0;
  bool _mixCommitted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _commitMixSipsOnce();
    });
  }

  String get _resolvedGameKey {
    if (widget.gameKey != null && widget.gameKey!.isNotEmpty) {
      return widget.gameKey!;
    }
    final t = widget.gameTitle.toLowerCase();
    if (t.contains('action')) return 'action_verite';
    if (t.contains('préfères') || t.contains('preferes')) return 'tu_preferes';
    if (t.contains('chrono')) return 'chrono';
    if (t.contains('undercover')) return 'undercover';
    if (t.contains('autre')) return 'defi_ou_lautre';
    if (t.contains('trémie') || t.contains('tremie')) return 'tremie';
    if (t.contains('bizkit')) return 'bizkit';
    if (t.contains('pyramide')) return 'pyramide';
    if (t.contains('quitte')) return 'quitte_ou_double';
    if (t.contains('autoroute')) return 'autoroute';
    if (t.contains('cercle')) return 'cercle_maudit';
    if (t.contains('dealer')) return 'dealer';
    if (t.contains('paroles')) return 'paroles';
    if (t.contains('blind')) return 'blind_test';
    return t.replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }

  /// Convertit un nombre de gorgées en "X culs secs + Y g." (10 gorgées = 1 cul sec)
  String _formatSips(int sips) {
    final int culsSecs = sips ~/ 10;
    final int rest = sips % 10;

    if (culsSecs == 0) {
      return '$sips g.';
    }
    final String csLabel = culsSecs > 1 ? '$culsSecs culs secs' : '1 cul sec';
    if (rest == 0) {
      return csLabel;
    }
    return '$csLabel + $rest g.';
  }

  Future<void> _rateGame(int stars) async {
    if (_userRating == stars) return;
    setState(() => _userRating = stars);
    await GameStatsService.setUserRating(_resolvedGameKey, stars);
  }

  void _commitMixSipsOnce() {
    if (_mixCommitted) return;
    final mix = FiestaMixManager.instance;
    if (mix.isActive && !widget.isMixFinalSummary) {
      _mixCommitted = true;
      mix.recordCurrentGameSips(widget.sipsTracker);
    }
  }

  @override
  Widget build(BuildContext context) {
    final season = widget.season;
    final mix = FiestaMixManager.instance;
    final bool isMixActive = mix.isActive && !widget.isMixFinalSummary;

    final sortedEntries = widget.sipsTracker.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final int minSips = sortedEntries.isNotEmpty ? sortedEntries.last.value : 0;
    final List<String> leastDrinkers = sortedEntries
        .where((e) => e.value == minSips)
        .map((e) => e.key)
        .toList();

    final String culSecNames = leastDrinkers.join(', ');
    final String culSecVerb = leastDrinkers.length > 1 ? 'prennent' : 'prend';

    return Scaffold(
      backgroundColor: season.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              season.backgroundAsset,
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
                    Colors.black.withValues(alpha: 0.35),
                    season.backgroundBottom.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                children: [
                  const Text('🏆', style: TextStyle(fontSize: 54)),
                  const SizedBox(height: 4),
                  Text(
                    widget.isMixFinalSummary
                        ? 'SOIRÉE TERMINÉE !'
                        : 'PARTIE TERMINÉE !',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFFFB800),
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                      shadows: [Shadow(color: Colors.black87, blurRadius: 12)],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.gameTitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (sortedEntries.isNotEmpty)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 5,
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF2A75).withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 5),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF2A75), Color(0xFF9F1239)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.4),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF2A75).withValues(alpha: 0.45),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Text(
                                  widget.isMixFinalSummary
                                      ? '🔥 GAGE FINAL DE LA SOIRÉE 🔥'
                                      : '🔥 GAGE DE FIN DE PARTIE 🔥',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$culSecNames $culSecVerb 1 CUL SEC ! 🍺',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: sortedEntries.length,
                      itemBuilder: (context, index) {
                        final entry = sortedEntries[index];
                        final isFirst = index == 0;
                        final isSecond = index == 1;
                        final isThird = index == 2;
                        final isLast = entry.value == minSips;

                        final Color borderColor = isLast
                            ? const Color(0xFFFF2A75)
                            : isFirst
                                ? const Color(0xFFFFB800)
                                : isSecond
                                    ? const Color(0xFFE2E8F0)
                                    : isThird
                                        ? const Color(0xFFCD7F32)
                                        : Colors.white.withValues(alpha: 0.12);

                        final String medal = isFirst
                            ? '🥇'
                            : isSecond
                                ? '🥈'
                                : isThird
                                    ? '🥉'
                                    : '${index + 1}.';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 11),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 5,
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isLast
                                        ? const Color(0xFFFF2A75).withValues(alpha: 0.4)
                                        : isFirst
                                            ? const Color(0xFFFFB800).withValues(alpha: 0.4)
                                            : Colors.black.withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.only(bottom: 5),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: season.surface.withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: borderColor,
                                    width: isFirst || isLast ? 2 : 1.2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 34,
                                      child: Text(
                                        medal,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: isFirst || isSecond || isThird ? 23 : 16,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    PlayerAvatar(
                                      name: entry.key,
                                      size: 36,
                                      borderColor: borderColor,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.key,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: isFirst ? 18 : 16,
                                              fontWeight: FontWeight.w900,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (isLast)
                                            const Text(
                                              'CUL SEC !',
                                              style: TextStyle(
                                                color: Color(0xFFFF2A75),
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 1,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isLast
                                            ? const Color(0xFFFF2A75).withValues(alpha: 0.2)
                                            : isFirst
                                                ? const Color(0xFFFFB800).withValues(alpha: 0.2)
                                                : season.primary.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isLast
                                              ? const Color(0xFFFF2A75)
                                              : isFirst
                                                  ? const Color(0xFFFFB800)
                                                  : season.primary.withValues(alpha: 0.5),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            _formatSips(entry.value),
                                            style: TextStyle(
                                              color: isLast
                                                  ? const Color(0xFFFF2A75)
                                                  : isFirst
                                                      ? const Color(0xFFFFB800)
                                                      : season.primary,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          if (entry.value >= 10)
                                            Text(
                                              '(${entry.value} 🍺)',
                                              style: TextStyle(
                                                color: Colors.white.withValues(alpha: 0.6),
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (!widget.isMixFinalSummary) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: season.surface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _userRating == 0
                                ? 'Tu as aimé ce jeu ? Note-le !'
                                : 'Merci pour ta note ($_userRating/5) ⭐',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (i) {
                              final star = i + 1;
                              return GestureDetector(
                                onTap: () => _rateGame(star),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Icon(
                                    star <= _userRating
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: const Color(0xFFFACC15),
                                    size: 30,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (widget.isMixFinalSummary) ...[
                    _EndButton3D(
                      label: 'NOUVEAU MIX 🔄',
                      color: season.primary,
                      textColor: Colors.black,
                      onTap: () {
                        mix.stopSession();
                        widget.onReplay();
                      },
                    ),
                    const SizedBox(height: 10),
                    _EndButton3D(
                      label: 'RETOUR À L\'ACCUEIL',
                      color: Colors.white.withValues(alpha: 0.14),
                      textColor: Colors.white,
                      onTap: () {
                        mix.stopSession();
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                    ),
                  ] else if (isMixActive) ...[
                    _EndButton3D(
                      label: 'JEU SUIVANT 🚀',
                      color: season.primary,
                      textColor: Colors.black,
                      onTap: () {
                        _commitMixSipsOnce();
                        mix.finishCurrentGame(context);
                      },
                    ),
                    const SizedBox(height: 10),
                    _EndButton3D(
                      label: 'ARRÊTER LE MIX',
                      color: Colors.white.withValues(alpha: 0.14),
                      textColor: Colors.white,
                      onTap: () {
                        _commitMixSipsOnce();
                        mix.stopSession();
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                    ),
                  ] else ...[
                    _EndButton3D(
                      label: 'REJOUER 🔄',
                      color: season.primary,
                      textColor: Colors.black,
                      onTap: widget.onReplay,
                    ),
                    const SizedBox(height: 10),
                    _EndButton3D(
                      label: 'RETOUR À L\'ACCUEIL',
                      color: Colors.white.withValues(alpha: 0.14),
                      textColor: Colors.white,
                      onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EndButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _EndButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_EndButton3D> createState() => _EndButton3DState();
}

class _EndButton3DState extends State<_EndButton3D> {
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
                  color: widget.color.withValues(alpha: 0.4),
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
                    letterSpacing: 0.6,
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