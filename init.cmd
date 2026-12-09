@echo off
rem The "init" command for cmd: runs init.ps1. PowerShell resolves "init" to init.ps1
rem directly; bash and WSL run the extensionless "init", which runs init.sh.
setlocal
set "PS=powershell"
where pwsh >nul 2>nul && set "PS=pwsh"
%PS% -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0init.ps1" %*
exit /b %ERRORLEVEL%
