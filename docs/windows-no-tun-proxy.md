# Windows No-TUN Proxy Setup

This document records a one-time, persistent setup for Windows command-line and development tools to use a local proxy port, without enabling TUN mode.

Example environment:

- Proxy client: v2rayN
- Mode: system proxy enabled, bypass mainland China
- Local mixed listening port: `127.0.0.1:10808`
- Goal: CMD, PowerShell, Git, npm, curl, Python tools, and Codex can access the network through the proxy automatically.

## What This Changes

This setup writes user-level Windows environment variables:

```text
HTTP_PROXY=http://127.0.0.1:10808
HTTPS_PROXY=http://127.0.0.1:10808
ALL_PROXY=http://127.0.0.1:10808
http_proxy=http://127.0.0.1:10808
https_proxy=http://127.0.0.1:10808
all_proxy=http://127.0.0.1:10808
```

It also configures Git and npm:

```text
git config --global http.proxy http://127.0.0.1:10808
git config --global https.proxy http://127.0.0.1:10808
npm config set proxy http://127.0.0.1:10808
npm config set https-proxy http://127.0.0.1:10808
```

These settings are persistent for the current Windows user. New CMD, PowerShell, terminal windows, and apps launched after this setup will inherit them.

## What This Does Not Change

This does not directly change Chrome or most GUI browsers.

Chrome usually follows Windows system proxy settings, not these command-line environment variables. If v2rayN system proxy is cleared, Chrome normally returns to direct network access. If v2rayN system proxy is enabled with bypass mainland China, Chrome follows that routing rule.

The environment variables mainly affect command-line and developer tools that read proxy variables.

## One-Time Permanent Setup

Fresh Windows systems may block direct `.ps1` execution. This repository keeps the script set intentionally small:

- `scripts\setup-no-tun-proxy.cmd`: one-click CMD toggle, works on fresh Windows.
- `scripts\setup-no-tun-proxy.ps1`: PowerShell toggle version.
- `scripts\allow-powershell-scripts.cmd`: permanently allows local PowerShell scripts for the current user.

Recommended on a fresh system:

```cmd
scripts\setup-no-tun-proxy.cmd 10808
```

Run it once to configure the proxy. Run it again with the same port to reset/remove the matching proxy config.

Optional: permanently allow local scripts for the current Windows user:

```cmd
scripts\allow-powershell-scripts.cmd
```

After that, `.ps1` scripts can be run directly:

```powershell
.\scripts\setup-no-tun-proxy.ps1 -Port 10808
```

The manual setup below is useful if you want to paste the full configuration yourself.

Run PowerShell as your normal user, then execute:

```powershell
$proxy = "http://127.0.0.1:10808"
$noProxy = "localhost,127.0.0.1,::1,*.local,*.lan,10.*,172.16.*,172.17.*,172.18.*,172.19.*,172.20.*,172.21.*,172.22.*,172.23.*,172.24.*,172.25.*,172.26.*,172.27.*,172.28.*,172.29.*,172.30.*,172.31.*,192.168.*"

$envs = @(
  @("HTTP_PROXY", $proxy),
  @("HTTPS_PROXY", $proxy),
  @("ALL_PROXY", $proxy),
  @("http_proxy", $proxy),
  @("https_proxy", $proxy),
  @("all_proxy", $proxy),
  @("NO_PROXY", $noProxy),
  @("no_proxy", $noProxy)
)

foreach ($item in $envs) {
  [Environment]::SetEnvironmentVariable($item[0], $item[1], "User")
  [Environment]::SetEnvironmentVariable($item[0], $item[1], "Process")
}

git config --global http.proxy $proxy
git config --global https.proxy $proxy

if (Get-Command npm -ErrorAction SilentlyContinue) {
  npm config set proxy $proxy
  npm config set https-proxy $proxy
}
```

Close and reopen CMD, PowerShell, terminal apps, and Codex after applying the configuration.

