# Build and run the mimi web application (ASP.NET WebForms, .NET Framework 4.x)
# with IIS Express, straight out of this folder. No Visual Studio, no copying
# to C:\inetpub\wwwroot.
#
# This is the single implementation behind run-app.cmd and run.cmd.
#
# Usage:  .\run-app.ps1                 build (Debug), then run on :55480
#         .\run-app.ps1 -NoBuild        run the existing bin\mimi.dll
#         .\run-app.ps1 -Port 8080      use another port
#         .\run-app.ps1 -Config Release build Release instead of Debug
#         .\run-app.ps1 -NoBrowser      do not open the browser
#         .\run-app.ps1 -NoWarmup       skip the startup warm-up request
#
# Ctrl+C (or 'Q' in this window) stops the server.

param(
    [switch]$NoBuild,
    [int]$Port = 55480,
    [ValidateSet('Debug', 'Release')]
    [string]$Config = 'Debug',
    [switch]$NoBrowser,
    [switch]$NoWarmup
)

$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
$proj = Join-Path $root 'mimi.vbproj'
$dll  = Join-Path $root 'bin\mimi.dll'

if (-not (Test-Path $proj)) { throw "mimi.vbproj not found at $proj" }

# 32-bit IIS Express first: the x86-only COM interops (MSChart, Jet/ACE OLEDB
# for Excel) only load in a 32-bit worker process.
$iisExpress = Join-Path ${env:ProgramFiles(x86)} 'IIS Express\iisexpress.exe'
if (-not (Test-Path $iisExpress)) {
    $iisExpress = Join-Path $env:ProgramFiles 'IIS Express\iisexpress.exe'
}
if (-not (Test-Path $iisExpress)) {
    throw "IIS Express not found. Install it (it ships with Visual Studio, or as a standalone download) and re-run."
}

