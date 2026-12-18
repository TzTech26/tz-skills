# Finds places where the story's notes leak onto the page (prose.md rule 24), with line numbers:
#   1. phrases the chapter shares word for word with the notes in References\
#   2. narration that explains what something was built, meant or arranged to do
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File notes-echo.ps1 -Chapter "<chapter.txt>" -Notes "<story>\References" [-NGram 4]
# Every hit is a place to look. A shared phrase can be fine (a name, a plain fact). The question each time:
# would the POV character notice this now, and would anyone present know or think the reason?
param(
  [Parameter(Mandatory=$true)][string]$Chapter,
  [Parameter(Mandatory=$true)][string]$Notes,
  [int]$NGram = 4
)

$chapPath = (Resolve-Path $Chapter).Path
$lines = [IO.File]::ReadAllLines($chapPath)

$stop = @{}
foreach ($s in "the a an and or but of to in on at by for with from as is was are were be been it its he she they you i we his her their your my our him them me us that this there then than so if not no do does did have has had into out up down over just what who when where how all one".Split(' ')) { $stop[$s] = 1 }

function Get-Words([string]$t) {
  $w = New-Object System.Collections.Generic.List[string]
  foreach ($m in [regex]::Matches($t.ToLower(), "[a-z']+")) { $v = $m.Value.Trim("'"); if ($v) { $w.Add($v) } }
  return ,$w
}

# 1. Phrases shared with the notes
$noteFiles = @(Get-ChildItem $Notes -Recurse -File -Include *.md, *.txt -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\drafting\\' })
$noteGrams = @{}
foreach ($f in $noteFiles) {
  $w = Get-Words ([IO.File]::ReadAllText($f.FullName))
  for ($i = 0; $i -le $w.Count - $NGram; $i++) {
    $slice = $w.GetRange($i, $NGram)
    $content = 0; foreach ($x in $slice) { if (-not $stop.ContainsKey($x)) { $content++ } }
    if ($content -lt 3) { continue }
    $g = [string]::Join(' ', $slice)
    if (-not $noteGrams.ContainsKey($g)) { $noteGrams[$g] = $f.Name }
  }
}

$hits = New-Object System.Collections.Generic.List[string]
$seen = @{}
for ($n = 0; $n -lt $lines.Count; $n++) {
  $w = Get-Words $lines[$n]
  for ($i = 0; $i -le $w.Count - $NGram; $i++) {
    $g = [string]::Join(' ', $w.GetRange($i, $NGram))
    if ($noteGrams.ContainsKey($g) -and -not $seen.ContainsKey("$n|$($noteGrams[$g])")) {
      $seen["$n|$($noteGrams[$g])"] = 1
      $hits.Add(("  line {0}: '{1}'  (from {2})" -f ($n + 1), $g, $noteGrams[$g]))
    }
  }
}
"== Notes on the page: $([IO.Path]::GetFileName($chapPath))   ($($noteFiles.Count) note files checked)"
"Phrases shared word for word with the notes: $($hits.Count)" + $(if ($hits.Count) { "  (is each one something the POV character would notice now?)" } else { "" })
$hits | Select-Object -First 25

# 2. Purpose explained in narration (speech is skipped: a character may say a reason they know)
$purpose = '\b(designed|built|made|meant|installed|placed|put (there|in|up)|set up|chosen|engineered|intended|added) (to|so|for the purpose)\b|\bin order to\b|\bso (that )?(no|nobody|no one|nothing|none)\b|\b(the|its|their) (purpose|point|reason) (was|is|being)\b|\bto (keep|block|stop|prevent|hide|avoid|shield|protect) [\w ]{1,25} (from|out of)\b|\b(built|made|designed|done|arranged|set up|laid out|kept) (that way|this way|like that|like this) (so|to|for)\b|\bso (?!(hard|close|fast|much|many|loud|tight|far|long|bad|badly|well|quick|quickly|high|low|deep|heavy|big|small|thick|thin|cold|hot|tired|bright|dark|full|sure)\b)(that )?[\w ]{0,40}\b(cannot|can\x27t|could not|couldn\x27t|won\x27t|would not|wouldn\x27t)\b|\b(is|was|are|were|that\x27s|it\x27s) (there |all )?(to|so as to) (block|avoid|prevent|hide|stop|keep|foil|defeat|fool)\b'
$ph = @()
for ($n = 0; $n -lt $lines.Count; $n++) {
  $narr = [regex]::Replace($lines[$n], '"[^"]*"', ' ')
  foreach ($m in [regex]::Matches($narr, $purpose, 'IgnoreCase')) { $ph += "  line $($n + 1): $($m.Value.Trim())" }
}
""
"Narration that explains a purpose or reason: $($ph.Count)" + $(if ($ph.Count) { "  (does anyone present know this reason and think it right now?)" } else { "" })
$ph | Select-Object -First 15
