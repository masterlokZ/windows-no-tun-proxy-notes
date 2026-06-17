param(
  [int]$Port = 10808,
  [string]$HostName = "127.0.0.1"
)

$ErrorActionPreference = "Stop"
$proxy = "http://${HostName}:$Port"
$noProxy = "localhost,127.0.0.1,::1,*.local,*.lan,10.*,172.16.*,172.17.*,172.18.*,172.19.*,172.20.*,172.21.*,172.22.*,172.23.*,172.24.*,172.25.*,172.26.*,172.27.*,172.28.*,172.29.*,172.30.*,172.31.*,192.168.*"
$proxyNames = "HTTP_PROXY","HTTPS_PROXY","ALL_PROXY","http_proxy","https_proxy","all_proxy"
$noProxyNames = "NO_PROXY","no_proxy"

function Get-UserEnvValue([string]$Name) {
  [Environment]::GetEnvironmentVariable($Name, "User")
}

function Get-GitConfig([string]$Name) {
  $value = git config --global --get $Name 2>$null
  if ($LASTEXITCODE -eq 0) { $value } else { $null }
}

function Get-NpmConfig([string]$Name) {
  if (-not (Get-Command npm -ErrorAction SilentlyContinue)) { return $null }
  $value = npm config get $Name 2>$null
  if ($LASTEXITCODE -ne 0 -or $value -eq "null" -or $value -eq "undefined") { return $null }
  $value
}

$alreadyConfigured = $false
foreach ($name in $proxyNames) {
  if ((Get-UserEnvValue $name) -eq $proxy) { $alreadyConfigured = $true }
}
if ((Get-GitConfig "http.proxy") -eq $proxy -or (Get-GitConfig "https.proxy") -eq $proxy) {
  $alreadyConfigured = $true
}
if ((Get-NpmConfig "proxy") -eq $proxy -or (Get-NpmConfig "https-proxy") -eq $proxy) {
  $alreadyConfigured = $true
}

if ($alreadyConfigured) {
  foreach ($name in $proxyNames) {
    if ((Get-UserEnvValue $name) -eq $proxy) {
      [Environment]::SetEnvironmentVariable($name, $null, "User")
    }
    if ([Environment]::GetEnvironmentVariable($name, "Process") -eq $proxy) {
      Remove-Item "Env:$name" -ErrorAction SilentlyContinue
    }
  }
  foreach ($name in $noProxyNames) {
    if ((Get-UserEnvValue $name) -eq $noProxy) {
      [Environment]::SetEnvironmentVariable($name, $null, "User")
    }
    if ([Environment]::GetEnvironmentVariable($name, "Process") -eq $noProxy) {
      Remove-Item "Env:$name" -ErrorAction SilentlyContinue
    }
  }

  if ((Get-GitConfig "http.proxy") -eq $proxy) { git config --global --unset http.proxy 2>$null }
  if ((Get-GitConfig "https.proxy") -eq $proxy) { git config --global --unset https.proxy 2>$null }

  if (Get-Command npm -ErrorAction SilentlyContinue) {
    if ((Get-NpmConfig "proxy") -eq $proxy) { npm config delete proxy | Out-Null }
    if ((Get-NpmConfig "https-proxy") -eq $proxy) { npm config delete https-proxy | Out-Null }
  }

  Write-Host "No-TUN proxy config found and reset for current user: $proxy"
} else {
  foreach ($name in $proxyNames) {
    [Environment]::SetEnvironmentVariable($name, $proxy, "User")
    [Environment]::SetEnvironmentVariable($name, $proxy, "Process")
  }
  foreach ($name in $noProxyNames) {
    [Environment]::SetEnvironmentVariable($name, $noProxy, "User")
    [Environment]::SetEnvironmentVariable($name, $noProxy, "Process")
  }

  git config --global http.proxy $proxy
  git config --global https.proxy $proxy

  if (Get-Command npm -ErrorAction SilentlyContinue) {
    npm config set proxy $proxy | Out-Null
    npm config set https-proxy $proxy | Out-Null
  }

  Write-Host "No-TUN proxy configured permanently for current user: $proxy"
}

Write-Host "Reopen CMD, PowerShell, Codex, and other apps to inherit the new environment."