# 1. Stop any IIS Express already serving THIS folder. Building while it runs
#    fails on a locked bin\mimi.dll, and two hosts on one port collide.
$appPath = $root.TrimEnd('\')
$stale = Get-CimInstance Win32_Process -Filter "Name = 'iisexpress.exe'" |
    Where-Object { $_.CommandLine -and ($_.CommandLine -like "*$appPath*" -or $_.CommandLine -like "*/port:$Port*") }
if ($stale) {
    Write-Host "Stopping running IIS Express (PID $($stale.ProcessId -join ', '))..." -ForegroundColor Yellow
    $stale | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep -Milliseconds 800
}

if (-not $NoBuild) {
    # 2. .NET Framework 4.x MSBuild that ships with Windows - no VS needed.
    $msbuild = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\MSBuild.exe'
    if (-not (Test-Path $msbuild)) {
        $msbuild = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\MSBuild.exe'
    }
    if (-not (Test-Path $msbuild)) { throw "MSBuild for .NET Framework 4.x not found under $env:WINDIR\Microsoft.NET." }

    Write-Host "Building mimi ($Config)..." -ForegroundColor Cyan
    & $msbuild $proj /t:Build "/p:Configuration=$Config" /tv:4.0 /nologo /v:minimal '/clp:ErrorsOnly;Summary'
    if ($LASTEXITCODE -ne 0) { throw "Build failed - not starting the site." }
}

if (-not (Test-Path $dll)) { throw "bin\mimi.dll not found - run without -NoBuild." }

# 3. Generate a project-local applicationhost.config with the app pool's idle
#    shutdown and periodic recycle turned OFF.
#
#    This is the fix for "it is fast, then slow again after I leave it alone".
#    IIS defaults the app pool to idleTimeout=20min: once you stop clicking for
#    20 minutes the worker is torn down, and your next click silently pays for a
#    full ASP.NET restart - re-JIT, re-running Application_Start, a cold SQL
#    connection pool and a cold plan cache - before the page even begins to
#    render. periodicRestart (29h by default) does the same thing at random.
#
#    We write our own config instead of editing the one in your Documents
#    folder, so nothing outside this project changes.
$configFile = $null
$template = Join-Path $env:USERPROFILE 'Documents\IISExpress\config\applicationhost.config'
if (Test-Path $template) {
    $configDir = Join-Path $root '.iisexpress'
    if (-not (Test-Path $configDir)) { New-Item -ItemType Directory -Path $configDir | Out-Null }
    $configFile = Join-Path $configDir 'applicationhost.config'

    $xml = [xml](Get-Content $template)
    $ns  = $xml.configuration.'system.applicationHost'

    foreach ($pool in $ns.applicationPools.add) {
        $pm = $pool.SelectSingleNode('processModel')
        if (-not $pm) { $pm = $pool.AppendChild($xml.CreateElement('processModel')) }
        $pm.SetAttribute('idleTimeout', '00:00:00')

        $rc = $pool.SelectSingleNode('recycling')
        if (-not $rc) { $rc = $pool.AppendChild($xml.CreateElement('recycling')) }
        $pr = $rc.SelectSingleNode('periodicRestart')
        if (-not $pr) { $pr = $rc.AppendChild($xml.CreateElement('periodicRestart')) }
        $pr.SetAttribute('time', '00:00:00')
    }

    # Replace the sites list with just this app.
    $sites = $ns.SelectSingleNode('sites')
    foreach ($site in @($sites.SelectNodes('site'))) { $sites.RemoveChild($site) | Out-Null }

    $site = $sites.AppendChild($xml.CreateElement('site'))
    $site.SetAttribute('name', 'mimi')
    $site.SetAttribute('id', '1')
    $site.SetAttribute('serverAutoStart', 'true')

    $app = $site.AppendChild($xml.CreateElement('application'))
    $app.SetAttribute('path', '/')
    $app.SetAttribute('applicationPool', 'Clr4IntegratedAppPool')

    $vdir = $app.AppendChild($xml.CreateElement('virtualDirectory'))
    $vdir.SetAttribute('path', '/')
    $vdir.SetAttribute('physicalPath', $appPath)

    $bindings = $site.AppendChild($xml.CreateElement('bindings'))
    $binding  = $bindings.AppendChild($xml.CreateElement('binding'))
    $binding.SetAttribute('protocol', 'http')
    $binding.SetAttribute('bindingInformation', "*:$($Port):localhost")

    $xml.Save($configFile)
}

$url = "http://localhost:$Port"

Write-Host ""
Write-Host "Site   : $url/" -ForegroundColor Green
Write-Host "Login  : $url/sys_login.aspx" -ForegroundColor Green
Write-Host "Path   : $appPath" -ForegroundColor Green
Write-Host "Config : $Config   (Ctrl+C or 'Q' to stop)" -ForegroundColor Green
if ($configFile) {
    Write-Host "Pool   : idle shutdown and periodic recycle disabled" -ForegroundColor Green
} else {
    Write-Host "Pool   : IIS Express defaults (idle shutdown after 20 min)" -ForegroundColor Yellow
}
Write-Host ""

# 4. Pre-compile the pages in the background.
#
#    THIS is what made opening a record take 80 seconds. ASP.NET compiles .aspx
#    pages on demand, the first time each one is requested. Measured on this
#    machine: the first hit on inv_pos_dtl.aspx cost 80.6 SECONDS of server time
#    (SQL for that page was 40 ms of it); the second hit cost 0.1 s. Whoever
#    clicks first pays the compiler, and it looks like the app has hung.
#
#    It comes back every time the compiled output is invalidated - a rebuild of
#    bin\mimi.dll, any Web.config edit, or an edit to the .aspx itself - which is
#    why it kept "coming back" after it seemed fixed.
#
#    So we walk the pages ourselves, right after startup, and eat the compile
#    cost here instead. Only *_list and *_dtl pages are requested: they are the
#    read-only browse pages, and without a login session they fail in
#    DisplaySideBarMenu before any page logic runs. We deliberately do NOT crawl
#    every .aspx - pages like btnSaveSRP, checkout and SendEmail could act on a
#    bare GET. Progress goes to .iisexpress\warmup.log.
if (-not $NoWarmup) {
    $pages = @('sys_login.aspx')
    # The POS flow first, since that is the one that hurts, then the rest.
    $browse = Get-ChildItem $root -Filter '*.aspx' |
        Where-Object { $_.Name -match '_(list|dtl)\.aspx$' } |
        Select-Object -ExpandProperty Name
    $pages += ($browse | Where-Object { $_ -like 'inv_pos*' })
    $pages += ($browse | Where-Object { $_ -notlike 'inv_pos*' })

    $logFile = if ($configFile) { Join-Path (Split-Path $configFile) 'warmup.log' }
               else { Join-Path $root 'warmup.log' }

    $warmup = {
        param($u, $pageList, $log)
        "warm-up started $(Get-Date -Format s)" | Set-Content $log
        # Wait for the server to accept connections.
        for ($i = 0; $i -lt 120; $i++) {
            try { Invoke-WebRequest "$u/sys_login.aspx" -UseBasicParsing -TimeoutSec 300 | Out-Null; break }
            catch {
                if ($_.Exception.Response) { break }   # answered (even a 500) = it is up
                Start-Sleep -Milliseconds 500
            }
        }
        $n = 0
        foreach ($p in $pageList) {
            $sw = [Diagnostics.Stopwatch]::StartNew()
            try { Invoke-WebRequest "$u/$p" -UseBasicParsing -TimeoutSec 300 | Out-Null }
            catch { }
            $sw.Stop()
            $n++
            "{0,4}/{1}  {2,7} ms  {3}" -f $n, $pageList.Count, [int]$sw.Elapsed.TotalMilliseconds, $p |
                Add-Content $log
        }
        "warm-up finished $(Get-Date -Format s)" | Add-Content $log
    }
    Start-Job -ScriptBlock $warmup -ArgumentList $url, $pages, $logFile | Out-Null
    Write-Host "Warm-up: pre-compiling $($pages.Count) pages in the background -> $logFile" -ForegroundColor Cyan
    Write-Host "         (the app is usable immediately; early clicks may still be slow)" -ForegroundColor DarkGray
    Write-Host ""
}

if (-not $NoBrowser) {
    Start-Process "$url/sys_login.aspx" | Out-Null
}

try {
    if ($configFile) {
        & $iisExpress /config:"$configFile" /site:mimi
    } else {
        & $iisExpress /path:"$appPath" /port:$Port /clr:v4.0
    }
} finally {
    Get-Job -ErrorAction SilentlyContinue | Remove-Job -Force -ErrorAction SilentlyContinue
}
