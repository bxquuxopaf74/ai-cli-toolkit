$script:AiCliManager = Join-Path $PSScriptRoot '..\tools\ai-cli.mjs'
function ai-cli { & node $script:AiCliManager @args }
function cli-status { ai-cli status @args }
function cli-doctor { ai-cli doctor @args }
if ((Get-Alias cp -ErrorAction SilentlyContinue).Definition -eq 'copilot') {
    Remove-Item Alias:cp -Force
    Set-Alias cp Copy-Item -Scope Global
}
Remove-Item Alias:cpy -Force -ErrorAction SilentlyContinue
function cpl { & copilot @args }
function cpy { & copilot --allow-all @args }
function update-codex { ai-cli update codex @args }
function update-claude { ai-cli update claude @args }
function update-codebuddy { ai-cli update codebuddy @args }
Remove-Item Alias:update-copilot -Force -ErrorAction SilentlyContinue
function update-copilot { ai-cli update copilot @args }
function update-gemini { ai-cli update gemini @args }
function update-pi { ai-cli update pi @args }
function update-grok { ai-cli update grok @args }
function update-hermes { ai-cli update hermes @args }
function update-kimi { ai-cli update kimi @args }
function update-agy { ai-cli update agy @args }
function update-playwright { ai-cli update playwright @args; if ($LASTEXITCODE -eq 0) { ai-cli update playwright-mcp @args } }
function update-ai-clis { ai-cli update all @args }
$localOverrides = Join-Path $PSScriptRoot 'shortcuts.local.ps1'
if (Test-Path $localOverrides) { . $localOverrides }
