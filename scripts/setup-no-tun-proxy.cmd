@echo off
setlocal
set "PORT=%~1"
if "%PORT%"=="" set "PORT=10808"
set "HOST=%~2"
if "%HOST%"=="" set "HOST=127.0.0.1"
set "PROXY=http://%HOST%:%PORT%"
set "NO_PROXY_VALUE=localhost,127.0.0.1,::1,*.local,*.lan,10.*,172.16.*,172.17.*,172.18.*,172.19.*,172.20.*,172.21.*,172.22.*,172.23.*,172.24.*,172.25.*,172.26.*,172.27.*,172.28.*,172.29.*,172.30.*,172.31.*,192.168.*"

setx HTTP_PROXY "%PROXY%" >nul
setx HTTPS_PROXY "%PROXY%" >nul
setx ALL_PROXY "%PROXY%" >nul
setx http_proxy "%PROXY%" >nul
setx https_proxy "%PROXY%" >nul
setx all_proxy "%PROXY%" >nul
setx NO_PROXY "%NO_PROXY_VALUE%" >nul
setx no_proxy "%NO_PROXY_VALUE%" >nul

git config --global http.proxy "%PROXY%"
git config --global https.proxy "%PROXY%"

where npm >nul 2>nul
if not errorlevel 1 (
  npm config set proxy "%PROXY%" >nul
  npm config set https-proxy "%PROXY%" >nul
)

echo No-TUN proxy configured permanently for current user: %PROXY%
echo Reopen CMD, PowerShell, Codex, and other apps to inherit the new environment.
endlocal
