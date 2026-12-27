@echo off
setlocal
set "GODOT_EXE="

where Godot_v4.8-stable_win64.exe >nul 2>nul && (
    for /f "delims=" %%F in ('where Godot_v4.8-stable_win64.exe') do set "GODOT_EXE=%%F"
)

if not defined GODOT_EXE (
    if exist "%~dp0tools\godot\Godot_v4.8-stable_win64.exe" set "GODOT_EXE=%~dp0tools\godot\Godot_v4.8-stable_win64.exe"
)

if not defined GODOT_EXE (
    where godot >nul 2>nul && (
        for /f "delims=" %%F in ('where godot') do set "GODOT_EXE=%%F"
    )
)

if not defined GODOT_EXE (
    for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine*") do (
        for %%E in ("%%D\Godot_v4*_win64.exe") do set "GODOT_EXE=%%~fE"
    )
)

if not defined GODOT_EXE (
    echo Godot 4.8+ not found yet - installing automatically via winget...
    winget install --id GodotEngine.GodotEngine -e --accept-package-agreements --accept-source-agreements
    for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine*") do (
        for %%E in ("%%D\Godot_v4*_win64.exe") do set "GODOT_EXE=%%~fE"
    )
)

if not defined GODOT_EXE (
    echo Could not locate Godot 4.8 executable. Install via: winget install GodotEngine.GodotEngine
    pause
    exit /b 1
)

start "" "%GODOT_EXE%" --path "%~dp0godot"
