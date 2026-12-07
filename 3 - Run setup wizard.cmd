@echo off
title Harvey setup - step 3 (setup wizard)
set "PATH=%USERPROFILE%\.local\bin;%PATH%"
set PYTHONUTF8=1
chcp 65001 >nul
cd /d "%USERPROFILE%\harvey"
call .venv\Scripts\activate.bat
sellbird setup
echo.
echo  Step 3 finished. You can close this window.
pause
