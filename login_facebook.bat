@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (echo Run setup.bat first. & pause & exit /b 1)
echo Opening the agent's own Chrome profile. Log in to Facebook, then close the window.
echo (If the agent is running, stop it first: the profile can only be open once.)
".venv\Scripts\python.exe" -m agent login
