# Save a copy of the roster from Firebase into backups/  (read-only, safe to run any time)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$html = Get-Content (Join-Path $root "index.html") -Raw -Encoding UTF8
$db = [regex]::Match($html, 'var DB_URL = "([^"]+)"').Groups[1].Value
$room = [regex]::Match($html, 'var ROOM_ID = "([^"]*)"').Groups[1].Value
if (-not $room) { throw "ROOM_ID in index.html is empty" }

$dir = Join-Path $root "backups"
New-Item -ItemType Directory -Force $dir | Out-Null
$stamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
$out = Join-Path $dir "roster_$stamp.json"
$res = Invoke-WebRequest -Uri "$db/rosters/$room.json" -UseBasicParsing
[System.IO.File]::WriteAllText($out, $res.Content, (New-Object System.Text.UTF8Encoding $false))
Write-Host "Saved $out ($($res.Content.Length) bytes)"
