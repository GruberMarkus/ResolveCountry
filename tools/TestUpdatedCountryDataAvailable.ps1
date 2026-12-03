# Tests whether updated country data is available.

$ErrorActionPreference = 'Stop'

$repositoryPath = Split-Path -Parent $PSScriptRoot

Import-Module $repositoryPath

Update-ResolveCountryData

$countryDataPath = 'ResolveCountry.Data.json.gz'
$gitStatus = git -C $repositoryPath status --porcelain -- $countryDataPath
$updatesFound = [bool]$gitStatus

if (-not $updatesFound) {
    $continue = Read-Host 'Add updated country data to commit? [y/N]'

    if ($continue -match '^(?i:y(?:es)?)$') {
        git add -- $countryDataPath
    } else {
        git -C $repositoryPath reset HEAD -- $countryDataPath
        git -C $repositoryPath restore --source=HEAD --worktree -- $countryDataPath
    }
}
