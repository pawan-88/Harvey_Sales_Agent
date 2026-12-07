# Saves a TinyFish (free web search) key into Harvey's settings file (.env).
$envFile = Join-Path $env:USERPROFILE 'harvey\.env'
Write-Host ""
Write-Host " Paste your TinyFish API key below (right-click to paste), then press Enter." -ForegroundColor Cyan
Write-Host " The key will not be shown on screen." -ForegroundColor Cyan
$sec = Read-Host -AsSecureString " TinyFish key"
$key = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)).Trim()
if (-not $key) { Write-Host " No key entered. Nothing changed." -ForegroundColor Yellow; Read-Host " Press Enter to close"; exit }
$lines = @()
if (Test-Path $envFile) { $lines = Get-Content $envFile | Where-Object { $_ -notmatch '^TINYFISH_API_KEY=' } }
$lines += "TINYFISH_API_KEY=$key"
[IO.File]::WriteAllLines($envFile, [string[]]$lines, (New-Object System.Text.UTF8Encoding($false)))
Write-Host ""
Write-Host " Saved. Now restart Harvey: in the dashboard go to Set up > Engine," -ForegroundColor Green
Write-Host " click Stop Sellbird, then Start Sellbird." -ForegroundColor Green
Read-Host " Press Enter to close"
