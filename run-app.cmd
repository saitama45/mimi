@echo off
REM Builds and runs the mimi web app on IIS Express, from any shell (cmd, PowerShell,
REM VS Code terminal). Arguments pass straight through to run-app.ps1, e.g.
REM   run-app.cmd
REM   run-app.cmd -NoBuild
REM   run-app.cmd -Port 8080
REM   run-app.cmd -Config Release -NoBrowser
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-app.ps1" %*
