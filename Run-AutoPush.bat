@echo off
setlocal
cd /d "%~dp0"

if not exist "GitHubAutoPush.vbs" (
    echo [ERROR] GitHubAutoPush.vbs not found in this folder.
    pause
    exit /b 1
)

where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git is not installed or not in PATH.
    echo Install Git for Windows: https://git-scm.com/download/win
    pause
    exit /b 1
)

wscript.exe //nologo "GitHubAutoPush.vbs"
endlocal
