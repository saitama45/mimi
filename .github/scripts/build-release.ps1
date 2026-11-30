# Builds bin\mimi.dll and copies the files the web server needs into -OutDir.
#
# Used by .github/workflows/deploy.yml, and on a PC for a dry run:
#   .github\scripts\build-release.ps1 -OutDir C:\temp\mimi-release
#
# The file list comes from git (committed files only), so a local run produces
# exactly what GitHub Actions deploys, never a local Web.config or backup.
param(
    [Parameter(Mandatory = $true)] [string] $OutDir,
    [string] $Configuration = 'Release',
    [switch] $NoBuild
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
Set-Location $root

if (-not $NoBuild) {
    # The same MSBuild as build.cmd / run-app.ps1 (.NET Framework 4.x, ships with Windows).
    $msbuild = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\MSBuild.exe'
    # .NET Framework 4.0 reference assemblies come from packages\ : GitHub's Windows
    # images only have 4.6.2 and later. (No trailing backslash: it would escape the quote.)
    $refs = Join-Path $root 'packages\Microsoft.NETFramework.ReferenceAssemblies.net40.1.0.3\build'

    & $msbuild (Join-Path $root 'mimi.vbproj') /t:Build "/p:Configuration=$Configuration" /tv:4.0 `
        "/p:TargetFrameworkRootPath=$refs" /nologo /v:minimal
    if ($LASTEXITCODE -ne 0) { throw "Build failed (exit code $LASTEXITCODE)." }
}

if (-not (Test-Path (Join-Path $root 'bin\mimi.dll'))) { throw 'bin\mimi.dll is missing: build first.' }

# Not needed (or not wanted) on the server.
$excludeDirs = @('.github', '.vs', '.vscode', 'db', 'obj', 'packages',
                 'Files', 'WebCharts')   # upload / generated folders: the server's copy wins
$excludeExt = @('.vb', '.vbproj', '.user', '.sln', '.suo', '.resx', '.md', '.ps1', '.cmd',
                '.webinfo', '.pdb', '.example', '.gitignore', '.gitattributes')
# Copies of .NET Framework's own assemblies that an old build left in bin\. The
# server loads these from Windows (GAC) and has never had them in its bin\
# (checked with a dry run on 2026-12-01); adding them gains nothing and they
# would join every page compilation on the server.
$excludeFiles = @('bin/System.Data.dll', 'bin/System.Data.xml',
                  'bin/System.Data.OracleClient.dll', 'bin/System.Data.OracleClient.xml',
                  'bin/System.EnterpriseServices.dll', 'bin/System.EnterpriseServices.Wrapper.dll',
                  'bin/System.EnterpriseServices.xml',
                  'bin/System.Transactions.dll', 'bin/System.Transactions.xml',
                  'bin/System.Web.dll', 'bin/System.Web.xml')

$files = @(git -c core.quotepath=off ls-files)
if ($LASTEXITCODE -ne 0) { throw 'git ls-files failed.' }
$files += 'bin/mimi.dll'   # built above, not committed

if (Test-Path $OutDir) { Remove-Item $OutDir -Recurse -Force }
New-Item -ItemType Directory -Force $OutDir | Out-Null

$copied = 0
foreach ($file in $files) {
    $top = ($file -split '/')[0]
    if ($excludeDirs -contains $top) { continue }
    if ($excludeExt -contains [IO.Path]::GetExtension($file).ToLowerInvariant()) { continue }
    if ($file -like 'UpgradeLog*.htm') { continue }
    if ($excludeFiles -contains $file) { continue }

    $target = Join-Path $OutDir $file
    New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
    Copy-Item -LiteralPath (Join-Path $root $file) -Destination $target
    $copied++
}

# The server keeps its own Web.config (production connection string). Never ship one.
if (Test-Path (Join-Path $OutDir 'Web.config')) { throw 'Refusing: the release contains a root Web.config.' }

$size = (Get-ChildItem $OutDir -Recurse -File | Measure-Object Length -Sum).Sum / 1MB
Write-Host ("Release ready: {0} files, {1:N1} MB in {2}" -f $copied, $size, $OutDir)
