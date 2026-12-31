import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CampusGradeMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult;
  final ValueChanged<int>? onGrade;

  const CampusGradeMiniGame({
    super.key,
    required this.onResult,
    this.onGrade,
  });

  @override
  State<CampusGradeMiniGame> createState() => _CampusGradeMiniGameState();
}

class _CampusGradeMiniGameState extends State<CampusGradeMiniGame> {
  final _rng = Random();
  bool _revealed = false;
  int _grade = 0;

  void _revealGrade() {
    if (_revealed) return;
    HapticFeedback.heavyImpact();
    final note = 1 + _rng.nextInt(5); // 1 à 5 gorgées

    setState(() {
      _revealed = true;
      _grade = note;
    });

    widget.onGrade?.call(note);

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) widget.onResult(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _revealGrade,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _revealed ? 'COPIE CORRIGÉE !' : 'INTERRO SURPRISE !',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _revealed
                  ? const Color(0xFF7DD3FC)
                  : const Color(0xFF38BDF8),
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
              shadows: const [
                Shadow(color: Colors.black, blurRadius: 16, offset: Offset(0, 3)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AnimatedScale(
            scale: _revealed ? 1.15 : 1.0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: _revealed
                ? Text(
                    '$_grade / 5',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 82,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      shadows: [
                        Shadow(color: Color(0xFF38BDF8), blurRadius: 24),
                        Shadow(color: Colors.black, blurRadius: 14, offset: Offset(0, 4)),
                      ],
                    ),
                  )
                : const Text(
                    '🎓',
                    style: TextStyle(fontSize: 150),
                  ),
          ),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              _revealed
                  ? 'Enjeu de la manche : $_grade gorgée(s) !'
                  : 'Appuie pour découvrir ta note sur 5',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}