[CmdletBinding()]
param([string]$SpecificCli = '', [switch]$DryRun, [switch]$Json)
$manager = Join-Path $env:USERPROFILE '.ai-cli\tools\ai-cli.mjs'
if (-not (Test-Path $manager)) {
    $root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $manager = Join-Path $root 'tools\ai-cli.mjs'
}
$cliName = if ($SpecificCli) { $SpecificCli } else { 'all' }
$managerArgs = @($manager, 'update', $cliName)
if ($DryRun) { $managerArgs += '--dry-run' }
if ($Json) { $managerArgs += '--json' }
& node @managerArgs
exit $LASTEXITCODE
