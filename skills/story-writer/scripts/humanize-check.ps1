# Lists spots that make fiction sound machine-written, with line numbers. Patterns: ai-tells.txt.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File humanize-check.ps1 -Chapter "<file>"
# Every hit is a place to look, never an error by itself. It cannot hear rhythm. Someone has to read for that.
param([Parameter(Mandatory=$true)][string]$Chapter)

$path = (Resolve-Path $Chapter).Path
$text = [IO.File]::ReadAllText($path)
$lines = $text -split "`r?`n"
$words = ([regex]::Matches($text, "[A-Za-z']+")).Count
$per1k = [math]::Max(1, $words / 1000)

"== Machine-sounding patterns: $([IO.Path]::GetFileName($path)) ($words words)"
$tells = Join-Path $PSScriptRoot "ai-tells.txt"
foreach ($row in [IO.File]::ReadAllLines($tells)) {
  if (-not $row.Trim() -or $row.StartsWith("#")) { continue }
  $parts = $row -split "`t", 2
  if ($parts.Count -lt 2) { continue }
  $label = $parts[0]; $rx = $parts[1]
  $hits = @()
  for ($i = 0; $i -lt $lines.Count; $i++) {
    foreach ($m in [regex]::Matches($lines[$i], $rx, 'IgnoreCase')) { $hits += "    line $($i+1): $($m.Value.Trim())" }
  }
  if ($hits.Count) {
    "  {0,-28} {1}" -f $label, $hits.Count
    $hits | Select-Object -First 4
  }
}

# Lists of three in narration: "a, b, and c" or "a, b, c." A few are natural. Many read as a rhythm.
$narr = [regex]::Replace($text, '"[^"\r\n]*"', ' ')
$triads = [regex]::Matches($narr, "\b[\w']+( [\w']+)?, [\w']+( [\w']+)?,? and [\w']+\b").Count
"  {0,-28} {1}  ({2} per 1,000 words; above about 3 reads as a habit)" -f "lists of three", $triads, [math]::Round($triads / $per1k, 1)

# Paragraphs that end on a short one-sentence punch. A few land. Many read as a formula.
$paras = @($text -split "(\r?\n){2,}" | Where-Object { $_.Trim() -and $_ -notmatch '^\s*"' })
$punch = 0
foreach ($p in $paras) {
  $s = @([regex]::Split($p.Trim(), '(?<=[.!?])\s+') | Where-Object { $_ })
  if ($s.Count -ge 3 -and ($s[-1] -split '\s+').Count -le 4) { $punch++ }
}
"  {0,-28} {1} of {2} narration paragraphs  (a short last line on more than about one in six is a formula)" -f "short punch endings", $punch, $paras.Count

# Sentence length spread. Machine prose often runs at one even length.
$sent = @([regex]::Split(($narr -replace '\s+', ' '), '(?<=[.!?])\s+') | Where-Object { $_.Trim() } | ForEach-Object { ($_ -split '\s+' | Where-Object { $_ }).Count })
if ($sent.Count -gt 10) {
  $mean = ($sent | Measure-Object -Average).Average
  $sd = [math]::Sqrt((($sent | ForEach-Object { ($_ - $mean) * ($_ - $mean) }) | Measure-Object -Sum).Sum / $sent.Count)
  "  {0,-28} average {1} words, spread {2}  (a spread under about 5 sounds flat and even)" -f "narration sentence length", [math]::Round($mean, 1), [math]::Round($sd, 1)
}
