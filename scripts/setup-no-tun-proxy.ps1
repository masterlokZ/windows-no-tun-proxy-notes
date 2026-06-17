param(
  [int]$Port = 10808,
  [string]$HostName = "127.0.0.1"
)

$ErrorActionPreference = "Stop"
$proxy = "http://${HostName}:$Port"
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
  npm config set proxy $proxy | Out-Null
  npm config set https-proxy $proxy | Out-Null
}

Write-Host "No-TUN proxy configured permanently for current user: $proxy"
Write-Host "Reopen CMD, PowerShell, Codex, and other apps to inherit the new environment."
