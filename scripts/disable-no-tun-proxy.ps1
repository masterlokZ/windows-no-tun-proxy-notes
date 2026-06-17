$ErrorActionPreference = "Stop"

$names = "HTTP_PROXY","HTTPS_PROXY","ALL_PROXY","http_proxy","https_proxy","all_proxy","NO_PROXY","no_proxy"
foreach ($name in $names) {
  [Environment]::SetEnvironmentVariable($name, $null, "User")
  Remove-Item "Env:$name" -ErrorAction SilentlyContinue
}

git config --global --unset http.proxy 2>$null
git config --global --unset https.proxy 2>$null

if (Get-Command npm -ErrorAction SilentlyContinue) {
  npm config delete proxy | Out-Null
  npm config delete https-proxy | Out-Null
}

Write-Host "No-TUN proxy settings removed from user environment."
