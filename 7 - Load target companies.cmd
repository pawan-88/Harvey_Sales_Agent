@echo off
title Harvey - load target companies
set PYTHONUTF8=1
chcp 65001 >nul
cd /d "%USERPROFILE%\harvey"
echo.
echo  Adding your target companies to Harvey (this emails nobody)...
echo.
".venv\Scripts\python.exe" "%~dp0load_targets.py" "%~dp0targets.csv"
echo.
echo  Done. Harvey will look for the right people at these companies on its next runs.
pause
