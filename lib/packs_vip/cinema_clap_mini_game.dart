import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CinemaClapMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult;
  const CinemaClapMiniGame({super.key, required this.onResult});

  @override
  State<CinemaClapMiniGame> createState() => _CinemaClapMiniGameState();
}

class _CinemaClapMiniGameState extends State<CinemaClapMiniGame> {
  final _rng = Random();
  static const _styles = [
    '🎬 AU RALENTI !',
    '🎭 VERSION DRAMATIQUE !',
    '🤫 SANS BOUGER LES PIEDS !',
    '🤣 VERSION COMÉDIE !',
    '🕺 EN DANSANT !',
    '🎥 PLAN SERRÉ (VISAGE) !',
  ];

  bool _clapped = false;
  String? _selectedStyle;

  void _clap() {
    if (_clapped) return;
    HapticFeedback.heavyImpact();
    setState(() {
      _clapped = true;
      _selectedStyle = _styles[_rng.nextInt(_styles.length)];
    });
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) widget.onResult(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _clap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A0D12),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFF43F5E).withValues(alpha: 0.7),
            width: 1.8,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedRotation(
              turns: _clapped ? 0.0 : -0.05,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: const Text('🎬', style: TextStyle(fontSize: 72)),
            ),
            const SizedBox(height: 12),
            Text(
              _clapped ? (_selectedStyle ?? 'ACTION !') : 'TAPE POUR CLAQUER !',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _clapped ? const Color(0xFFFDA4AF) : Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _clapped
                  ? 'Silence sur le plateau... place au mime !'
                  : 'Découvre la contrainte de ton mime avant de jouer.',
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