@echo off
setlocal
cd /d "%~dp0"
echo === Marketing Agent setup ===

set "PY=python"
where py >nul 2>nul && set "PY=py -3"
%PY% -c "import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)" || (
  echo Python 3.11 or newer is required. Install it from python.org and run setup.bat again.
  pause & exit /b 1
)

if not exist ".venv\Scripts\python.exe" (
  echo Creating virtual environment...
  %PY% -m venv .venv || (echo Could not create .venv & pause & exit /b 1)
)
".venv\Scripts\python.exe" -m pip install --upgrade pip >nul
".venv\Scripts\python.exe" -m pip install -r requirements.txt || (echo pip install failed & pause & exit /b 1)

if not exist "data" mkdir data
".venv\Scripts\python.exe" -c "from agent import db; db.init(); print('Database ready: data\\agent.db')"

if not exist "C:\Program Files\Google\Chrome\Application\chrome.exe" (
  echo NOTE: Google Chrome was not found in Program Files. Install Chrome, or set browser.channel in config.yaml.
)

where ollama >nul 2>nul || echo NOTE: Ollama not found. Install it from ollama.com to generate posts.
for /f "tokens=2" %%m in ('findstr /r /c:"^ *model:" config.yaml') do set "MODEL=%%m"
if defined MODEL (
  ollama list 2>nul | findstr /b /c:"%MODEL%" >nul || (
    echo Pulling model %MODEL% ...
    ollama pull %MODEL%
  )
)

echo.
echo Done. Next steps:
echo   1. Put your Facebook Page URL in brands\example\profile.yaml  (channels: facebook_page: page_url)
echo   2. login_facebook.bat   - log in once in the agent's own Chrome window
echo   3. start_agent.bat      - opens the dashboard at http://127.0.0.1:8765
echo   4. install_autostart.bat - (optional) start the agent automatically when you log in to Windows
pause
