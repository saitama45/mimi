# Syncs a release folder (from build-release.ps1) to the hosting with Web Deploy.
#
# Needs WEBDEPLOY_URL, WEBDEPLOY_SITE, WEBDEPLOY_USERNAME, WEBDEPLOY_PASSWORD in the
# environment (GitHub repository secrets in the workflow).
#
#   -DryRun   list what would change on the server, change nothing (msdeploy -whatif)
#
# Safety:
#   - DoNotDeleteRule: nothing on the server is ever deleted (uploads in Files\,
#     WebCharts\, pages kept only on the server such as checkout.aspx all stay).
#   - any Web.config is skipped: the server's own Web.config is never touched.
#   - -useChecksum: only files whose content differs are uploaded.
param(
    [Parameter(Mandatory = $true)] [string] $Release,
    [switch] $DryRun
)

$ErrorActionPreference = 'Stop'

foreach ($name in 'WEBDEPLOY_URL', 'WEBDEPLOY_SITE', 'WEBDEPLOY_USERNAME', 'WEBDEPLOY_PASSWORD') {
    if (-not [Environment]::GetEnvironmentVariable($name)) { throw "$name is not set." }
}
if (Test-Path (Join-Path $Release 'Web.config')) { throw 'Refusing: the release contains a root Web.config.' }

$msdeploy = @(
    "$env:ProgramFiles\IIS\Microsoft Web Deploy V3\msdeploy.exe",
    "${env:ProgramFiles(x86)}\IIS\Microsoft Web Deploy V3\msdeploy.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $msdeploy) {
    choco install webdeploy -y --no-progress
    if ($LASTEXITCODE -ne 0) { throw 'Installing Web Deploy failed.' }
    $msdeploy = "$env:ProgramFiles\IIS\Microsoft Web Deploy V3\msdeploy.exe"
}

# Each argument goes through the array unchanged (the password must not contain a
# comma or a double quote: msdeploy splits its settings on commas).
$connection = "computerName=$env:WEBDEPLOY_URL,userName=$env:WEBDEPLOY_USERNAME," +
              "password=$env:WEBDEPLOY_PASSWORD,authType=Basic,includeAcls=False"

$arguments = @(
    '-verb:sync',
    "-source:contentPath=$Release",
    "-dest:contentPath=$env:WEBDEPLOY_SITE,$connection",
    '-enableRule:DoNotDeleteRule',
    '-skip:objectName=filePath,absolutePath=\\web\.config$',
    '-useChecksum',
    '-disableLink:AppPoolExtension',
    '-disableLink:ContentExtension',
    '-disableLink:CertificateExtension',
    '-retryAttempts:3',
    '-retryInterval:5000'
)
if ($DryRun) { $arguments += '-whatif' }

& $msdeploy @arguments
if ($LASTEXITCODE -ne 0) { throw "msdeploy failed with exit code $LASTEXITCODE." }
