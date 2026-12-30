# Wakes the site after a deploy, so that no cashier has to wait for it.
#
# A deploy restarts the site, and on the next request ASP.NET compiles every page
# in the site folder before it answers. On the hosting that took over a minute
# (2026-12-30). Cloudflare gives up after 100 seconds, so a cashier who opened a
# sale then got "A timeout occurred" (error 524). This script asks for the pages
# first and keeps asking until each one answers.
#
# Needs SITE_URL in the environment, e.g. https://example.com. It is a repository
# secret so that the address stays out of this public repository and its logs.
# Without it the warm-up is skipped with a warning; the deploy itself is not affected.
#
#   -TimeoutMinutes  how long to keep trying before failing the run (default 10)
param([int] $TimeoutMinutes = 10)

$ErrorActionPreference = 'Stop'

$site = $env:SITE_URL
if (-not $site) {
    Write-Output '::warning::The SITE_URL secret is not set, so the site was not warmed up after the deploy.'
    exit 0
}
$site = $site.TrimEnd('/')

# The login page must answer 200: the site sends any page that fails, and any
# address it does not have, to Sys_ExpiredPage with a redirect. Then the two pages
# cashiers work in: signed out, they always redirect, which still compiles them.
$pages = [ordered]@{ 'Sys_Login' = 'only 200'; 'inv_pos_list.aspx' = 'any'; 'inv_pos_dtl.aspx' = 'any' }

Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$handler = New-Object System.Net.Http.HttpClientHandler
$handler.AllowAutoRedirect = $false
$client = New-Object System.Net.Http.HttpClient($handler)
$client.Timeout = [TimeSpan]::FromSeconds(110)

$deadline = (Get-Date).AddMinutes($TimeoutMinutes)
try {
    foreach ($path in $pages.Keys) {
        while ($true) {
            $watch = [Diagnostics.Stopwatch]::StartNew()
            $status = 'no answer'
            try {
                $response = $client.GetAsync("$site/$path").GetAwaiter().GetResult()
                $status = [int] $response.StatusCode
                $response.Dispose()
            } catch {
                # A timeout or a refused connection: the site is still starting.
            }
            Write-Output ("{0} -> {1} in {2:0.0} s" -f $path, $status, $watch.Elapsed.TotalSeconds)

            # A 5xx (524 is Cloudflare giving up), no answer, or a redirect from the login
            # page (it failed, e.g. the database was not reachable yet): ask again.
            if ($status -is [int]) {
                if ($status -eq 200) { break }
                if ($pages[$path] -eq 'any' -and $status -ge 300 -and $status -lt 400) { break }
            }
            # A 4xx will not change by asking again: a wrong SITE_URL, or Cloudflare blocking the runner.
            if ($status -is [int] -and $status -ge 400 -and $status -lt 500) {
                throw "The site answered $status for $path. Check the SITE_URL secret, or whether Cloudflare blocks GitHub's runners."
            }
            if ((Get-Date) -gt $deadline) {
                throw "$path did not load within $TimeoutMinutes minutes of the deploy (last answer: $status). Open the site now and check."
            }
            Start-Sleep -Seconds 5
        }
    }
} finally {
    $client.Dispose()
}
Write-Output 'The site answers and its pages are compiled.'