## Verify

Check that the local mixed port is listening:

```powershell
Test-NetConnection -ComputerName 127.0.0.1 -Port 10808
```

Check the environment variables:

```cmd
echo %HTTP_PROXY%
echo %HTTPS_PROXY%
echo %ALL_PROXY%
```

Expected output:

```text
http://127.0.0.1:10808
```

Check outbound access through the proxy:

```powershell
curl.exe -I --proxy http://127.0.0.1:10808 https://api.github.com
```

Check Git:

```powershell
git config --global --get-regexp "^(http|https)\.proxy$"
git ls-remote https://github.com/github/gitignore.git HEAD
```

## Normal Daily Use

Keep v2rayN running and keep the local mixed listening port at `10808`.

Recommended v2rayN mode:

- System proxy: enabled
- Routing: bypass mainland China
- TUN mode: disabled

With this setup:

- CMD, PowerShell, Git, npm, curl, Python requests, and Codex can use `127.0.0.1:10808`.
- Chrome is not directly controlled by these variables.
- Domestic websites in Chrome follow v2rayN system proxy behavior.
- Domestic requests from command-line tools go to v2rayN first, then v2rayN decides whether to direct-connect or proxy based on its routing rules.

## Important Behavior

If v2rayN is not running, command-line tools that respect these variables may fail because they will try to connect to `127.0.0.1:10808`.

If v2rayN is running but Windows system proxy is cleared, command-line tools can still work because they use the environment variables directly.

If the mixed port changes, update all proxy values to the new port.

## Temporarily Disable In One CMD Window

This affects only the current CMD window:

```cmd
set HTTP_PROXY=
set HTTPS_PROXY=
set ALL_PROXY=
set http_proxy=
set https_proxy=
set all_proxy=
set NO_PROXY=
set no_proxy=
```

## Temporarily Disable In One PowerShell Window

This affects only the current PowerShell process:

```powershell
Remove-Item Env:HTTP_PROXY -ErrorAction SilentlyContinue
Remove-Item Env:HTTPS_PROXY -ErrorAction SilentlyContinue
Remove-Item Env:ALL_PROXY -ErrorAction SilentlyContinue
Remove-Item Env:http_proxy -ErrorAction SilentlyContinue
Remove-Item Env:https_proxy -ErrorAction SilentlyContinue
Remove-Item Env:all_proxy -ErrorAction SilentlyContinue
Remove-Item Env:NO_PROXY -ErrorAction SilentlyContinue
Remove-Item Env:no_proxy -ErrorAction SilentlyContinue
```

## Permanently Remove

Run PowerShell:

```powershell
$names = "HTTP_PROXY","HTTPS_PROXY","ALL_PROXY","http_proxy","https_proxy","all_proxy","NO_PROXY","no_proxy"
foreach ($name in $names) {
  [Environment]::SetEnvironmentVariable($name, $null, "User")
  Remove-Item "Env:$name" -ErrorAction SilentlyContinue
}

git config --global --unset http.proxy
git config --global --unset https.proxy

if (Get-Command npm -ErrorAction SilentlyContinue) {
  npm config delete proxy
  npm config delete https-proxy
}
```

Then reopen terminals and Codex.

## Toggle With Included Script

From this repository:

CMD version, recommended on fresh Windows:

```cmd
scripts\setup-no-tun-proxy.cmd 10808
```

PowerShell version:

```powershell
.\scripts\setup-no-tun-proxy.ps1 -Port 10808
```

Behavior:

- If the target proxy config is not present, the script writes user-level environment variables and configures Git/npm.
- If the target proxy config is already present, the script removes those matching environment variables and resets matching Git/npm proxy values.
- It only treats the exact target proxy, such as `http://127.0.0.1:10808`, as managed by this script.

To allow direct `.ps1` execution permanently for the current user:

```cmd
scripts\allow-powershell-scripts.cmd
```
