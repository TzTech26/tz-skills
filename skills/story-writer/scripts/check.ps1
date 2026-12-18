# Mechanical checks for a chapter written for text-to-speech listening.
# Usage:
#   powershell -File check.ps1 -Chapter "<chapter.txt>" [-Previous "<story folder or chapter files>"] [-WordsPerMinute 285] [-StrictHyphens] [-NGram 5]
# Reports: word count and listening minutes, symbols the voice handles badly, narration tics,
# phrases repeated inside the chapter, and phrases this chapter shares with earlier chapters.
param(
  [Parameter(Mandatory=$true)][string]$Chapter,
  [string[]]$Previous = @(),
  [int]$WordsPerMinute = 285,
  [ValidateSet("serial","short")][string]$Book = "serial",
  [int]$NGram = 5,
  [switch]$StrictHyphens
)

$chapPath = (Resolve-Path $Chapter).Path
$text = [IO.File]::ReadAllText($chapPath)
$lines = $text -split "`r?`n"

function Get-Words([string]$t) {
  $ms = [regex]::Matches($t.ToLower(), "[a-z']+")
  $w = New-Object System.Collections.Generic.List[string]
  foreach ($m in $ms) { $v = $m.Value.Trim("'"); if ($v) { $w.Add($v) } }
  return ,$w
}

$stop = @{}
foreach ($s in "the a an and or but of to in on at by for with from as is was are were be been it its it's he she they you i we his her their your my our him them me us that this there then than so if not no do does did have has had into out up down over just what who when where how all one".Split(' ')) { $stop[$s] = 1 }

function Get-Grams($words, [int]$n) {
  $d = New-Object 'System.Collections.Generic.Dictionary[string,int]'
  for ($i = 0; $i -le $words.Count - $n; $i++) {
    $slice = $words.GetRange($i, $n)
    $content = 0; foreach ($x in $slice) { if (-not $stop.ContainsKey($x)) { $content++ } }
    if ($content -lt 2) { continue }
    $g = [string]::Join(' ', $slice)
    if ($d.ContainsKey($g)) { $d[$g]++ } else { $d[$g] = 1 }
  }
  return ,$d
}

$words = Get-Words $text
$wc = $words.Count
"== $([IO.Path]::GetFileName($chapPath))"
"Words: $wc   Minutes at $WordsPerMinute wpm: $([math]::Round($wc / $WordsPerMinute, 1))   (target $(if ($Book -eq "short") { "15 to 25, aim 20" } else { "25 to 45, aim 35" }))"
""

# 1. Symbols the voice reads badly
$pattern = if ($StrictHyphens) { '[-–—…;:()\[\]0-9*#_~]' } else { '(\s-+\s|--|[–—…;:()\[\]0-9*#_~])' }
$hits = @()
for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($i -lt 2) { continue }  # title lines
  foreach ($m in [regex]::Matches($lines[$i], $pattern)) { $hits += "  line $($i+1): '$($m.Value.Trim())'  ...$($lines[$i].Substring([math]::Max(0,$m.Index-25), [math]::Min(50, $lines[$i].Length - [math]::Max(0,$m.Index-25))))..." }
}
"Symbols (dashes, ellipses, semicolons, colons, brackets, digits, markdown): $($hits.Count)"
$hits | Select-Object -First 30
""

# 2. Narration tics (counted outside quoted speech)
$narr = [regex]::Replace($text, '"[^"\r\n]*"', ' ')
$tics = [ordered]@{
  'for a second / moment / while' = '\bfor a (second|moment|while)\b'
  'at the same moment / time'     = '\bat the same (moment|time)\b'
  'something shifted / the weight of' = '\b(something shifted|the weight of)\b'
  'breath (s)he did not know'     = "\bbreath (he|she|you|i) (didn't|did not) know\b"
  'heart jumps / skips'           = '\bheart (jumps|jumped|skips|skipped)\b'
  'opens mouth then closes'       = '\bopen(s|ed)? (his|her|my|your) mouth\b'
  'negatives (check for narrated absence)' = "\b(nobody|no one) (says|said|moves|moved|answers|answered|speaks|spoke)\b|\b(does|did|do)n't\b|\b(does|did|do) not\b"
  'not X. Y. / it is not X, it is Y' = "\b(it|this|that) (isn't|is not|wasn't|was not)\b[^.]{0,40}\. (it's|it is|it was)\b"
  'very short narration paragraphs' = '(?m)^[^\r\n"]{1,40}\.\s*$'
  'two-beat "It" openings (prose 10)' = '(?m)(^|[.!?] +)It (is|was) [^.!?\r\n]{1,30}[.!?] +It \w+'
  'hidden facts (prose 10)'        = "\bthe technique\b|\bwhen (you|he|she|i|they) (tell|tells|told|explain|explains|explained) (him|her|them|you|me)\b"
}
"Narration tics (outside quotes; counts to judge by hand, not errors):"
foreach ($k in $tics.Keys) {
  $n = ([regex]::Matches($narr, $tics[$k], 'IgnoreCase')).Count
  "  {0,-48} {1}" -f $k, $n
}
$hon = [regex]::Matches($text, "\b[A-Za-z]+[- ](kun|chan|san|sama|senpai|dono)\b|\bsenpai\b", 'IgnoreCase')
"  {0,-48} {1}" -f 'honorifics, whole text (prose 41)', $hon.Count
if ($hon.Count -gt 0) { "    e.g. " + (($hon | Select-Object -First 5 | ForEach-Object { $_.Value }) -join ', ') }
""

