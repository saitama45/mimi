@echo off
rem Run the site straight out of this folder with IIS Express, using the build
rem already in bin\. No copying to C:\inetpub\wwwroot, no Visual Studio.
rem Ctrl+C (or 'Q' in this window) stops the server.
rem
rem   run.cmd          serve the existing build on http://localhost:55480/
rem   run.cmd 8080     serve it on another port
rem
rem To build first, or to open a browser, use run-app.cmd instead - this script
rem just forwards to it so there is only one implementation to maintain.

setlocal
set PS=powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-app.ps1" -NoBuild -NoBrowser

if "%~1"=="" (
    %PS%
) else (
    %PS% -Port %1
)
endlocal
