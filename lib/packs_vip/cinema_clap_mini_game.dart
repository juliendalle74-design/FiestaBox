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
  bool _flash = false;
  String? _selectedStyle;

  void _clap() {
    if (_clapped) return;
    HapticFeedback.heavyImpact();

    setState(() {
      _clapped = true;
      _flash = true;
      _selectedStyle = _styles[_rng.nextInt(_styles.length)];
    });

    Future.delayed(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _flash = false);
    });

    Future.delayed(const Duration(milliseconds: 1300), () {
      if (mounted) widget.onResult(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _clap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _clapped ? 'ACTION !' : 'MOTEUR... ÇA TOURNE !',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _clapped
                      ? const Color(0xFFFDA4AF)
                      : const Color(0xFFF43F5E),
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  shadows: const [
                    Shadow(color: Colors.black, blurRadius: 16, offset: Offset(0, 3)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AnimatedScale(
                scale: _clapped ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: AnimatedRotation(
                  turns: _clapped ? 0.0 : -0.06,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  child: const Text('🎬', style: TextStyle(fontSize: 150)),
                ),
              ),
              const SizedBox(height: 28),
              if (_clapped && _selectedStyle != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFF43F5E),
                      width: 1.8,
                    ),
                  ),
                  child: Text(
                    _selectedStyle!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24),
                ),
                child: Text(
                  _clapped
                      ? 'Silence sur le plateau... place au mime !'
                      : 'Tape sur le clap pour découvrir ta contrainte',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _flash ? 0.55 : 0.0,
              duration: const Duration(milliseconds: 120),
              child: Container(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}