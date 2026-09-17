# Shared Command Bin

This directory is on the Windows user PATH and the WSL Bash PATH.

Put only true cross-shell executable launchers here. Shell aliases and functions
are maintained in `../shell/shortcuts.ps1` and `../shell/shortcuts.bash` because
commands that change the current shell state, such as `cdj`, cannot be external
executables.
