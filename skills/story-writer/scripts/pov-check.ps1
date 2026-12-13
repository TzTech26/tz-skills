# Point-of-view, flow and pattern checks for a chapter written for text-to-speech listening.
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File pov-check.ps1 -Chapter "<chapter.txt>" -Pov first|second|third
#       [-Tense present|past] [-PovCharacter "<name>"] [-Previous "<story folder or chapter files>"]
# Every number is a count to judge by hand, never an error by itself. Rules: references/pov.md and references/style.md.
param(
  [Parameter(Mandatory=$true)][string]$Chapter,
  [Parameter(Mandatory=$true)][ValidateSet('first','second','third')][string]$Pov,
  [ValidateSet('present','past','')][string]$Tense = '',
  [string]$PovCharacter = '',
  [string[]]$Previous = @()
)

$chapPath = (Resolve-Path $Chapter).Path
$text = [IO.File]::ReadAllText($chapPath)
$text = $text -replace '[“”]', '"' -replace '[‘’]', "'"
$paras = @(($text -split "(\r?\n){1,}") | Where-Object { $_.Trim() -ne '' } | Select-Object -Skip 2)
$wordCount = ([regex]::Matches($text, "[A-Za-z']+")).Count
$per1k = [math]::Max(1, $wordCount / 1000)

function Strip-Quotes([string]$t) { return [regex]::Replace($t, '"[^"]*"', ' ') }
$narr = Strip-Quotes ($paras -join "`n")

"== $([IO.Path]::GetFileName($chapPath))   POV: $Pov   Words: $wordCount"
""

# 1. Paragraph kinds and repeating shapes
# S = speech to someone, T = speech to oneself (self-talk), Q = speech ending in a question,
# N = narration only, M = mixed narration and speech.
$selfRx = "\b(to (myself|himself|herself|themselves|yourself|nobody|no one)|under (my|his|her|their|your) breath|i (mutter|murmur|breathe|whisper)|(he|she|you) (mutters|murmurs|breathes)|i tell myself|i ask myself|i ask nobody|i say to the|i tell the (trees|frost|dark|night|room|road))\b"
$kinds = @()
foreach ($p in $paras) {
  $hasQuote = $p -match '"'
  if (-not $hasQuote) { $kinds += 'N'; continue }
  $outside = (Strip-Quotes $p).Trim()
  if ($p -match $selfRx) { $kinds += 'T'; continue }
  if ($p.Trim() -match '\?"\s*$' -or $p.Trim() -match '\?"[^"]{0,40}$') { $kinds += 'Q'; continue }
  if ($outside.Length -gt 80) { $kinds += 'M' } else { $kinds += 'S' }
}
$kc = @{}; foreach ($k in $kinds) { if ($kc.ContainsKey($k)) { $kc[$k]++ } else { $kc[$k] = 1 } }
"Paragraphs: $($paras.Count)   narration N $([int]$kc["N"])   speech S $([int]$kc["S"])   question Q $([int]$kc["Q"])   mixed M $([int]$kc["M"])   self-talk T $([int]$kc["T"])"
$speechTotal = 0; foreach ($k in 'S','Q','M','T') { if ($kc.ContainsKey($k)) { $speechTotal += $kc[$k] } }
if ($speechTotal -gt 0) {
  $selfShare = [math]::Round(100 * $kc['T'] / $speechTotal)
  "  self-talk share of spoken paragraphs: $selfShare percent" + $(if ($selfShare -gt 20) { "  <- high; move reasoning into narration, cut it, or let another character prompt it (pov.md)" } else { "" })
}

$shapeCounts = @{}
for ($n = 3; $n -le 4; $n++) {
  for ($i = 0; $i -le $kinds.Count - $n; $i++) {
    $s = ($kinds[$i..($i + $n - 1)] -join '')
    if ($s -match '^N+$') { continue }
    if ($shapeCounts.ContainsKey($s)) { $shapeCounts[$s]++ } else { $shapeCounts[$s] = 1 }
  }
}
"Repeating paragraph shapes (a shape seen 4+ times can read as a loop by ear):"
$loops = $shapeCounts.GetEnumerator() | Where-Object { $_.Value -ge 4 -and $_.Key -match '[QT]' } | Sort-Object Value -Descending | Select-Object -First 8
if ($loops) { $loops | ForEach-Object { "  {0,-6} {1}x" -f $_.Key, $_.Value } } else { "  none" }

