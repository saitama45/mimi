@echo off
rem Build the mimi web application without Visual Studio.
rem Uses the .NET Framework 4.x MSBuild that ships with Windows.
rem Output: bin\mimi.dll

setlocal
set MSBUILD=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\MSBuild.exe
if not exist "%MSBUILD%" set MSBUILD=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\MSBuild.exe

set CONFIG=%1
if "%CONFIG%"=="" set CONFIG=Release

"%MSBUILD%" "%~dp0mimi.vbproj" /t:Build /p:Configuration=%CONFIG% /tv:4.0 /nologo /v:minimal /clp:ErrorsOnly;Summary
endlocal
