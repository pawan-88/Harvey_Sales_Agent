# Harvey (Sellbird) setup - step 1: install Python, Git, Claude Code, then download and install Harvey.
$ErrorActionPreference = 'Continue'
$log = Join-Path $PSScriptRoot 'step1-log.txt'
Start-Transcript -Path $log -Force | Out-Null

function Refresh-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
}
function Have($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }
function Find-Python {
  foreach ($v in '3.13','3.12','3.11') {
    try { $p = & py "-$v" -c "import sys;print(sys.executable)" 2>$null; if ($LASTEXITCODE -eq 0 -and $p) { return "$p".Trim() } } catch {}
  }
  foreach ($d in 'Python313','Python312','Python311') {
    foreach ($base in (Join-Path $env:LOCALAPPDATA 'Programs\Python'), 'C:\Program Files') {
      $c = Join-Path $base "$d\python.exe"; if (Test-Path $c) { return $c }
    }
  }
  return $null
}
function Find-Git {
  if (Have git) { return 'git' }
  foreach ($c in 'C:\Program Files\Git\cmd\git.exe', (Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe')) { if (Test-Path $c) { return $c } }
  return $null
}

Write-Host ""
Write-Host "==== 1/5  Python ====" -ForegroundColor Cyan
$py = Find-Python
if ($py) { Write-Host "Python already installed: $py" }
else {
  Write-Host "Installing Python 3.13 (just for your user, no admin needed)..."
  winget install -e --id Python.Python.3.13 --scope user --source winget --accept-package-agreements --accept-source-agreements
  Refresh-Path
  $py = Find-Python
}
if (-not $py) { Write-Host "RESULT: FAILED_PYTHON" -ForegroundColor Red; Stop-Transcript; Read-Host "Press Enter to close"; exit 1 }
& $py --version

Write-Host ""
Write-Host "==== 2/5  Git ====" -ForegroundColor Cyan
$git = Find-Git
if ($git) { Write-Host "Git already installed." }
else {
  Write-Host "Installing Git. Windows may ask 'Allow this app to make changes?' - click Yes."
  winget install -e --id Git.Git --source winget --accept-package-agreements --accept-source-agreements
  Refresh-Path
  $git = Find-Git
}
if (-not $git) { Write-Host "RESULT: FAILED_GIT" -ForegroundColor Red; Stop-Transcript; Read-Host "Press Enter to close"; exit 1 }
& $git --version

Write-Host ""
Write-Host "==== 3/5  Claude Code ====" -ForegroundColor Cyan
$localBin = Join-Path $env:USERPROFILE '.local\bin'
if ((Have claude) -or (Test-Path (Join-Path $localBin 'claude.exe'))) { Write-Host "Claude Code already installed." }
else {
  Write-Host "Installing Claude Code from claude.ai..."
  try { Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression } catch { Write-Host "Claude Code installer error: $_" }
}
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
if ((Test-Path $localBin) -and ($userPath -notlike "*$localBin*")) {
  [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ';' + $localBin), 'User')
  Write-Host "Added $localBin to your PATH."
}
Refresh-Path
if (Have claude) { & claude --version } else { Write-Host "RESULT: WARN_CLAUDE_NOT_FOUND" -ForegroundColor Yellow }

Write-Host ""
Write-Host "==== 4/5  Download Harvey ====" -ForegroundColor Cyan
$dest = Join-Path $env:USERPROFILE 'harvey'
if (Test-Path (Join-Path $dest '.git')) { Write-Host "Harvey is already downloaded at $dest" }
else {
  & $git clone https://github.com/ethanplusai/harvey.git $dest
  if ($LASTEXITCODE -ne 0) { Write-Host "RESULT: FAILED_CLONE" -ForegroundColor Red; Stop-Transcript; Read-Host "Press Enter to close"; exit 1 }
}

Write-Host ""
Write-Host "==== 5/5  Install Harvey's parts (a few minutes) ====" -ForegroundColor Cyan
$venvPy = Join-Path $dest '.venv\Scripts\python.exe'
if (-not (Test-Path $venvPy)) { & $py -m venv (Join-Path $dest '.venv') }
& $venvPy -m pip install --upgrade pip
& $venvPy -m pip install -e $dest
if ($LASTEXITCODE -ne 0) { Write-Host "RESULT: FAILED_PIP" -ForegroundColor Red; Stop-Transcript; Read-Host "Press Enter to close"; exit 1 }
& $venvPy -m playwright install chromium
$sb = Join-Path $dest '.venv\Scripts\sellbird.exe'
if (Test-Path $sb) { & $sb --help | Select-Object -First 5; Write-Host ""; Write-Host "RESULT: ALL_DONE" -ForegroundColor Green }
else { Write-Host "RESULT: FAILED_SELLBIRD_MISSING" -ForegroundColor Red }
Stop-Transcript | Out-Null
Write-Host ""
Write-Host "Step 1 finished. You can close this window." -ForegroundColor Green
Read-Host "Press Enter to close"