# Question runs: windows of 12 paragraphs holding 5+ question paragraphs
$runs = @()
for ($i = 0; $i -le $kinds.Count - 12; $i++) {
  $q = @($kinds[$i..($i + 11)] | Where-Object { $_ -eq 'Q' }).Count
  if ($q -ge 5) { $runs += $i }
}
if ($runs.Count -gt 0) {
  $start = $runs[0]; $end = $runs[0]; $out = @()
  foreach ($r in $runs) { if ($r -le $end + 1) { $end = $r } else { $out += "paragraphs $($start+1) to $($end+12)"; $start = $r; $end = $r } }
  $out += "paragraphs $($start+1) to $($end+12)"
  "Question runs (5+ questions in 12 paragraphs; check the pacing rules in pov.md): " + ($out -join '; ')
} else { "Question runs: none" }
""

# 2. Distance and interiority
$filter = "\b(see|sees|saw|hear|hears|heard|feel|feels|felt|notice|notices|noticed|realize|realizes|realized|watch|watches|watched|seem|seems|seemed|wonder|wonders|wondered|know|knows|knew|decide|decides|decided)\b"
$fc = ([regex]::Matches($narr, $filter, 'IgnoreCase')).Count
"Filter and perception verbs in narration: $fc  ($([math]::Round($fc / $per1k, 1)) per 1,000 words)"
$reason = "\b(i|he|she|you) (think|thinks|thought|figure|figures|figured|work out|works out|worked out|reason|reasons|reasoned|count it off|run the math|ran the math|go over|goes over|went over)\b|\bso (that|this) means\b|\bwhich means\b"
$rc = ([regex]::Matches($narr, $reason, 'IgnoreCase')).Count
"Reasoning markers in narration: $rc  ($([math]::Round($rc / $per1k, 1)) per 1,000 words; a high count often means the POV character explains what the listener can see)"

# Sentence starts
$sentences = [regex]::Split($narr, '(?<=[.!?])\s+') | Where-Object { $_ -match '[A-Za-z]' }
$total = [math]::Max(1, $sentences.Count)
switch ($Pov) {
  'first'  { $rx = '^\s*I\b' ; $label = '"I"' }
  'second' { $rx = '^\s*You\b' ; $label = '"You"' }
  'third'  { $rx = if ($PovCharacter) { "^\s*(He|She|They|$([regex]::Escape($PovCharacter)))\b" } else { '^\s*(He|She|They)\b' } ; $label = 'the POV name or pronoun' }
}
$starts = @($sentences | Where-Object { $_ -match $rx }).Count
"Narration sentences starting with ${label}: $starts of $total ($([math]::Round(100 * $starts / $total)) percent)"
""

# 3. POV-specific
if ($Pov -eq 'second') {
  $iNarr = ([regex]::Matches($narr, "\bI\b")).Count
  "Second person: 'I' in narration $iNarr (should be near zero unless the narrator is a character speaking to you)"
}
if ($Pov -eq 'first') {
  $otherMind = "\b(he|she|they|it) (thinks|thought|wants|wanted|feels|felt|knows|knew|decides|decided|realizes|realized|wonders|wondered)\b"
  $om = [regex]::Matches($narr, $otherMind, 'IgnoreCase')
  "First person: statements about another mind: $($om.Count) (each must be a guess from what the narrator saw, or something he was told)"
}
if ($Pov -eq 'third') {
  $mind = "\b([A-Z][a-z]+) (thinks|thought|wonders|wondered|feels|felt|knows|knew|realizes|realized|decides|decided|remembers|remembered)\b"
  $byName = @{}
  foreach ($m in [regex]::Matches($narr, $mind)) {
    $n = $m.Groups[1].Value
    if ($n -match '^(He|She|They|It|The|Then|When|Now|But|And)$') { continue }
    if ($byName.ContainsKey($n)) { $byName[$n]++ } else { $byName[$n] = 1 }
  }
  "Third person: inner-state verbs by name (more than one name in one scene can mean head-hopping):"
  if ($byName.Count) { $byName.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object { "  {0} {1}" -f $_.Key, $_.Value } } else { "  none" }
}

