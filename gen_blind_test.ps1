[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$searches = @(
    @{ q = "top france hits"; label = "Hit France"; theme = "Musique"; limit = 25 },
    @{ q = "rap francais hits"; label = "Rap Français"; theme = "Musique"; limit = 25 },
    @{ q = "chanson francaise classique"; label = "Classique FR"; theme = "Musique"; limit = 25 },
    @{ q = "rock francais"; label = "Rock Français"; theme = "Musique"; limit = 15 },
    @{ q = "annees 80 france"; label = "Années 80"; theme = "Musique"; limit = 20 },
    @{ q = "annees 90 hits"; label = "Années 90"; theme = "Musique"; limit = 20 },
    @{ q = "annees 2000 hits"; label = "Années 2000"; theme = "Musique"; limit = 20 },
    @{ q = "soiree club dance"; label = "Ambiance Soirée"; theme = "Musique"; limit = 20 },
    @{ q = "pop internationale hits"; label = "Pop Internationale"; theme = "Musique"; limit = 20 },
    @{ q = "rock classic hits"; label = "Classique Rock"; theme = "Musique"; limit = 15 },
    @{ q = "disco funk 70s"; label = "Disco / Funk"; theme = "Musique"; limit = 15 },
    @{ q = "rap us classic"; label = "Rap US"; theme = "Musique"; limit = 15 },
    @{ q = "electro french touch"; label = "Électro"; theme = "Musique"; limit = 15 },
    @{ q = "reggaeton latino hits"; label = "Latino / Reggaeton"; theme = "Musique"; limit = 15 },
    @{ q = "tv series theme song"; label = "Série TV"; theme = "Séries"; limit = 25 },
    @{ q = "generique serie tv"; label = "Série TV"; theme = "Séries"; limit = 20 },
    @{ q = "anime opening theme"; label = "Animé"; theme = "Séries"; limit = 25 },
    @{ q = "generique dessin anime"; label = "Dessin Animé"; theme = "Séries"; limit = 20 },
    @{ q = "disney chansons francais"; label = "Disney FR"; theme = "Disney"; limit = 30 },
    @{ q = "disney greatest hits"; label = "Disney"; theme = "Disney"; limit = 25 },
    @{ q = "pixar soundtrack"; label = "Disney / Pixar"; theme = "Disney"; limit = 15 },
    @{ q = "movie soundtrack hits"; label = "Cinéma"; theme = "Films"; limit = 25 },
    @{ q = "hans zimmer soundtrack"; label = "Cinéma"; theme = "Films"; limit = 15 },
    @{ q = "john williams theme"; label = "Cinéma"; theme = "Films"; limit = 15 },
    @{ q = "musique de film culte"; label = "Cinéma"; theme = "Films"; limit = 20 }
)

$output = @()
$seen = @{}

foreach ($s in $searches) {
    $encoded = [uri]::EscapeDataString($s.q)
    $url = "https://itunes.apple.com/search?term=$encoded&entity=song&country=FR&limit=$($s.limit)"
    try {
        $resp = Invoke-RestMethod -Uri $url -TimeoutSec 15
        $added = 0
        foreach ($t in $resp.results) {
            if (-not $t.previewUrl -or -not $t.trackName) { continue }
            $title = $t.trackName.Trim()
            $artist = if ($t.artistName) { $t.artistName.Trim() } else { "" }
            $key = "$($title.ToLower())::$($artist.ToLower())"
            if ($seen.ContainsKey($key)) { continue }
            $seen[$key] = $true
            $output += [ordered]@{
                theme = $s.theme
                label = $s.label
                title = $title
                artist = $artist
                previewUrl = $t.previewUrl
            }
            $added++
        }
        Write-Host "OK  [$($s.theme)] '$($s.q)' -> +$added titres"
    } catch {
        Write-Host "ERR [$($s.theme)] '$($s.q)': $($_.Exception.Message)"
    }
    Start-Sleep -Milliseconds 300
}

$dir = "assets/data"
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
$output | ConvertTo-Json -Depth 3 | Set-Content -Path "$dir/blind_test.json" -Encoding UTF8
Write-Host "`nTerminé : $($output.Count) musiques UNIQUES enregistrées dans $dir/blind_test.json"