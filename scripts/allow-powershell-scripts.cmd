@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force; Write-Host 'PowerShell scripts are now allowed for the current user with RemoteSigned policy.'; Get-ExecutionPolicy -List"