# Tense drift (narration only)
$presentRx = "\b(is|are|says|goes|comes|looks|turns|takes|has|does|walks|runs|stands|sits|holds|moves|steps|lifts|sees|hears)\b"
$pastRx = "\b(was|were|said|went|came|looked|turned|took|had|did|walked|ran|stood|sat|held|moved|stepped|lifted|saw|heard)\b"
$pr = ([regex]::Matches($narr, $presentRx, 'IgnoreCase')).Count
$pa = ([regex]::Matches($narr, $pastRx, 'IgnoreCase')).Count
$tot = [math]::Max(1, $pr + $pa)
"Tense in narration: present $pr, past $pa"
if ($Tense -eq 'present' -and $pa / $tot -gt 0.3) { "  <- a lot of past tense for a present-tense story; check for drift (memory and backstory are fine)" }
if ($Tense -eq 'past' -and $pr / $tot -gt 0.3) { "  <- a lot of present tense for a past-tense story; check for drift" }
""

# 4. Scene openers that start with a clock time
$timeRx = "^(at )?((one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|noon|midnight)\b[^.]{0,30}\b(in the (morning|afternoon|evening|night)|o'clock|thirty|forty|fifteen|twenty|a\.m|p\.m)|(one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve)[- ](oh|ten|fifteen|twenty|thirty|forty|fifty)[a-z-]*)"
$timed = @($paras | Where-Object { $_.Trim().ToLower() -match $timeRx })
"Paragraphs that open on a clock time: $($timed.Count)" + $(if ($timed.Count -gt 2) { "  <- a fixed scene opener; vary how scenes start (audio.md)" } else { "" })
""

# 5. Planner labels and stock phrases
$labels = [regex]::Matches($narr, "\b(?:the |a )?([a-z]{3,}) ([A-H])\b(?!')")
"Possible planner labels (a word followed by a capital letter): $($labels.Count)" + $(if ($labels.Count) { "  e.g. " + (($labels | Select-Object -First 4 | ForEach-Object { $_.Value.Trim() }) -join ', ') } else { "" })
$stockFile = Join-Path $PSScriptRoot 'stock-phrases.txt'
if (Test-Path $stockFile) {
  $hits = @()
  foreach ($line in [IO.File]::ReadAllLines($stockFile)) {
    $l = $line.Trim(); if (-not $l -or $l.StartsWith('#')) { continue }
    $c = ([regex]::Matches($text, $l, 'IgnoreCase')).Count
    if ($c -gt 0) { $hits += "  $c x  /$l/" }
  }
  "Stock phrases from stock-phrases.txt: $($hits.Count) kinds"
  $hits
}
""

# 6. Chosen numbers
$numWords = 'zero|one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|thirteen|fourteen|fifteen|sixteen|seventeen|eighteen|nineteen|twenty|thirty|forty|fifty|sixty|seventy|eighty|ninety'
$units = @{zero=0;one=1;two=2;three=3;four=4;five=5;six=6;seven=7;eight=8;nine=9;ten=10;eleven=11;twelve=12;thirteen=13;fourteen=14;fifteen=15;sixteen=16;seventeen=17;eighteen=18;nineteen=19;twenty=20;thirty=30;forty=40;fifty=50;sixty=60;seventy=70;eighty=80;ninety=90}
$nonRound = @{}
foreach ($m in [regex]::Matches($text.ToLower(), "\b(twenty|thirty|forty|fifty|sixty|seventy|eighty|ninety)[- ](one|two|three|four|six|seven|eight|nine)\b")) {
  $v = $units[$m.Groups[1].Value] + $units[$m.Groups[2].Value]
  if ($nonRound.ContainsKey($v)) { $nonRound[$v]++ } else { $nonRound[$v] = 1 }
}
foreach ($m in [regex]::Matches($text, "\b\d+\b")) { $v = [int]$m.Value; if ($v -gt 20 -and $v % 5 -ne 0 -and $v -lt 100) { if ($nonRound.ContainsKey($v)) { $nonRound[$v]++ } else { $nonRound[$v] = 1 } } }
"Non-round two-digit numbers (chosen numbers should vary and fit the situation; see style.md):"
if ($nonRound.Count) { $nonRound.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object { "  {0} x{1}" -f $_.Key, $_.Value } } else { "  none" }
if ($Previous.Count -gt 0) {
  $skip = '\\(References|drafting|Scrapped|backup|Old drafts|research_notes|reports)\\'
  $files = @()
  foreach ($p in $Previous) {
    if (Test-Path $p -PathType Container) { $files += Get-ChildItem $p -Recurse -File -Filter *.txt | Where-Object { $_.FullName -notmatch $skip -and $_.FullName -ne $chapPath } }
    elseif (Test-Path $p) { $files += Get-Item $p }
  }
  $earlier = @{}
  foreach ($f in $files) {
    $t = [IO.File]::ReadAllText($f.FullName).ToLower()
    foreach ($m in [regex]::Matches($t, "\b(twenty|thirty|forty|fifty|sixty|seventy|eighty|ninety)[- ](one|two|three|four|six|seven|eight|nine)\b")) {
      $v = $units[$m.Groups[1].Value] + $units[$m.Groups[2].Value]
      if ($earlier.ContainsKey($v)) { $earlier[$v]++ } else { $earlier[$v] = 1 }
    }
  }
  $again = $nonRound.Keys | Where-Object { $earlier.ContainsKey($_) -and $earlier[$_] -ge 2 }
  if ($again) { "  Also common in earlier chapters: " + (($again | ForEach-Object { "$_ (earlier x$($earlier[$_]))" }) -join ', ') }
}
""

