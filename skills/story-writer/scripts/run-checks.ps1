# Runs every mechanical check on a chapter in one go: check.ps1, pov-check.ps1, talk-check.ps1, humanize-check.ps1 and notes-echo.ps1.
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File run-checks.ps1 -Chapter "<chapter.txt>" -Pov first|second|third
#       [-Tense present|past] [-Previous "<story folder>"] [-Stories "<stories folder>"] [-Names "<name>,<name>"]
#       [-Narrator "<name>"] [-Book serial|short] [-Notes "<story>\References"] [-Quick]
# -Notes defaults to the References folder inside -Previous, when there is one.
# -Quick runs only the format and length part of check.ps1 (the speed setting).
# Every count is a note to judge by ear. Format hits (symbols, digits, markdown) are the only automatic fixes.
param(
  [Parameter(Mandatory=$true)][string]$Chapter,
  [ValidateSet("first","second","third")][string]$Pov = "third",
  [ValidateSet("present","past")][string]$Tense = "past",
  [string]$Previous = "",
  [string]$Stories = "",
  [string]$Names = "",
  [string]$Narrator = "",
  [ValidateSet("serial","short")][string]$Book = "serial",
  [string]$Notes = "",
  [switch]$Quick
)
$d = $PSScriptRoot
$ps = "powershell"
$common = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File")

$a = @("$d\check.ps1", "-Chapter", $Chapter, "-Book", $Book)
if ($Previous -and -not $Quick) { $a += @("-Previous", $Previous) }
& $ps @common @a
if ($Quick) { exit 0 }

""
$a = @("$d\pov-check.ps1", "-Chapter", $Chapter, "-Pov", $Pov, "-Tense", $Tense)
if ($Narrator) { $a += @("-PovCharacter", $Narrator) }
$prevForPov = $(if ($Stories) { $Stories } else { $Previous })
if ($prevForPov) { $a += @("-Previous", $prevForPov) }
& $ps @common @a

""
$a = @("$d\talk-check.ps1", "-Chapter", $Chapter)
if ($Names) { $a += @("-Names", $Names) }
if ($Narrator -and $Pov -eq "first") { $a += @("-Narrator", $Narrator) }
& $ps @common @a

""
& $ps @common "$d\humanize-check.ps1" -Chapter $Chapter

if (-not $Notes -and $Previous -and (Test-Path (Join-Path $Previous "References"))) { $Notes = Join-Path $Previous "References" }
if ($Notes) { ""; & $ps @common "$d\notes-echo.ps1" -Chapter $Chapter -Notes $Notes }
