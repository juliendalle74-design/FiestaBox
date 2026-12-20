import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class TribunalScreen extends StatefulWidget {
  const TribunalScreen({super.key});

  @override
  State<TribunalScreen> createState() => _TribunalScreenState();
}

class _TribunalScreenState extends State<TribunalScreen> {
  final Random _rand = Random();
  Timer? _timer;

  int _secondsLeft = 20;
  bool _timerRunning = false;
  String? _verdict; // 'COUPABLE' ou 'INNOCENT'
  int _index = 0;

  final List<String> _accusations = [
    'A déjà stalké son ex sur les réseaux à 3h du matin.',
    'Ment souvent quand il/elle dit « J’arrive dans 5 minutes ».',
    'A déjà fait semblant de recevoir un appel pour éviter quelqu’un.',
    'A déjà gardé une veste ou un truc emprunté sans jamais le rendre.',
    'A déjà envoyé un message à la mauvaise personne en parlant d’elle.',
    'Regarde encore son téléphone en douce aux toilettes.',
    'A déjà annulé une sortie au dernier moment pour rester sous la couette.',
    'A déjà mangé le reste de quelqu’un d’autre dans le frigo.',
    'Serait capable d’oublier son propre anniversaire.',
    'A déjà ri à une blague qu’il/elle n’a pas comprise.',
    'Tient le moins bien l’alcool de tout le groupe.',
    'Est le/la plus mauvais(e) perdant(e) de la soirée.',
  ];

  @override
  void initState() {
    super.initState();
    _accusations.shuffle(_rand);
  }

  void _startDefenseTimer() {
    _timer?.cancel();
    setState(() {
      _secondsLeft = 20;
      _timerRunning = true;
      _verdict = null;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() {
          _secondsLeft = 0;
          _timerRunning = false;
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _setVerdict(String verdict) {
    _timer?.cancel();
    setState(() {
      _timerRunning = false;
      _verdict = verdict;
    });
  }

  void _nextCase() {
    _timer?.cancel();
    setState(() {
      _index = (_index + 1) % _accusations.length;
      _secondsLeft = 20;
      _timerRunning = false;
      _verdict = null;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accusation = _accusations[_index];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text('Le Tribunal',
            style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text('⚖️', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 12),
              Text(
                'CHEF D’ACCUSATION',
                style: TextStyle(
                  color: const Color(0xFFFACC15).withValues(alpha: 0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      accusation,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Désignez l’accusé(e) ! Il/elle a 20s pour se défendre.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Chrono de plaidoirie
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: _timerRunning
                          ? const Color(0xFFEF4444)
                          : const Color(0xFFFACC15),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _timerRunning ? null : _startDefenseTimer,
                  icon: const Icon(Icons.timer_rounded),
                  label: Text(
                    _timerRunning
                        ? 'PLAIDOIRIE : $_secondsLeft s'
                        : 'LANCER LE CHRONO (20s)',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const Spacer(),
              // Verdict
              if (_verdict == null) ...[
                const Text(
                  'VERDICT DU JURY',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 58,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => _setVerdict('COUPABLE'),
                          child: const Text(
                            'COUPABLE',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 58,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => _setVerdict('INNOCENT'),
                          child: const Text(
                            'INNOCENT',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _verdict == 'COUPABLE'
                        ? const Color(0xFFDC2626).withValues(alpha: 0.25)
                        : const Color(0xFF16A34A).withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _verdict == 'COUPABLE'
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF16A34A),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _verdict!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _verdict == 'COUPABLE'
                            ? 'L’accusé(e) boit 4 gorgées !'
                            : 'Tout le jury boit 2 gorgées pour fausse accusation !',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFACC15),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _nextCase,
                    child: const Text(
                      'AFFAIRE SUIVANTE',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}