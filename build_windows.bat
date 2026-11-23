@echo off
setlocal
cd /%~dp0 2>nul || cd /d "%~dp0"
set PYTHONPATH=%CD%
if not exist PDSTheme.venv\Scripts\python.exe (
    python -m venv PDSTheme.venv
)
PDSTheme.venv\Scripts\python -m pip install -q -r requirements.txt
PDSTheme.venv\Scripts\python -m PyInstaller --clean --distpath build\dist --workpath build\work PDSTheme.spec
echo Built: build\dist\PDSTheme\PDSTheme.exe
