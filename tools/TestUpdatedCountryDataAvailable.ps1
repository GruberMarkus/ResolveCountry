# Tests whether updated country data is available.

$ErrorActionPreference = 'Stop'

$repositoryPath = Split-Path -Parent $PSScriptRoot

Import-Module $repositoryPath

Update-ResolveCountryData

$countryDataPath = 'ResolveCountry.Data.json.gz'
$gitStatus = git -C $repositoryPath status --porcelain -- $countryDataPath
$updatesFound = [bool]$gitStatus

if ($updatesFound) {
    $continue = Read-Host 'Continue committing without updating country data? [y/N]'

    if ($continue -notmatch '^(?i:y(?:es)?)$') {
        Write-Host 'Commit cancelled. Update countrydata, and commit again.'

        git -C $repositoryPath restore --worktree -- $countryDataPath

        exit 1
    }

    git -C $repositoryPath add -- $countryDataPath
}
