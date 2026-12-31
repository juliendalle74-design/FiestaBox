import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CasinoSlotMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult;
  const CasinoSlotMiniGame({super.key, required this.onResult});

  @override
  State<CasinoSlotMiniGame> createState() => _CasinoSlotMiniGameState();
}

class _CasinoSlotMiniGameState extends State<CasinoSlotMiniGame> {
  final _rng = Random();
  static const _symbols = ['🍒', '💎', '7️⃣', '🍋', '🃏'];
  List<String> _reels = ['7️⃣', '💎', '🍒'];
  bool _spinning = false;
  bool _done = false;
  Timer? _spinTimer;
  String _status = '🎰 LANCE LA MACHINE !';

  @override
  void dispose() {
    _spinTimer?.cancel();
    super.dispose();
  }

  void _spin() {
    if (_spinning || _done) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _spinning = true;
      _status = 'Les jeux sont faits...';
    });

    int ticks = 0;
    _spinTimer = Timer.periodic(const Duration(milliseconds: 90), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _reels = List.generate(3, (_) => _symbols[_rng.nextInt(_symbols.length)]);
      });
      ticks++;
      if (ticks >= 12) {
        t.cancel();
        final isJackpot = _reels[0] == _reels[1] && _reels[1] == _reels[2];
        HapticFeedback.heavyImpact();
        setState(() {
          _spinning = false;
          _done = true;
          _status = isJackpot ? '💰 JACKPOT ! Place au bluff !' : '🃏 Faites vos jeux !';
        });
        Future.delayed(const Duration(milliseconds: 1100), () {
          if (mounted) widget.onResult(true);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _spin,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1F0A0A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.7),
            width: 1.8,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFCD34D),
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _reels.map((sym) {
                return Container(
                  width: 74,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
                  ),
                  child: Text(sym, style: const TextStyle(fontSize: 38)),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text(
              _done
                  ? 'Prépare ta meilleure poker face...'
                  : 'Appuie pour lancer les 3 rouleaux.',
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