@echo off
set "PORT=%~1"
if "%PORT%"=="" set "PORT=10808"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0enable-no-tun-proxy.ps1" -Port "%PORT%"
