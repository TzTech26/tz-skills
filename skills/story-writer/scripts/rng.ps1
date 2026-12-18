# Random decisions for a story, from the computer's random number generator.
# An AI cannot be random: it drifts to the familiar, convenient outcome. This script decides instead,
# and records every result so a revision cannot quietly roll again until it gets the result it wanted.
#
# Usage (separate options with | ):
#   rng.ps1 number   -Min 1 -Max 20
#   rng.ps1 pick     -Options "first option|second option|third option" [-Count 2]
#   rng.ps1 weighted -Options "first option=60|second option=30|third option=10"
#   rng.ps1 chance   -Percent 25
#   rng.ps1 list     -Log <decisions.jsonl>
#   rng.ps1 selftest
# Add these to any decision:
#   -Log <story>\References\decisions.jsonl   where the result is kept (create it on first use)
#   -Key <ch3-ambush-who-moves-first>        a unique name for this decision
#   -Note "<why this is uncertain>"          optional
#   -Reroll -Reason "<the fact it broke>"     only when a result breaks an established fact
# With -Log and -Key, a key that is already in the log prints the recorded result and rolls nothing.
param(
  [Parameter(Position=0)][ValidateSet("number","pick","weighted","chance","list","selftest")][string]$Command = "selftest",
  [int]$Min = 1,
  [int]$Max = 6,
  [string]$Options = "",
  [int]$Count = 1,
  [double]$Percent = 50,
  [string]$Log = "",
  [string]$Key = "",
  [string]$Note = "",
  [switch]$Reroll,
  [string]$Reason = ""
)

$ErrorActionPreference = "Stop"
$crypto = New-Object System.Security.Cryptography.RNGCryptoServiceProvider

# A uniform integer in [0, n), with no modulo bias.
function Get-Index([int]$n) {
  if ($n -le 0) { throw "Nothing to choose from." }
  $bytes = New-Object byte[] 4
  $limit = [uint32]::MaxValue - ([uint32]::MaxValue % [uint32]$n)
  do { $crypto.GetBytes($bytes); $v = [BitConverter]::ToUInt32($bytes, 0) } while ($v -ge $limit)
  return [int]($v % [uint32]$n)
}

# A uniform double in [0, 1).
function Get-Unit {
  $bytes = New-Object byte[] 8
  $crypto.GetBytes($bytes)
  $v = [BitConverter]::ToUInt64($bytes, 0) -shr 11
  return [double]$v / [double]([uint64]1 -shl 53)
}

