# Lists places in a chapter that often sound unnatural, with line numbers. Rules: references/prose.md, 21 and 26 to 28.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File talk-check.ps1 -Chapter "<file>" [-Names "<name>,<name>"] [-Narrator "<name>"]
# Every hit is a place to look, not an error, and it misses some. It cannot hear whether a line sounds natural.
# Someone has to read for that. Leave -Narrator out for a third-person story.
param(
  [Parameter(Mandatory=$true)][string]$Chapter,
  [string]$Names = '',
  [string]$Narrator = '',
  [int]$ThinkWords = 60
)
$path = (Resolve-Path -LiteralPath $Chapter).Path
$raw = [IO.File]::ReadAllText($path) -replace "[\u201C\u201D]", '"' -replace "[\u2018\u2019]", "'"
$lines = $raw -split "\r?\n"
# Speech becomes a same-length blank, so positions in the line stay right.
function Remove-Speech([string]$t) { [regex]::Replace($t, '"[^"]*("|$)', { param($m) '|' + (' ' * ($m.Length - 1)) }) }
function Measure-Words([string]$t) { [regex]::Matches($t, "[A-Za-z']+").Count }
$narr = @($lines | ForEach-Object { Remove-Speech $_ })
$known = @($Names -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$total = Measure-Words $raw
"== $([IO.Path]::GetFileName($path))   Words: $total"

""
"1. Objects that act as if they think"
$people = 'man|woman|boy|girl|kid|guy|men|women|people|person|one|other|others|lady|ladies|deputy|deputies|officer|sheriff|police|cop|driver|owner|boss|guard|cook|doctor|nurse|teacher|brother|sister|mother|father|mom|dad|wife|wives|husband|son|daughter|uncle|aunt|friend|buddy|buddies|neighbor|stranger|state|town|company|crowd|family|judge|king|queen|captain|soldier|pilot|clerk|dog|cat|horse|animal|creature|bird|fish|everyone|everybody|anyone|rest|two|three|four|five|voice|team|crew'
$verbs = "wants?|wanted|decides?|decided|means? to|refuses?|refused|thinks|thought|knows?|knew|prefers?|hopes|hoped|tries to|tried to|insists?|insisted|agrees?|agreed|argues|argued|forgets|forgot|remembers|remembered|minds|complains|complained|gives up|gave up|has other ideas|had other ideas|makes up its mind|(?:doesn't|didn't|don't|does not|did not) (?:want|know|care|mind|think|like|agree)"
$rx = "\b(the|a|an|my|his|her|their|its|your|our|this|that|these|those|every|each)\s+((?:[a-z'-]+\s+){0,2}?)([a-z'-]+)\s+((?:that's [a-z ]{1,30} and |just |only |finally |never |always |still )?)($verbs)\b"
$stop = "\b(i|he|she|they|we|you|it|who|whoever|which|that|and|or|but|as|than|if|when|because|so|what|where|how|had|has|have|nobody|somebody|anybody|everybody|everyone|anyone)\b"
$count = 0
for ($i = 0; $i -lt $narr.Count; $i++) {
  foreach ($m in [regex]::Matches($narr[$i], $rx, 'IgnoreCase')) {
    $noun = $m.Groups[3].Value; $mid = $m.Groups[2].Value
    if ("$mid$noun" -cmatch '[A-Z]') { continue }
    if ($noun -match "'" -or $noun -match "^($people)s?$" -or "$mid$noun" -match $stop) { continue }
    $before = $narr[$i].Substring(0, $m.Index)
    $clause = ($before -split '[.!?,;|]')[-1]
    if ($clause -match "\b($people)s?\b[^.]*\b(in|of|within|from|with|on|at|by|near|across|around)\s+$") { continue }
    $count++; "  line $($i+1): $($m.Value)"
  }
  foreach ($m in [regex]::Matches($narr[$i], "\b[Tt]his one\s+(wants|wanted|knows|knew|decides|decided|thinks|thought)\b")) { $count++; "  line $($i+1): $($m.Value) (person or thing?)" }
}
if (-not $count) { '  none found' }

""
"2. Body fillers, by person (narration only)"
$adv = '(?:just|only|slowly|finally|then|even|both|still)'
$fill = "(scratch(?:es|ed|ing)?|itch(?:es|ed|ing)?|rub(?:s|bed|bing)?|shrug(?:s|ged|ging)?|sigh(?:s|ed|ing)?|nod(?:s|ded|ding)?|swallow(?:s|ed|ing)?|blink(?:s|ed|ing)?|clear(?:s|ed|ing)? (?:my|his|her|their|your) throat)"
$frx = "(?:\b(I|[Hh]e|[Ss]he|[Tt]hey|[Yy]ou|[A-Z][a-z]+)\s+(?:$adv\s+)?|\b(and|then)\s+(?:$adv\s+)?)$fill\b(?!\s+(?:on|off|out)\b)"
$food = '\b(food|water|bite|pill|meat|mouthful|coffee|drink|it down|whole)\b'
$tally = @{}; $where = @{}
for ($i = 0; $i -lt $narr.Count; $i++) {
  foreach ($m in [regex]::Matches($narr[$i], $frx)) {
    $after = $narr[$i].Substring($m.Index + $m.Length); $after = $after.Substring(0, [math]::Min(40, $after.Length))
    $word = $m.Groups[3].Value.ToLower()
    if ($word -like 'swallow*') {
      $same = ($narr[$i].Substring(0, $m.Index) -split '[.!?|]')[-1]
      if ($after -match '^\s+(it|them|him|her|what|the|some)\b' -or $after -match $food -or $same -match '\b(jaws?|teeth|toss\w*|snaps?|snapped|bit|bites?|some of it)\b') { continue }
    }
    $subj = $m.Groups[1].Value; $before = $narr[$i].Substring(0, $m.Index)
    if (-not $subj) {
      $sentence = ($before -split '[.!?|]')[-1]
      $s = [regex]::Match($sentence, "^\s*(?:Then |And |But |So )?(I|He|She|They|You|he|she|they|you|[A-Z][a-z]+)\b")
      if (-not $s.Success) { continue }; $subj = $s.Groups[1].Value
    }
    if ($subj -match '^(The|A|An|It|Then|And|But|So|His|Her|My|Their|Your|This|That|There|When|If|As|No|One)$') { continue }
    if ($subj -ceq 'I') { $who = $(if ($Narrator) { $Narrator } else { 'I' }) }
    elseif ($subj -match '^you$') { $who = 'you' }
    elseif ($subj -match '^(he|she|they)$') {
      $best = -1; $who = $subj.ToLower() + ' (name unclear)'
      foreach ($n in $known) { $p = $before.LastIndexOf($n); if ($p -gt $best) { $best = $p; $who = $n + '?' } }
    } else { $who = $subj }
    $stem = [regex]::Match($word, '^(scratch|itch|rub|shrug|sigh|nod|swallow|blink|clear)').Value
    $key = "$stem / $who"; $tally[$key] = 1 + [int]$tally[$key]; $where[$key] = "$($where[$key]) $($i+1)"
  }
}
if ($tally.Count) { $tally.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object { "  $($_.Key): $($_.Value)   lines$($where[$_.Key])" } } else { '  none found' }

""
"3. Long narration before the next spoken line, after a question ($ThinkWords+ words)"
$paras = @(); for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i].Trim()) { $paras += ,@(($i+1), $lines[$i]) } }
$count = 0
for ($i = 0; $i -lt $paras.Count; $i++) {
  if ($paras[$i][1] -notmatch '"') { continue }
  $isQ = $paras[$i][1] -match '\?"[^"]*$'
  $w = Measure-Words (($paras[$i][1] -split '"')[-1]); $j = $i + 1
  while ($j -lt $paras.Count -and $paras[$j][1] -notmatch '"') { $w += Measure-Words $paras[$j][1]; $j++ }
  if ($j -ge $paras.Count) { break }
  $w += Measure-Words (($paras[$j][1] -split '"')[0])
  if (($isQ -and $w -ge $ThinkWords)) { $count++; "  line $($paras[$i][0]): $w words" }
}
if (-not $count) { '  none found' }

