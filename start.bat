@echo off
setlocal
cd /d "%~dp0" || exit /b 1
echo Checking for repository updates...
git fetch origin

git status -uno | findstr "behind" >nul
if %errorlevel% equ 0 (
    echo Updates found in remote repository!
    echo Performing automatic code update...
    git pull origin
    echo.
    echo Code successfully updated!
    echo.
)

echo.
set "VENV_PYTHON=venv\Scripts\python.exe"
if not exist "%VENV_PYTHON%" (
    echo Creating virtual environment...
    python -m venv venv || exit /b 1
)

fc /b requirements.txt venv\requirements.installed >nul 2>&1
if errorlevel 1 (
    echo Installing dependencies...
    "%VENV_PYTHON%" -m pip install --disable-pip-version-check -r requirements.txt || exit /b 1
    copy /y requirements.txt venv\requirements.installed >nul || exit /b 1
)

echo Starting Monitor...
"%VENV_PYTHON%" network_monitor.py
