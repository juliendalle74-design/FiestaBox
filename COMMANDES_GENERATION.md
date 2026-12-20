# Commandes de génération — FiestaBox

À lancer dans **PowerShell**, depuis la racine du projet `FiestaBox`.

## 1. Blind Test (+100 titres par catégorie, sans doublon)
Met à jour les 7 fichiers JSON dans `assets/data/blind_test/`.
```powershell
dart run gen_blind_test.dart
dart run gen_blind_test.dart rap disney
dart run gen_blind_test.dart Variété FR
.\generer_tout.ps1
dart run gen_blind_test.dart Années 80
dart run gen_blind_test.dart Tubesdel’été


##Pour ajouter des defis 
dart run boost_all_games.dart roulette