# 3. How dialogue is attributed
$tagRx = '"[^"\r\n]*"[,.!?]?\s+(?:(?:[A-Z][a-z]+(?: [A-Z][a-z]+)?|he|she|you|i|they|we|it)\s+)(\w+)|"[^"\r\n]*"[,.!?]?\s+(\w+)\s+(?:[A-Z][a-z]+|he|she|you|i|they)\b'
$verbs = @{}
$speechVerbs = 'says|said|say|asks|asked|ask|shouts|shouted|yells|yelled|whispers|whispered|mutters|muttered|calls|called|answers|answered|replies|replied|snaps|snapped|laughs|laughed|adds|added|tells|told|repeats|repeated|growls|growled|murmurs|murmured|grunts|grunted|sighs|sighed|hisses|hissed|roars|roared|breathes|breathed|offers|offered|admits|admitted|agrees|agreed|insists|insisted|goes on|cuts in'
$quoteLines = 0
foreach ($ln in $lines) { if ($ln -match '"') { $quoteLines++ } }
foreach ($m in [regex]::Matches($text, $tagRx)) {
  $v = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $m.Groups[2].Value }
  $v = $v.ToLower()
  if ($v -match "^($speechVerbs)$") { if ($verbs.ContainsKey($v)) { $verbs[$v]++ } else { $verbs[$v] = 1 } }
}
$saysCount = 0; foreach ($k in 'says','said','say') { if ($verbs.ContainsKey($k)) { $saysCount += $verbs[$k] } }
$tagTotal = 0; foreach ($v in $verbs.Values) { $tagTotal += $v }
"Dialogue attribution: $quoteLines paragraphs with speech, $tagTotal tagged after the quote, says/said: $saysCount"
if ($quoteLines -gt 0) {
  $share = [math]::Round(100 * $saysCount / $quoteLines)
  "  says/said on about $share percent of speech paragraphs" + $(if ($share -gt 35) { "  <- too uniform; mix in action beats, tags before or mid line, delivery verbs, or no tag" } else { "" })
}
"  Tag verbs used: " + (($verbs.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object { "$($_.Key) $($_.Value)" }) -join ', ')
""

# 4. Phrases repeated inside this chapter
$grams = Get-Grams $words $NGram
$inside = $grams.GetEnumerator() | Where-Object { $_.Value -ge 3 } | Sort-Object Value -Descending | Select-Object -First 25
"Phrases ($NGram words) used 3+ times in this chapter:"
if ($inside) { $inside | ForEach-Object { "  {0}x  {1}" -f $_.Value, $_.Key } } else { "  none" }
""

# 5. Phrases shared with earlier chapters
if ($Previous.Count -gt 0) {
  $skip = '\\(References|drafting|Scrapped|backup|before-revision|chapters-backup|Old drafts|Voice Test|research_notes|reports)\\'
  $files = @()
  foreach ($p in $Previous) {
    if (Test-Path $p -PathType Container) {
      $files += Get-ChildItem $p -Recurse -File -Filter *.txt | Where-Object { $_.FullName -notmatch $skip -and $_.FullName -ne $chapPath }
    } elseif (Test-Path $p) { $files += Get-Item $p }
  }
  $seen = New-Object 'System.Collections.Generic.Dictionary[string,System.Collections.Generic.List[string]]'
  foreach ($f in $files) {
    $pw = Get-Words ([IO.File]::ReadAllText($f.FullName))
    $pg = Get-Grams $pw $NGram
    $name = $f.BaseName
    foreach ($g in $pg.Keys) {
      if ($grams.ContainsKey($g)) {
        if (-not $seen.ContainsKey($g)) { $seen[$g] = New-Object System.Collections.Generic.List[string] }
        $seen[$g].Add($name)
      }
    }
  }
  "Phrases shared with earlier chapters ($($files.Count) files checked): $($seen.Count)"
  $seen.GetEnumerator() | Sort-Object { $_.Value.Count } -Descending | Select-Object -First 40 | ForEach-Object {
    $where = ($_.Value | Select-Object -First 3) -join '; '
    "  {0}  [{1} earlier file(s): {2}]" -f $_.Key, $_.Value.Count, $where
  }
  "  (Judge these by hand: a shared stock phrase is fine; a shared image, joke or beat is a repeat.)"
}

# 6. Freshness: is the end of the chapter staler than the start?
# Narration only. Distinct words per 1,000 and repeated 4-word phrases in the first and last thirds.
$narrWords = Get-Words ([regex]::Replace($text, '"[^"\r\n]*"', ' '))
if ($narrWords.Count -ge 1800) {
  $third = [int]($narrWords.Count / 3)
  function Get-Fresh($w) {
    $win = [math]::Min(1000, $w.Count); $distinct = @{}
    for ($i = 0; $i -lt $win; $i++) { $distinct[$w[$i]] = 1 }
    $g = Get-Grams $w 4; $rep = 0; foreach ($v in $g.Values) { if ($v -ge 2) { $rep += $v - 1 } }
    return @([math]::Round($distinct.Count * 1000 / $win), [math]::Round($rep * 1000 / $w.Count, 1))
  }
  $a = Get-Fresh ($narrWords.GetRange(0, $third))
  $b = Get-Fresh ($narrWords.GetRange($narrWords.Count - $third, $third))
  ""
  "Freshness (narration): first third $($a[0]) distinct words per 1,000, $($a[1]) repeated 4-word phrases per 1,000"
  "                       last third  $($b[0]) distinct words per 1,000, $($b[1]) repeated 4-word phrases per 1,000"
  if ($b[0] -lt $a[0] - 15 -or $b[1] -gt $a[1] * 1.5 + 1) { "  <- the end is staler than the start; reread the last third for reused wording and beats" }
}
