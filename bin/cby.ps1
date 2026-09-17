$oldSandbox = $env:CODEBUDDY_IS_SANDBOX
$oldNodeOptions = $env:NODE_OPTIONS
try {
    $env:CODEBUDDY_IS_SANDBOX = '1'
    if ($env:NODE_OPTIONS) {
        $env:NODE_OPTIONS = ($env:NODE_OPTIONS -replace '(?i)--no-deprecation', '').Trim()
    }
    & codebuddy --dangerously-skip-permissions --permission-mode bypassPermissions --subagent-permission-mode bypassPermissions @args
} finally {
    $env:CODEBUDDY_IS_SANDBOX = $oldSandbox
    $env:NODE_OPTIONS = $oldNodeOptions
}
