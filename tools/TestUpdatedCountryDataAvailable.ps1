# Tests whether updated country data is available.

$ErrorActionPreference = 'Stop'

Import-Module (Split-Path $PSScriptRoot)

Update-ResolveCountryData

$countryDataPath = Join-Path -Path $PSScriptRoot -ChildPath '..\ResolveCountryData'
$gitStatus = git -C $PSScriptRoot status --porcelain -- $countryDataPath
$updatesFound = [bool]$gitStatus

if ($updatesFound) {
    $continue = Read-Host 'Continue committing without updating country data? [y/N]'
    if ($continue -notmatch '^(?i)y(es)?$') {
        Write-Host 'Commit cancelled. Update countrydata, and commit again.'

        exit 1
    }

    git -C $PSScriptRoot restore --worktree -- $countryDataPath
}
