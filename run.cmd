@echo off
setlocal EnableExtensions
set "ROOT=%~dp0"
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"

"%PS%" -NoProfile -ExecutionPolicy Bypass -File "%ROOT%build_scripts\run.ps1" %*
endlocal & exit /b %ERRORLEVEL%
