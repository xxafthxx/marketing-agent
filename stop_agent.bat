@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (echo Run setup.bat first. & pause & exit /b 1)
".venv\Scripts\python.exe" -m agent stop
set "stop_result=%errorlevel%"
pause
exit /b %stop_result%
