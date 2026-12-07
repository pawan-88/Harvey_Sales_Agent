@echo off
title Harvey setup - step 4 (connect Microsoft 365 email)
set PYTHONUTF8=1
chcp 65001 >nul
cd /d "%USERPROFILE%\harvey"
call .venv\Scripts\activate.bat
echo.
echo  A Microsoft sign-in page will open in your browser.
echo  Sign in as pavan.sanap@karnex.in and click Accept.
echo.
pause
sellbird microsoft auth
echo.
echo  Testing the connection...
sellbird microsoft test > "%~dp0step4-test.txt" 2>&1
type "%~dp0step4-test.txt"
echo.
echo  Step 4 finished. You can close this window.
pause
