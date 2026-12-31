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
  late final AnimationController _ctrl;
  bool _stopped = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _stopDisc() {
    if (_stopped) return;
    HapticFeedback.heavyImpact();
    _ctrl.stop();
    setState(() => _stopped = true);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) widget.onResult(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _stopDisc,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A0B24),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFEC4899).withValues(alpha: 0.7),
            width: 1.8,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RotationTransition(
              turns: _ctrl,
              child: const Text('💿', style: TextStyle(fontSize: 80)),
            ),
            const SizedBox(height: 14),
            Text(
              _stopped ? '🎶 PISTE CHARGÉE !' : 'TAPE POUR ARRÊTER LE CD !',
              style: const TextStyle(
                color: Color(0xFFF9A8D4),
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _stopped
                  ? 'Le chrono nostalgie va démarrer...'
                  : 'Prépare-toi à répondre avant la fin du temps !',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}