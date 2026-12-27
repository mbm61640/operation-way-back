@echo off
setlocal
cd /d "%~dp0"

if exist ".git" (
    echo Pulling latest OPERATION: WAY-BACK! updates from GitHub...
    git pull --ff-only
)

call "%~dp0PLAY_GODOT_GAME.bat"
