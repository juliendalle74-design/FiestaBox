# Commandes de génération — FiestaBox

À lancer dans **PowerShell**, depuis la racine du projet `FiestaBox`.
 
        Tous generer 
 dart run tool/boost_all_games.dart



```powershell
# 1. Blind Test (+100 titres par catégorie, sans doublon)
dart run tool/gen_blind_test.dart
dart run tool/gen_blind_test.dart rap disney
dart run tool/gen_blind_test.dart "Variété FR"
dart run tool/gen_blind_test.dart "Années 80"
dart run tool/gen_blind_test.dart "Tubesdel’été"

# 2. Génération des données par jeu
dart run tool/generate_action_verite.dart
dart run tool/generate_bombe.dart
dart run tool/generate_chrono.dart
dart run tool/generate_defi_ou_lautre.dart
dart run tool/generate_noblp.dart
dart run tool/generate_packs_vip.dart
dart run tool/generate_quitte_ou_double.dart
dart run tool/generate_roulette.dart
dart run tool/generate_saisons_json.dart
dart run tool/generate_tribunal.dart
dart run tool/generate_tu_preferes.dart
dart run tool/generate_undercover_defis.dart
dart run tool/generate_undercover_paires.dart

#genrer pour les saions 
dart run tool/generate_saisons_json.dart
dart run tool/generate_saisons_json.dart data/saisons nouvel_an

# 3. Outils globaux & nettoyage
dart run tool/boost_all_games.dart roulette
dart run tool/clean_english.dart

# 4. Tout lancer en une seule fois via le script PowerShell
.\tool\generer_tout.ps1