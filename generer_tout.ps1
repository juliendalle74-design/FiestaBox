# Se place automatiquement dans le dossier du script (racine de FiestaBox)
Set-Location $PSScriptRoot

Write-Host "1/2 - Generation Blind Test (+100 par categorie)..." -ForegroundColor Cyan
dart run gen_blind_test.dart
if ($LASTEXITCODE -ne 0) {
    Write-Host "`nErreur lors de la generation du Blind Test !" -ForegroundColor Red
    Pause
    exit 1
}

Write-Host "`n2/2 - Boost des autres jeux..." -ForegroundColor Cyan
dart run boost_all_games.dart
if ($LASTEXITCODE -ne 0) {
    Write-Host "`nErreur lors du boost des autres jeux !" -ForegroundColor Red
    Pause
    exit 1
}

Write-Host "`nTermine avec succes !" -ForegroundColor Green
Pause