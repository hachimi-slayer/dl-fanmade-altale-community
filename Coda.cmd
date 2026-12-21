@echo off
cd /d "%~dp0"
python tools\coda.py %1
if errorlevel 1 pause
