# Random rolls for a chapter. The method: the AI writes pools of ideas that fit the characters,
# and this script picks, because an AI cannot really be random.
# Usage:
#   powershell -File roll.ps1 -Pools pools.json -Out rolls.md            (full roll sheet)
#   powershell -File roll.ps1 -Pools pools.json -Out rolls.md -Seed 1234 (repeat a roll exactly)
#   powershell -File roll.ps1 -Pools pools.json -Only companion_moves       (one fresh reroll of one pool, printed only)
# Pool file format: see ..\templates\pools-template.json. Every section is optional.
param(
  [Parameter(Mandatory=$true)][string]$Pools,
  [string]$Out = "",
  [string]$Only = "",
  [int]$Seed = 0
)

if ($Seed -eq 0) { $Seed = Get-Random -Minimum 1 -Maximum 999999 }
$rng = New-Object System.Random($Seed)
$p = [IO.File]::ReadAllText((Resolve-Path $Pools)) | ConvertFrom-Json

function Get-Picks($list, [int]$n) {
  $items = New-Object System.Collections.ArrayList
  foreach ($x in @($list)) { [void]$items.Add($x) }
  $chosen = @()
  for ($i = 0; $i -lt $n -and $items.Count -gt 0; $i++) {
    $k = $rng.Next(0, $items.Count)
    $chosen += $items[$k]
    $items.RemoveAt($k)
  }
  return $chosen
}

$lines = New-Object System.Collections.Generic.List[string]
function Add-Line($t) { $lines.Add($t) }

if ($Only -ne "") {
  $c = $null
  if ($p.pools) { $c = $p.pools.$Only }
  if ($null -eq $c) { Write-Output "No pool named $Only"; exit 1 }
  $n = 1; if ($c.pick) { $n = [int]$c.pick }
  Write-Output "Reroll of $Only (seed $Seed):"
  Get-Picks $c.ideas $n | ForEach-Object { Write-Output "- $_" }
  exit 0
}

Add-Line "# Random rolls"
Add-Line ""
Add-Line "Seed: $Seed (run again with -Seed $Seed to get the same rolls)"
Add-Line ""
Add-Line "Use each item once, where it fits what the characters want. Reroll only if an item breaks an established fact, and write down why. Rolls decide staging, never what the chapter is about."
Add-Line ""

if ($p.beats -and $p.actors -and $p.beat_shapes) {
  $count = $rng.Next([int]$p.beats.min, [int]$p.beats.max + 1)
  Add-Line "## Beats ($count)"
  Add-Line ""
  $last = ""
  $bag = @()
  for ($b = 1; $b -le $count; $b++) {
    $actors = @($p.actors)
    do { $who = $actors[$rng.Next(0, $actors.Count)] } while ($who -eq $last -and $actors.Count -gt 1)
    $last = $who
    # Shapes come out of a shuffled bag, so none repeats until every shape has been used once.
    if ($bag.Count -eq 0) { $bag = @(Get-Picks $p.beat_shapes (@($p.beat_shapes).Count)) }
    $shape = $bag[0]
    $bag = @($bag | Select-Object -Skip 1)
    Add-Line "$b. First to move: $who. Shape: $shape."
  }
  Add-Line ""
}

if ($p.pools) {
  foreach ($prop in $p.pools.PSObject.Properties) {
    $c = $prop.Value
    $n = 1; if ($c.pick) { $n = [int]$c.pick }
    $title = $prop.Name; if ($c.title) { $title = $c.title }
    Add-Line "## $title"
    Get-Picks $c.ideas $n | ForEach-Object { Add-Line "- $_" }
    Add-Line ""
  }
}

if ($p.chances) {
  Add-Line "## Chances"
  foreach ($prop in $p.chances.PSObject.Properties) {
    $c = $prop.Value
    $title = $prop.Name; if ($c.title) { $title = $c.title }
    $hit = $rng.Next(0, 100) -lt [int]$c.percent
    if ($hit) { $res = "yes"; if ($c.yes) { $res = $c.yes } } else { $res = "no"; if ($c.no) { $res = $c.no } }
    Add-Line "- ${title}: $res"
  }
  Add-Line ""
}

$text = $lines -join "`r`n"
if ($Out -ne "") {
  $dir = Split-Path -Parent $Out
  if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
  [IO.File]::WriteAllText($Out, $text, (New-Object Text.UTF8Encoding($false)))
}
Write-Output $text
