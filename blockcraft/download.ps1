$ErrorActionPreference = 'Continue'
Set-Location $PSScriptRoot
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ua = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120 Safari/537.36'

function Save($url, $path) {
  if ((Test-Path $path) -and (Get-Item $path).Length -gt 0) { return $true }
  try {
    New-Item -ItemType Directory -Force -Path (Split-Path $path) | Out-Null
    Invoke-WebRequest -Uri $url -OutFile $path -UserAgent $ua -UseBasicParsing
    Write-Host "OK   $path"; return $true
  } catch { Write-Host "FAIL $path"; return $false }
}

# 1. three.js (required)
$ok = Save 'https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js' 'lib/three.min.js'

# 2. Fonts
try {
  $css = (Invoke-WebRequest -Uri 'https://fonts.googleapis.com/css2?family=Press+Start+2P&family=VT323&display=swap' -UserAgent $ua -UseBasicParsing).Content
  $new = [regex]::Replace($css, 'url\((https://[^)]+)\)', {
    param($m)
    $u = $m.Groups[1].Value
    $name = ($u.Split('/')[-1]) -replace '[^A-Za-z0-9._-]', '_'
    if (-not $name.EndsWith('.woff2')) { $name += '.woff2' }
    $null = Save $u ("fonts/" + $name)
    return "url($name)"
  })
  [IO.File]::WriteAllText((Join-Path $PSScriptRoot 'fonts/fonts.css'), $new, (New-Object Text.UTF8Encoding($false)))
  Write-Host "OK   fonts/fonts.css"
} catch { Write-Host "FAIL fonts" }

# 3. Sounds (optional)
function nv($b, $n) { $r = @($b); for ($i = 1; $i -le $n; $i++) { $r += "$b.$i" }; return $r }
$names = @()
$names += nv 'default_hard_footstep' 3; $names += nv 'default_grass_footstep' 3; $names += nv 'default_dirt_footstep' 2
$names += nv 'default_sand_footstep' 2; $names += nv 'default_gravel_footstep' 4; $names += nv 'default_snow_footstep' 2
$names += nv 'default_wood_footstep' 2; $names += 'default_glass_footstep', 'default_dig_cracky', 'default_dig_choppy'
$names += nv 'default_dig_crumbly' 2; $names += 'default_dig_snappy'; $names += nv 'default_dug_node' 2
$names += nv 'default_place_node' 3; $names += nv 'default_place_node_hard' 2; $names += nv 'default_break_glass' 3
$names += 'default_tool_breaks', 'player_damage'
$base = 'https://cdn.jsdelivr.net/gh/minetest/minetest_game@master/mods/default/sounds/'
foreach ($n in $names) { $null = Save ($base + $n + '.ogg') ("sounds/" + $n + '.ogg') }

if ($ok) { Write-Host "`nDone. You can play offline now." } else { Write-Host "`nthree.js was NOT downloaded - the game will not work offline." }
