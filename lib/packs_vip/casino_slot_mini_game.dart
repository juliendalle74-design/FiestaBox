import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CasinoSlotMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult;
  final VoidCallback? onJackpot;

  const CasinoSlotMiniGame({
    super.key,
    required this.onResult,
    this.onJackpot,
  });

  @override
  State<CasinoSlotMiniGame> createState() => _CasinoSlotMiniGameState();
}

class _CasinoSlotMiniGameState extends State<CasinoSlotMiniGame> {
  final _rng = Random();

  static const String _machineAsset = 'assets/images/packs/machine_slot_768x1024.png';
  static const List<String> _symbolAssets = [
    'assets/images/packs/slot_7.png',
    'assets/images/packs/slot_diamond.png',
    'assets/images/packs/slot_cherry.png',
    'assets/images/packs/slot_lemon.png',
    'assets/images/packs/slot_bar.png',
  ];

  late final List<ScrollController> _controllers;
  final List<int> _targetSymbols = [0, 1, 2];

  static const int _virtualItemCount = 200;
  static const int _startIndex = 30;

  bool _spinning = false;
  bool _done = false;
  String _status = '🎰 LANCE LA MACHINE !';

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (_) => ScrollController());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _spin(double itemHeight) {
    if (_spinning || _done) return;
    HapticFeedback.mediumImpact();

    // Probabilités équilibrées : 15% JACKPOT, 55% PAIRE, 30% PERDU
    final roll = _rng.nextDouble();
    final List<int> results;
    if (roll < 0.15) {
      final s = _rng.nextInt(_symbolAssets.length);
      results = [s, s, s];
    } else if (roll < 0.70) {
      final pairSym = _rng.nextInt(_symbolAssets.length);
      int otherSym;
      do {
        otherSym = _rng.nextInt(_symbolAssets.length);
      } while (otherSym == pairSym);
      results = [pairSym, pairSym, otherSym]..shuffle(_rng);
    } else {
      final pool = List<int>.generate(_symbolAssets.length, (i) => i)..shuffle(_rng);
      results = pool.take(3).toList();
    }

    // Suspens sur le 3e rouleau si les 2 premiers sont identiques (ou 25% du temps au hasard)
    final bool hasSuspense =
        (results[0] == results[1]) || (_rng.nextDouble() < 0.25);

    setState(() {
      _spinning = true;
      _status = 'Les jeux sont faits...';
    });

    // Chaque rouleau s'arrête l'un après l'autre, sans rebond
    for (int i = 0; i < 3; i++) {
      final controller = _controllers[i];
      if (!controller.hasClients) continue;

      final currentOffset = controller.offset;
      final currentIndex = (currentOffset / itemHeight).round();

      int extraSpins = 18 + (i * 9);
      if (i == 2 && hasSuspense) {
        extraSpins += 12 + _rng.nextInt(6);
      }
      int nextIndex = currentIndex + extraSpins;

      // Ajuste pour que le symbole du MILIEU (index + 1 + i*2) corresponde exactement au résultat
      final desiredMiddleSymbol = results[i];
      final currentMiddleSymbol = (nextIndex + 1 + i * 2) % _symbolAssets.length;
      final diff = (desiredMiddleSymbol - currentMiddleSymbol + _symbolAssets.length) % _symbolAssets.length;
      nextIndex += diff;

      // Sécurité si on approche de la fin de la liste virtuelle
      if (nextIndex > _virtualItemCount - 15) {
        nextIndex = _startIndex + diff;
        controller.jumpTo(0);
      }

      final targetOffset = nextIndex * itemHeight;

      // Arrêt net (easeOutCubic) ou ralentissement long de suspens (easeOutExpo)
      final int durationMs;
      final Curve stopCurve;
      if (i == 2 && hasSuspense) {
        durationMs = 3100 + _rng.nextInt(600);
        stopCurve = Curves.easeOutExpo;
      } else {
        durationMs = 1150 + (i * 550) + _rng.nextInt(150);
        stopCurve = Curves.easeOutCubic;
      }

      controller
          .animateTo(
            targetOffset,
            duration: Duration(milliseconds: durationMs),
            curve: stopCurve,
          )
          .then((_) {
        if (!mounted) return;
        HapticFeedback.lightImpact();

        if (i == 2) {
          final isJackpot = results[0] == results[1] && results[1] == results[2];
          final isPair = results[0] == results[1] ||
              results[1] == results[2] ||
              results[0] == results[2];
          final isWin = isJackpot || isPair;

          HapticFeedback.heavyImpact();
          setState(() {
            _spinning = false;
            _done = true;
            _targetSymbols
              ..clear()
              ..addAll(results);
            if (isJackpot) {
              _status = '💰 JACKPOT ×2 ! Place au Bluff !';
            } else if (isPair) {
              _status = '🃏 PAIRE ! Place au Bluff !';
            } else {
              _status = '💥 PERDU ! Tu bois direct !';
            }
          });

          if (isJackpot) {
            widget.onJackpot?.call();
          }

          Future.delayed(const Duration(milliseconds: 1200), () {
            if (mounted) widget.onResult(isWin);
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _status,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFFCD34D),
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
            shadows: [
              Shadow(color: Colors.black, blurRadius: 12, offset: Offset(0, 2)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 768 / 1024,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;

                  final reelTop = h * 0.235;
                  final reelHeight = h * 0.455;
                  final reelLeft = w * 0.132;
                  final reelWidth = w * 0.736;
                  final itemHeight = reelHeight / 3.0;

                  return GestureDetector(
                    onTap: () => _spin(itemHeight),
                    behavior: HitTestBehavior.opaque,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          _machineAsset,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(
                              Icons.casino_rounded,
                              size: 96,
                              color: Color(0xFFF59E0B),
                            ),
                          ),
                        ),
                        Positioned(
                          top: reelTop,
                          left: reelLeft,
                          width: reelWidth,
                          height: reelHeight,
                          child: Row(
                            children: List.generate(3, (reelIndex) {
                              return Expanded(
                                child: Container(
                                  margin: EdgeInsets.symmetric(horizontal: w * 0.008),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Stack(
                                      children: [
                                        IgnorePointer(
                                          child: ListView.builder(
                                            controller: _controllers[reelIndex],
                                            physics: const NeverScrollableScrollPhysics(),
                                            itemExtent: itemHeight,
                                            itemCount: _virtualItemCount,
                                            itemBuilder: (context, idx) {
                                              final symIndex = (idx + reelIndex * 2) % _symbolAssets.length;
                                              return Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: w * 0.012,
                                                  vertical: h * 0.004,
                                                ),
                                                child: Image.asset(
                                                  _symbolAssets[symIndex],
                                                  fit: BoxFit.contain,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    Colors.black.withValues(alpha: 0.45),
                                                    Colors.transparent,
                                                    Colors.transparent,
                                                    Colors.black.withValues(alpha: 0.45),
                                                  ],
                                                  stops: const [0.0, 0.22, 0.78, 1.0],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        Positioned(
                          top: reelTop + (reelHeight / 2) - 1,
                          left: reelLeft,
                          width: reelWidth,
                          height: 2,
                          child: IgnorePointer(
                            child: Container(
                              color: Colors.black.withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24),
          ),
          child: Text(
            _done
                ? 'Prépare ta meilleure poker face...'
                : 'Appuie sur la machine pour lancer les rouleaux !',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}