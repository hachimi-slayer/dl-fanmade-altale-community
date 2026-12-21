@echo off
cd /d "%~dp0"
if not defined GODOT set "GODOT=D:\Godot\Godot_v4.7.2-stable_win64.exe"
if not exist "godot-line\.godot\global_script_class_cache.cfg" (
    start /wait "" "%GODOT%" --headless --path "%~dp0godot-line" --import
    if errorlevel 1 exit /b 1
)
start "" "%GODOT%" --path "%~dp0godot-line" --resolution 1280x720 -- %*
