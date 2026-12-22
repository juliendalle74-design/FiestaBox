import 'dart:io';

/// Liste de tous les scripts de génération du dossier tool/.
/// Chaque entrée : (mot-clé filtre, nom affiché, fichier script)
const List<(String key, String label, String script)> _generators = [
  ('action', 'Action / Vérité', 'tool/generate_action_verite.dart'),
  ('bombe', 'La Bombe', 'tool/generate_bombe.dart'),
  ('chrono', 'Chrono 5s', 'tool/generate_chrono.dart'),
  ('defi', 'Ce défi ou l’autre', 'tool/generate_defi_ou_lautre.dart'),
  ('noblp', 'N’oubliez pas les paroles', 'tool/generate_noblp.dart'),
  ('vip', 'Packs VIP', 'tool/generate_packs_vip.dart'),
  ('quitte', 'Quitte ou Double', 'tool/generate_quitte_ou_double.dart'),
  ('roulette', 'Roulette', 'tool/generate_roulette.dart'),
  ('saisons', 'Saisons JSON', 'tool/generate_saisons_json.dart'),
  ('tribunal', 'Le Tribunal', 'tool/generate_tribunal.dart'),
  ('preferes', 'Tu préfères', 'tool/generate_tu_preferes.dart'),
  ('undercover_defis', 'Undercover (Défis)', 'tool/generate_undercover_defis.dart'),
  ('undercover_paires', 'Undercover (Paires)', 'tool/generate_undercover_paires.dart'),
  ('blind', 'Blind Test', 'tool/gen_blind_test.dart'),
];

Future<void> main(List<String> args) async {
  // Filtres texte éventuels (ex: "roulette undercover")
  final filters = args
      .where((a) => int.tryParse(a) == null)
      .map((a) => a.toLowerCase().trim())
      .where((a) => a.isNotEmpty)
      .toList();

  final selected = filters.isEmpty
      ? _generators
      : _generators
          .where((g) => filters.any((f) => g.$1.contains(f) || g.$3.toLowerCase().contains(f)))
          .toList();

  if (selected.isEmpty) {
    print('❌ Aucun script ne correspond aux filtres : ${filters.join(', ')}');
    print('Filtres disponibles : ${_generators.map((g) => g.$1).join(', ')}');
    return;
  }

  print(
    filters.isEmpty
        ? '🚀 Lancement de TOUS les générateurs (${selected.length} scripts)...\n'
        : '🎯 Lancement filtré (${selected.length} script(s)) : ${filters.join(', ')}\n',
  );

  int ok = 0;
  int skipped = 0;
  int failed = 0;

  for (final gen in selected) {
    final (key, label, scriptPath) = gen;
    final file = File(scriptPath);

    if (!file.existsSync()) {
      print('⏭️  $label — fichier introuvable ($scriptPath), ignoré.');
      skipped++;
      continue;
    }

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('▶️  $label ($scriptPath)');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    final process = await Process.start(
      'dart',
      ['run', scriptPath],
      mode: ProcessStartMode.inheritStdio,
    );
    final code = await process.exitCode;

    if (code == 0) {
      print('✅ $label terminé.\n');
      ok++;
    } else {
      print('⚠️  $label terminé avec le code $code.\n');
      failed++;
    }
  }

  print('════════════════════════════════════════');
  print('📊 Récapitulatif : $ok réussi(s), $failed erreur(s), $skipped ignoré(s)');
  print('════════════════════════════════════════');
}