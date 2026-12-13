# Counts the numbers used across a folder of stories, to spot favorite numbers.
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File numbers.ps1 -Path "<stories folder>" [-Top 25]
# Reads "*Chapter*.txt" files, skips notes and drafts, converts spelled-out numbers up to the thousands,
# and reports each value with how many times and in how many stories it appears.
# Judge by hand: a number the user gave (a size, a speed) is a fact, not a favorite.
param(
  [Parameter(Mandatory=$true)][string]$Path,
  [int]$Top = 25
)

$skip = '\\(References|drafting|Scrapped|backup|Old drafts|research_notes|reports|v1)\\'
$files = Get-ChildItem $Path -Recurse -File -Filter '*Chapter*.txt' | Where-Object { $_.FullName -notmatch $skip }

$ones = @{zero=0;one=1;two=2;three=3;four=4;five=5;six=6;seven=7;eight=8;nine=9;ten=10;eleven=11;twelve=12;thirteen=13;fourteen=14;fifteen=15;sixteen=16;seventeen=17;eighteen=18;nineteen=19}
$tens = @{twenty=20;thirty=30;forty=40;fifty=50;sixty=60;seventy=70;eighty=80;ninety=90}
$small = '(?:(?:twenty|thirty|forty|fifty|sixty|seventy|eighty|ninety)(?:[- ](?:one|two|three|four|five|six|seven|eight|nine))?|zero|one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|thirteen|fourteen|fifteen|sixteen|seventeen|eighteen|nineteen)'
$rx = "\b(?:$small hundred(?:(?: and)? $small)?|$small)\b"

function Convert-Small([string]$s) {
  $s = $s.Trim()
  if ($ones.ContainsKey($s)) { return $ones[$s] }
  $p = $s -split '[- ]'
  $v = $tens[$p[0]]; if ($p.Count -gt 1) { $v += $ones[$p[1]] }
  return $v
}
function Convert-Words([string]$s) {
  if ($s -match '^(.+?) hundred(?:(?: and)? (.+))?$') {
    $v = 100 * (Convert-Small $matches[1]); if ($matches[2]) { $v += Convert-Small $matches[2] }
    return $v
  }
  return Convert-Small $s
}

$count = @{}; $stories = @{}
foreach ($f in $files) {
  $story = $f.Directory.FullName
  $t = [IO.File]::ReadAllText($f.FullName).ToLower() -replace '^chapter [a-z -]+\.', ''
  $vals = @()
  foreach ($m in [regex]::Matches($t, $rx)) { $vals += Convert-Words $m.Value }
  foreach ($m in [regex]::Matches($t, '\b\d+\b')) { $vals += [int]$m.Value }
  foreach ($v in $vals) {
    if ($v -le 12) { continue }  # small counts are everywhere
    if ($count.ContainsKey($v)) { $count[$v]++ } else { $count[$v] = 1; $stories[$v] = @{} }
    $stories[$v][$story] = 1
  }
}

"Files read: $($files.Count)"
""
"Top non-round values above twelve (not a multiple of five):"
$count.GetEnumerator() | Where-Object { $_.Key % 5 -ne 0 } | Sort-Object Value -Descending | Select-Object -First $Top |
  ForEach-Object { "  {0,5}  x{1,-4} in {2} stories" -f $_.Key, $_.Value, $stories[$_.Key].Count }
""
"Top round values above twelve:"
$count.GetEnumerator() | Where-Object { $_.Key % 5 -eq 0 } | Sort-Object Value -Descending | Select-Object -First 10 |
  ForEach-Object { "  {0,5}  x{1,-4} in {2} stories" -f $_.Key, $_.Value, $stories[$_.Key].Count }
