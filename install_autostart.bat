@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\pythonw.exe" (echo Run setup.bat first. & pause & exit /b 1)
rem Runs at logon, in your own session (Chrome must be visible), 30 s after login, no console window.
schtasks /Create /F /TN "Marketing Agent" /SC ONLOGON /DELAY 0000:30 /RL LIMITED ^
  /TR "\"%~dp0.venv\Scripts\pythonw.exe\" \"%~dp0run_agent.pyw\"" && (
  echo Installed. The agent will start each time you log in. Dashboard: http://127.0.0.1:8765
  echo To start it now without logging out:  schtasks /Run /TN "Marketing Agent"
)
pause