function Split-Options([string]$s) {
  $list = @($s -split '\|' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
  if ($list.Count -eq 0) { throw "Give the options with -Options, separated by |" }
  return ,$list
}

function Get-Number([int]$lo, [int]$hi) {
  if ($hi -lt $lo) { throw "-Max must be at least -Min." }
  return $lo + (Get-Index ($hi - $lo + 1))
}

function Get-Pick($list, [int]$n) {
  $items = New-Object System.Collections.ArrayList
  foreach ($x in $list) { [void]$items.Add($x) }
  $out = @()
  for ($i = 0; $i -lt $n -and $items.Count -gt 0; $i++) {
    $k = Get-Index $items.Count
    $out += $items[$k]
    $items.RemoveAt($k)
  }
  return ,$out
}

function Get-Weighted($list) {
  $names = @(); $weights = @()
  foreach ($o in $list) {
    $m = [regex]::Match($o, '^(.*)=\s*([0-9]+(\.[0-9]+)?)\s*$')
    if (-not $m.Success) { throw "Weighted options look like 'text=weight'. This one has no weight: $o" }
    $names += $m.Groups[1].Value.Trim(); $weights += [double]$m.Groups[2].Value
  }
  $total = ($weights | Measure-Object -Sum).Sum
  if ($total -le 0) { throw "The weights add up to zero." }
  $r = (Get-Unit) * $total; $acc = 0.0
  for ($i = 0; $i -lt $names.Count; $i++) { $acc += $weights[$i]; if ($r -lt $acc) { return $names[$i] } }
  return $names[$names.Count - 1]
}

function Get-Chance([double]$p) {
  if ($p -lt 0 -or $p -gt 100) { throw "-Percent must be from 0 to 100." }
  return ((Get-Unit) * 100) -lt $p
}

function Read-Log([string]$path) {
  $rows = @()
  if ($path -and (Test-Path $path)) {
    foreach ($line in [IO.File]::ReadAllLines((Resolve-Path $path))) {
      if ($line.Trim()) { $rows += ($line | ConvertFrom-Json) }
    }
  }
  return ,$rows
}

function Write-LogRow([string]$path, $row) {
  $dir = Split-Path -Parent $path
  if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
  $json = $row | ConvertTo-Json -Compress -Depth 4
  [IO.File]::AppendAllText($path, $json + "`n", (New-Object Text.UTF8Encoding($false)))
}

# ---------- list ----------
if ($Command -eq "list") {
  $rows = Read-Log $Log
  if ($rows.Count -eq 0) { "No decisions recorded in $Log"; exit 0 }
  foreach ($r in $rows) {
    $flag = ""; if ($r.reroll_of) { $flag = "  (reroll: $($r.reason))" }
    "{0}  {1}  {2}: {3}{4}" -f $r.date, $r.key, $r.type, $r.result, $flag
  }
  exit 0
}

# ---------- selftest ----------
if ($Command -eq "selftest") {
  $fail = 0
  $n = 20000
  # number: inclusive range, roughly even
  $c = @{}; for ($i = 0; $i -lt $n; $i++) { $v = Get-Number 1 4; $c[$v] = 1 + [int]$c[$v] }
  $ok = ($c.Keys.Count -eq 4) -and (@($c.Values | Where-Object { [math]::Abs($_ - $n/4) -gt $n*0.02 }).Count -eq 0)
  "number 1..4 over $n rolls: " + (($c.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join " ") + $(if ($ok) { "  ok" } else { "  FAIL"; $fail++ })
  # pick: no repeats inside one pick, even over many
  $c = @{}; $dup = 0
  for ($i = 0; $i -lt $n; $i++) { $p = Get-Pick @("a","b","c","d","e") 2; if ($p[0] -eq $p[1]) { $dup++ }; $c[$p[0]] = 1 + [int]$c[$p[0]] }
  $ok = ($dup -eq 0) -and (@($c.Values | Where-Object { [math]::Abs($_ - $n/5) -gt $n*0.02 }).Count -eq 0)
  "pick 2 of 5 over $n rolls: repeats=$dup first=" + (($c.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join " ") + $(if ($ok) { "  ok" } else { "  FAIL"; $fail++ })
  # weighted: 60/30/10
  $c = @{}; for ($i = 0; $i -lt $n; $i++) { $v = Get-Weighted @("x=60","y=30","z=10"); $c[$v] = 1 + [int]$c[$v] }
  $ok = ([math]::Abs($c["x"] - $n*0.6) -lt $n*0.02) -and ([math]::Abs($c["y"] - $n*0.3) -lt $n*0.02) -and ([math]::Abs($c["z"] - $n*0.1) -lt $n*0.02)
  "weighted 60/30/10 over $n rolls: x=$($c['x']) y=$($c['y']) z=$($c['z'])" + $(if ($ok) { "  ok" } else { "  FAIL"; $fail++ })
  # chance: 25 percent, and the edges
  $hits = 0; for ($i = 0; $i -lt $n; $i++) { if (Get-Chance 25) { $hits++ } }
  $edge = (-not (Get-Chance 0)) -and (Get-Chance 100)
  $ok = ([math]::Abs($hits - $n*0.25) -lt $n*0.02) -and $edge
  "chance 25 percent over $n rolls: $hits hits, 0 and 100 percent edges " + $(if ($edge) { "right" } else { "wrong" }) + $(if ($ok) { "  ok" } else { "  FAIL"; $fail++ })
  # log: a recorded key is not rolled again
  $tmp = [IO.Path]::Combine([IO.Path]::GetTempPath(), "rng-selftest-" + [guid]::NewGuid().ToString() + ".jsonl")
  # Capture all output first: Select-Object -First would stop the script before it writes the log.
  $first = @(& $PSCommandPath number -Min 1 -Max 1000000 -Log $tmp -Key test-key)[0]
  $again = @(& $PSCommandPath number -Min 1 -Max 1000000 -Log $tmp -Key test-key)[0]
  $ok = ($first -eq $again) -and ((Read-Log $tmp).Count -eq 1)
  Remove-Item $tmp -ErrorAction SilentlyContinue
  "recorded key returns the same result and rolls nothing: " + $(if ($ok) { "ok" } else { "FAIL"; $fail++ })
  if ($fail) { "FAILED: $fail"; exit 1 } else { "All checks passed."; exit 0 }
}

# ---------- a decision ----------
if ($Log -and -not $Key) { throw "With -Log, give the decision a -Key so it can be found again." }
$rows = Read-Log $Log
$previous = $null
if ($Key) {
  $matches_ = @($rows | Where-Object { $_.key -eq $Key })
  if ($matches_.Count) { $previous = $matches_[$matches_.Count - 1] }
}
if ($previous -and -not $Reroll) {
  $previous.result
  "(recorded $($previous.date) under '$Key'. Not rolled again. Use this result.)"
  exit 0
}
if ($Reroll) {
  if (-not $previous) { throw "There is no recorded decision '$Key' to reroll." }
  if (-not $Reason.Trim()) { throw "A reroll needs -Reason: the established fact the first result broke. Disliking a result is not a reason." }
}

switch ($Command) {
  "number"   { $result = [string](Get-Number $Min $Max); $detail = "$Min to $Max" }
  "pick"     { $list = Split-Options $Options; $result = (Get-Pick $list $Count) -join " | "; $detail = "$Count of: " + ($list -join " | ") }
  "weighted" { $list = Split-Options $Options; $result = Get-Weighted $list; $detail = $list -join " | " }
  "chance"   { $hit = Get-Chance $Percent; $result = $(if ($hit) { "yes" } else { "no" }); $detail = "$Percent percent" }
}

$result
if ($Log) {
  $row = [ordered]@{ date = (Get-Date -Format "yyyy-MM-dd HH:mm"); key = $Key; type = $Command; options = $detail; result = $result; note = $Note }
  if ($Reroll) { $row.reroll_of = $previous.result; $row.reason = $Reason }
  Write-LogRow $Log $row
  "(recorded under '$Key' in $Log)"
}
