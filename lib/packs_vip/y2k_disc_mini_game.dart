import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Y2KDiscMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult;
  const Y2KDiscMiniGame({super.key, required this.onResult});

  @override
  State<Y2KDiscMiniGame> createState() => _Y2KDiscMiniGameState();
}

class _Y2KDiscMiniGameState extends State<Y2KDiscMiniGame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  bool _stopped = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  void _stopDisc() {
    if (_stopped) return;
    HapticFeedback.heavyImpact();
    _spinController.stop();
    setState(() => _stopped = true);

    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) widget.onResult(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _stopDisc,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _stopped ? '💿 PISTE CHARGÉE !' : 'TAPE POUR ARRÊTER LE CD !',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _stopped
                  ? const Color(0xFF67E8F9)
                  : const Color(0xFFF472B6),
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.3,
              shadows: const [
                Shadow(color: Colors.black, blurRadius: 16, offset: Offset(0, 3)),
              ],
            ),
          ),
          const SizedBox(height: 28),
          AnimatedScale(
            scale: _stopped ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: RotationTransition(
              turns: _spinController,
              child: const Text(
                '💿',
                style: TextStyle(fontSize: 185),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              _stopped
                  ? 'Prêt ? Le chrono va démarrer...'
                  : 'Prépare-toi à répondre avant la fin du temps !',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}