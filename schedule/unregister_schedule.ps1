# Remove the Polyamide Index report scheduled task(s).
#   powershell -ExecutionPolicy Bypass -File unregister_schedule.ps1
# Deletes the current quarterly task and, if present, the retired monthly one.
$ErrorActionPreference = "Continue"
foreach ($task in @("PolyamideIndexQuarterly","PolyamideIndexMonthly")) {
  schtasks /Query /TN $task >$null 2>&1
  if ($LASTEXITCODE -eq 0) {
    schtasks /Delete /TN $task /F
    if ($LASTEXITCODE -eq 0) { Write-Host "Deleted '$task'." }
    else { Write-Warning "Delete of '$task' failed (exit $LASTEXITCODE). You may need an elevated shell for a SYSTEM task." }
  }
}