# 7. Telling patterns (counts to judge by ear)
$logic = 0
foreach ($p in $paras) {
  $np = Strip-Quotes $p
  if (([regex]::Matches($np, "\b(because|so|which means|that means|therefore|if|then)\b", 'IgnoreCase')).Count -ge 3) { $logic++ }
}
"Narration paragraphs with 3+ logic words (reasoning spelled out): $logic"
$fore = ([regex]::Matches($narr, "\blittle did\b|\bwould later\b|\bwould never know\b|\bunbeknownst\b|\byears later\b", 'IgnoreCase')).Count
"Foreknowledge phrases: $fore" + $(if ($fore -and ($Pov -ne 'first' -or $Tense -eq 'present')) { "  <- breaks a close or present-tense POV" } else { "" })
$recap = ([regex]::Matches($narr, "\bin other words\b|\bto sum up\b|\bas i said\b|\bwhich means that\b|\bin short\b", 'IgnoreCase')).Count
"Recap phrases: $recap"
$emo = ([regex]::Matches($narr, "\b(i|he|she|you|they) (feel|feels|felt) (afraid|scared|angry|sad|happy|relieved|nervous|guilty|ashamed|calm)\b|\ba (wave|surge|flash|pang) of\b", 'IgnoreCase')).Count
"Named emotions: $emo"

# Choppy runs: 3+ consecutive narration paragraphs of one short sentence
$choppy = 0; $run = 0
foreach ($p in $paras) {
  $t = $p.Trim()
  if ($t -notmatch '"' -and $t.Length -le 60 -and ([regex]::Matches($t, '[.!?]')).Count -le 1) { $run++ } else { if ($run -ge 3) { $choppy++ }; $run = 0 }
}
if ($run -ge 3) { $choppy++ }
"Runs of 3+ one-line narration paragraphs (choppy by ear; join linked thoughts): $choppy"

# Repeated beat verbs within 6 paragraphs
$beatRx = "\b(nod|nods|nodded|shake|shakes|shook|shrug|shrugs|shrugged|sigh|sighs|sighed|smile|smiles|smiled|swallow|swallows|swallowed|dips|lifts|settles)\b"
$beatHits = 0
for ($i = 0; $i -lt $paras.Count; $i++) {
  $a = [regex]::Matches((Strip-Quotes $paras[$i]), $beatRx, 'IgnoreCase') | ForEach-Object { $_.Value.ToLower() }
  if (-not $a) { continue }
  for ($j = $i + 1; $j -lt [math]::Min($paras.Count, $i + 6); $j++) {
    $b = [regex]::Matches((Strip-Quotes $paras[$j]), $beatRx, 'IgnoreCase') | ForEach-Object { $_.Value.ToLower() }
    if ($b | Where-Object { $a -contains $_ }) { $beatHits++; break }
  }
}
"Same beat verb again within 6 paragraphs: $beatHits times"
$aboutN = ([regex]::Matches($narr, "\babout (a |an |one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|twenty|thirty|forty|fifty|sixty|seventy|eighty|ninety|hundred|half)", 'IgnoreCase')).Count
"'About' before a number in narration: $aboutN ($([math]::Round($aboutN * 10 / $per1k, 1)) per 10,000 words; hedge only when the character is unsure)"
