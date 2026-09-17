#!/usr/bin/env python3
"""
测试安装脚本、卸载脚本与模块文件的结构完整性
"""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_scripts_presence():
    required_scripts = [
        ROOT / "scripts" / "install.ps1",
        ROOT / "scripts" / "uninstall.ps1",
        ROOT / "scripts" / "install.sh",
        ROOT / "scripts" / "uninstall.sh",
        ROOT / "modules" / "powershell" / "install-ps.ps1",
        ROOT / "modules" / "powershell" / "uninstall-ps.ps1",
        ROOT / "modules" / "wsl" / "install-wsl.sh",
        ROOT / "modules" / "wsl" / "uninstall-wsl.sh",
        ROOT / "modules" / "clis" / "install-clis.ps1",
        ROOT / "modules" / "clis" / "install-clis.sh",
        ROOT / "modules" / "clis" / "update-clis.ps1",
        ROOT / "modules" / "clis" / "update-clis.sh",
        ROOT / "modules" / "integration" / "setup-cc-switch-sync.ps1",
        ROOT / "modules" / "integration" / "setup-gemini-agy.ps1",
        ROOT / "modules" / "integration" / "verify-dual-env.py",
    ]
    for script in required_scripts:
        assert script.is_file(), f"Missing required module/script: {script}"


def test_docs_presence():
    docs = [
        ROOT / "README.md",
        ROOT / "docs" / "01-architecture.md",
        ROOT / "docs" / "02-installation-guide.md",
        ROOT / "docs" / "03-cli-reference.md",
        ROOT / "docs" / "04-cc-switch-and-skills.md",
    ]
    for doc in docs:
        assert doc.is_file(), f"Missing required documentation: {doc}"


if __name__ == "__main__":
    test_scripts_presence()
    print("test_scripts_presence: PASSED")
    test_docs_presence()
    print("test_docs_presence: PASSED")
    print("\nALL DUAL ENV STRUCTURE TESTS PASSED!")
