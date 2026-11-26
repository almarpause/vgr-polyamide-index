# Register the Polyamide Index report run with Windows Task Scheduler:
# the SECOND MONDAY of February, May, August and November at 07:00 (quarterly).
# Runs the full pipeline (build index -> dashboard -> report -> email + LinkedIn
# package for the configured recipients).
#
# UNATTENDED: runs as SYSTEM with highest privileges, whether or not you are
# logged on. MUST be run from an ELEVATED (Run as administrator) PowerShell:
#   powershell -ExecutionPolicy Bypass -File register_schedule.ps1
#
# To run under YOUR account instead (e.g. if SMTP/network needs your profile),
# pass -CurrentUser (schtasks uses an interactive token, no stored password;
# the task then runs on those mornings when you are logged on):
#   powershell -ExecutionPolicy Bypass -File register_schedule.ps1 -CurrentUser

param([switch]$CurrentUser)

$ErrorActionPreference = "Stop"
$bat  = Join-Path $PSScriptRoot "run_monthly.bat"
$task = "PolyamideIndexQuarterly"

if (-not (Test-Path $bat)) { throw "run_monthly.bat not found next to this script" }
Write-Host "runner : $bat"
Write-Host "task   : $task  (QUARTERLY: 2nd Monday of Feb/May/Aug/Nov, 07:00)"

# Wrap the runner path in quotes only if it contains a space (schtasks /TR needs
# the whole command quoted when it has spaces; this path normally has none).
$tr = if ($bat -match '\s') { '"' + $bat + '"' } else { $bat }

# Quarterly = MONTHLY trigger, SECOND weekday-of-month, Monday, in four months.
$sched = @("/SC","MONTHLY","/MO","SECOND","/D","MON","/M","FEB,MAY,AUG,NOV","/ST","07:00")

if ($CurrentUser) {
  # Interactive token: no password stored; runs whether invoked now or on schedule
  # when you are logged on, under your profile.
  schtasks /Create @sched /TN $task /TR $tr /RL HIGHEST /RU $env:USERNAME /IT /F
} else {
  # SYSTEM: no stored password, but requires an elevated shell to create.
  schtasks /Create @sched /TN $task /TR $tr /RU SYSTEM /RL HIGHEST /F
}

if ($LASTEXITCODE -ne 0) {
  Write-Warning "Create failed (exit $LASTEXITCODE). For the SYSTEM task you must be in an ELEVATED PowerShell (Run as administrator). Or retry with -CurrentUser."
  exit $LASTEXITCODE
}

Write-Host ""
Write-Host "Registered '$task' - 2nd Monday of Feb/May/Aug/Nov at 07:00. Verify with:"
Write-Host "  schtasks /Query /TN $task /V /FO LIST"
Write-Host "Trigger a real run now (builds AND sends the report) with:"
Write-Host "  schtasks /Run /TN $task"
Write-Host ""
Write-Host "NOTE: if the old monthly task still exists, remove it:"
Write-Host "  schtasks /Delete /TN PolyamideIndexMonthly /F"
