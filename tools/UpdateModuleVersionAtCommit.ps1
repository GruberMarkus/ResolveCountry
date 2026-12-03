# Runs on pre-commit to update the module version in the manifest file based on the number of commits in the repository.
#
# .githooks is enabled by running the following configuration once:
#   git config core.hooksPath .githooks

$count = [int](& git rev-list --count HEAD)
$version = "1.0.$($count + 1)"

Update-ModuleManifest -Path (Join-Path $PSScriptRoot '..\ResolveCountry.psd1') -ModuleVersion $version