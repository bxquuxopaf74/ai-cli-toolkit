#!/usr/bin/env python3
"""
测试 shortcuts.ps1 与 shortcuts.bash 的语法完整性与别名覆盖度
"""

from __future__ import annotations

import os
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SHELL_DIR = ROOT / "shell"


def test_shortcuts_files_exist():
    assert (SHELL_DIR / "shortcuts.ps1").is_file(), "shortcuts.ps1 should exist"
    assert (SHELL_DIR / "shortcuts.bash").is_file(), "shortcuts.bash should exist"


def test_bash_syntax():
    bash_file = SHELL_DIR / "shortcuts.bash"
    res = subprocess.run(
        [shutil.which("bash") or "bash", "-n", str(bash_file)],
        capture_output=True,
        text=True,
    )
    assert res.returncode == 0, f"Bash syntax check failed: {res.stderr}"


def test_bash_required_aliases():
    bash_content = (SHELL_DIR / "shortcuts.bash").read_text(encoding="utf-8")
    required_keywords = [
        "cxd",
        "cmy",
        "cby",
        "hmy",
        "gky",
        "piy",
        "cdw",
        "wcp",
        "up-ai",
        "up-cx",
        "up-cc",
        "up-cb",
        "up-agy",
        "up-hdr",
        "up-dsh",
    ]
    for kw in required_keywords:
        assert kw in bash_content, f"Keyword '{kw}' must be present in shortcuts.bash"


def test_ps1_required_definitions():
    ps1_content = (SHELL_DIR / "shortcuts.ps1").read_text(encoding="utf-8")
    required_keywords = [
        "function cxd",
        "function cmy",
        "function cby",
        "function update-codex",
        "function update-ai-clis",
        "Set-Alias up-cx",
        "Set-Alias up-cc",
        "Set-Alias up-dsh",
        "Set-Alias up-ai",
    ]
    for kw in required_keywords:
        assert kw in ps1_content, f"Definition '{kw}' must be present in shortcuts.ps1"


if __name__ == "__main__":
    test_shortcuts_files_exist()
    print("test_shortcuts_files_exist: PASSED")
    test_bash_syntax()
    print("test_bash_syntax: PASSED")
    test_bash_required_aliases()
    print("test_bash_required_aliases: PASSED")
    test_ps1_required_definitions()
    print("test_ps1_required_definitions: PASSED")
    print("\nALL SYNTAX & ALIAS TESTS PASSED!")
