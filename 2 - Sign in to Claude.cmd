@echo off
title Harvey setup - step 2 (sign in to Claude)
set "PATH=%USERPROFILE%\.local\bin;%PATH%"
cd /d "%USERPROFILE%"
echo.
echo  Claude Code will open now. Sign in with your Claude Pro or Max account.
echo  (Pick "Claude account with subscription" if it asks how to sign in.)
echo  When you see the Claude chat prompt, type  /exit  and press Enter.
echo.
pause
claude
echo.
echo  Checking that Harvey can use Claude...
claude -p "Reply with just the word OK" > "%~dp0step2-check.txt" 2>&1
type "%~dp0step2-check.txt"
echo.
echo  Step 2 finished. You can close this window.
pause
