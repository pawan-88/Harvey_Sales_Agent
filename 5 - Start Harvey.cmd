@echo off
title Harvey - starting up
set PYTHONUTF8=1
chcp 65001 >nul
cd /d "%USERPROFILE%\harvey"
call .venv\Scripts\activate.bat
echo.
echo  Adding the job-board finder (finds companies hiring AUTOSAR / embedded engineers)...
python -m pip install --quiet python-jobspy > "%~dp0step5-log.txt" 2>&1
echo  Turning on the free buying signals...
sellbird signals --confirm free >> "%~dp0step5-log.txt" 2>&1
echo  Starting the dashboard...
start "Harvey dashboard - keep this open" /min cmd /k "cd /d %USERPROFILE%\harvey && call .venv\Scripts\activate.bat && sellbird dashboard"
timeout /t 10 /nobreak >nul
for /f "delims=" %%u in ('sellbird dashboard --url') do start "" "%%u"
echo  Starting Harvey's engine...
start "Harvey engine - keep this open" /min cmd /k "cd /d %USERPROFILE%\harvey && call .venv\Scripts\activate.bat && sellbird run >> data\sellbird.log 2>&1"
echo.
echo  Harvey is running. Two small windows were added to your taskbar:
echo    - Harvey dashboard  and  - Harvey engine.  Keep them open while Harvey works.
echo  The dashboard has opened in your browser.
echo.
pause
