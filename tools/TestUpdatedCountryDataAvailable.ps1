# Tests whether updated country data is available.

[CmdletBinding()]
param (
    [switch]$NoTerminal
)

$ErrorActionPreference = 'Stop'

$repositoryPath = Split-Path -Parent $PSScriptRoot

Import-Module $repositoryPath

Update-ResolveCountryData

$countryDataPath = 'ResolveCountry.Data.json.gz'
$gitStatus = git -C $repositoryPath status --porcelain -- $countryDataPath
if ($LASTEXITCODE -ne 0) {
    throw "git status failed with exit code $LASTEXITCODE."
}

$updatesFound = [bool]$gitStatus

if ($updatesFound) {
    if ($NoTerminal -and $env:OS -eq 'Windows_NT' -and [Environment]::UserInteractive) {
        Add-Type -AssemblyName System.Windows.Forms
        $choice = [System.Windows.Forms.MessageBox]::Show(
            'Updated country data is available. Add it to this commit?',
            'ResolveCountry',
            [System.Windows.Forms.MessageBoxButtons]::YesNo,
            [System.Windows.Forms.MessageBoxIcon]::Question,
            [System.Windows.Forms.MessageBoxDefaultButton]::Button2
        )
        $includeUpdates = $choice -eq [System.Windows.Forms.DialogResult]::Yes
    } elseif ($NoTerminal) {
        Write-Warning 'Updated country data was left unstaged because no interactive terminal or desktop is available.'
        $includeUpdates = $false
    } else {
        $continue = Read-Host 'Add updated country data to commit? [y/N]'
        $includeUpdates = $continue -match '^(?i:y(?:es)?)$'
    }

    if ($includeUpdates) {
        git -C $repositoryPath add -- $countryDataPath
    } else {
        git -C $repositoryPath reset HEAD -- $countryDataPath
        if (-not $NoTerminal) {
            git -C $repositoryPath restore --source=HEAD --worktree -- $countryDataPath
        }
    }
} else {
    Write-Host 'Country data is up to date; no prompt is needed.'
}
