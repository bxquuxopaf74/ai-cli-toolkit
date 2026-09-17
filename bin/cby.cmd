@echo off
setlocal
set "OLD_NODE_OPTIONS=%NODE_OPTIONS%"
set "NODE_OPTIONS=%NODE_OPTIONS:--no-deprecation=%"
set "CODEBUDDY_IS_SANDBOX=1"
call codebuddy --dangerously-skip-permissions --permission-mode bypassPermissions --subagent-permission-mode bypassPermissions %*
endlocal
