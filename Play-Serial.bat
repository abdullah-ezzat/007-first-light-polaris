@echo off
setlocal EnableExtensions DisableDelayedExpansion
title First Light Polaris - Serial
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File "%~dp0Polaris.ps1" -Action Serial
if errorlevel 1 (
    echo.
    echo See README.md for setup and recovery.
    pause
    exit /b 1
)
exit /b 0
