# Beschluss-Radar (PoC): Drucksachen der Bezirksversammlung Eimsbuettel laden
#   .\lade.ps1 -Index                     Metadaten aus dem Transparenzportal holen (offene API)
#   .\lade.ps1 -Nummern 22-2514,22-2658   Volltexte laden (nur vom Portal verlinkte Dokumente)
# Schonend: jedes Dokument nur einmal, hoechstens 2 gleichzeitige Abrufe.
# Hinweis: robots.txt des Sitzungsdienstes schliesst Automaten aus. Klaerung laeuft, nur fuer den PoC nutzen.
param([switch]$Index, [string[]]$Nummern)
$ErrorActionPreference = 'Stop'
$daten = Join-Path $PSScriptRoot 'daten'
$indexDatei = Join-Path $daten 'index.json'
New-Item -ItemType Directory -Force "$daten\html", "$daten\text" | Out-Null
$utf8 = New-Object Text.UTF8Encoding($false)

if ($Index) {
    $w = New-Object Net.WebClient; $w.Encoding = [Text.Encoding]::UTF8
    $alle = @(); $start = 0
    do {
        $q = [uri]::EscapeDataString("title:`"Bezirk Eimsb$([char]252)ttel, Drucksache`" AND metadata_created:[2024-06-01T00:00:00Z TO *]")
        $r = ($w.DownloadString("https://suche.transparenz.hamburg.de/api/3/action/package_search?rows=1000&start=$start&sort=metadata_created%20asc&fq=organization:allris&q=$q") | ConvertFrom-Json).result
        foreach ($d in $r.results) {
            if ($d.title -match 'Drucksache (22-\d+(?:\.\d+)?)$') {
                $alle += [pscustomobject]@{
                    nr = $Matches[1]; datum = $d.metadata_created.Substring(0, 10)
                    betreff = ($d.notes -replace '\s+', ' ').Trim()
                    url = ($d.resources | Where-Object { $_.format -eq 'HTML' } | Select-Object -First 1).url
                }
            }
        }
        $start += 1000
    } while ($start -lt $r.count)
    [IO.File]::WriteAllText($indexDatei, ($alle | ConvertTo-Json -Depth 3), $utf8)
    "Index: $($alle.Count) Drucksachen"
}

if ($Nummern) {
    $liste = [IO.File]::ReadAllText($indexDatei, $utf8) | ConvertFrom-Json
    $curl = @()
    foreach ($n in $Nummern) {
        $d = $liste | Where-Object { $_.nr -eq $n } | Select-Object -Last 1
        if (-not $d) { "$n nicht im Index"; continue }
        if ($d.url -notmatch '^https://sitzungsdienst-eimsbuettel\.hamburg\.de/') { "$n unerwarteter Link"; continue }
        if (Test-Path "$daten\text\$n.txt") { continue }
        $curl += "url = `"$($d.url)`""
        $curl += "output = `"$("$daten\html\$n.html" -replace '\\', '/')`""
    }
    if ($curl) {
        $cfg = "$daten\curl.cfg"; [IO.File]::WriteAllLines($cfg, $curl, $utf8)
        $ErrorActionPreference = 'Continue'   # einzelne Timeouts duerfen nicht abbrechen
        & curl.exe -s --fail --parallel --parallel-max 2 --connect-timeout 10 -m 45 --retry 2 --retry-delay 2 -K $cfg
        $ErrorActionPreference = 'Stop'
        Remove-Item $cfg
    }
    foreach ($n in $Nummern) {
        $f = "$daten\html\$n.html"; $z = "$daten\text\$n.txt"
        if ((Test-Path $z) -or -not (Test-Path $f)) { continue }
        $b = [IO.File]::ReadAllBytes($f)
        $h = [Text.Encoding]::GetEncoding(1252).GetString($b)
        if ($h -match 'charset=.?utf-8') { $h = [Text.Encoding]::UTF8.GetString($b) }
        if ($h -notmatch [regex]::Escape($n)) { "$n Seite unvollstaendig"; Remove-Item $f; continue }
        $h = $h -replace '(?s)<(script|style)[^>]*>.*?</\1>', '' -replace '\s+', ' '
        $h = $h -replace '<(br|/p|/div|/tr|/li|/h\d|/td)[^>]*>', "`n" -replace '<[^>]+>', ''
        $t = [Net.WebUtility]::HtmlDecode($h) -replace '[ \t\u00A0]+', ' ' -replace '(\s*\n\s*)+', "`n"
        $i = $t.IndexOf('Betreff:'); if ($i -gt 0) { $t = $t.Substring($i) }
        [IO.File]::WriteAllText($z, $t.Trim(), $utf8)
    }
    $ok = @($Nummern | Where-Object { Test-Path "$daten\text\$_.txt" })
    "Volltexte vorhanden: $($ok.Count) von $($Nummern.Count)"
    $Nummern | Where-Object { $_ -notin $ok } | ForEach-Object { "FEHLT $_" }
}