""
"4. Comparisons"
$sim = 0; foreach ($l in $narr) { $sim += [regex]::Matches($l, '\b(like (a|an|the|some|somebody|someone|something|he|she|it|they|I|you)|as if|as though|the way (a|an|you|someone|somebody|people))\b', 'IgnoreCase').Count }
"  $sim in narration, $([math]::Round($sim * 1000 / [math]::Max(1,$total), 1)) per 1,000 words"

""
"5. Two-word props that keep coming back (is each one doing something every time?)"
$skip = "\b(time|that|with|from|into|over|onto|when|then|they|have|been|were|just|back|down|only|what|where|there|like|than|their|this|and|goes|comes|looks|says|said|asks|last|next|same|other|whole|first|second|third|left|right|hand|hands|side|sides|north|south|east|west)\b|\b(went|came|come|gives|gave|shut|open|above|below|beside|around|behind|under|until|while|again|zipped|moves|moved|turns|turned|stops|stopped|starts|started|takes|took|falls|fell|holds|held|does|would|could|will)$"
$props = @{}
for ($i = 0; $i -lt $lines.Count; $i++) {
  foreach ($m in [regex]::Matches($lines[$i].ToLower(), "\b(?:the|those|that|a|an|his|her|my)\s+([a-z-]{4,}\s+[a-z-]{4,})\b")) {
    $k = $m.Groups[1].Value; if ($k -match $skip) { continue }
    if (-not $props.ContainsKey($k)) { $props[$k] = @() }; $props[$k] += ($i+1)
  }
}
$hits = $props.GetEnumerator() | Where-Object { $_.Value.Count -ge 3 } | Sort-Object { $_.Value.Count } -Descending | Select-Object -First 8
if ($hits) { $hits | ForEach-Object { "  $($_.Key): $($_.Value.Count)   lines $($_.Value -join ' ')" } } else { '  none found' }
