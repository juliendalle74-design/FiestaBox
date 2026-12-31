import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CampusGradeMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult;
  const CampusGradeMiniGame({super.key, required this.onResult});

  @override
  State<CampusGradeMiniGame> createState() => _CampusGradeMiniGameState();
}

class _CampusGradeMiniGameState extends State<CampusGradeMiniGame> {
  final _rng = Random();
  bool _revealed = false;
  int _grade = 0;

  void _revealGrade() {
    if (_revealed) return;
    HapticFeedback.mediumImpact();
    final note = 8 + _rng.nextInt(13); // 8 à 20
    setState(() {
      _revealed = true;
      _grade = note;
    });
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) widget.onResult(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _revealGrade,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0A1A2E),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF38BDF8).withValues(alpha: 0.7),
            width: 1.8,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _revealed ? '📝 $_grade / 20' : '🎓 INTERRO SURPRISE',
              style: TextStyle(
                color: _revealed ? const Color(0xFF7DD3FC) : Colors.white,
                fontSize: _revealed ? 34 : 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _revealed
                  ? (_grade >= 15
                      ? 'Mention Très Bien ! Place au Vrai / Faux.'
                      : 'Rattrapage imminent ! Concentre-toi.')
                  : 'Appuie pour découvrir la note de ta copie.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}