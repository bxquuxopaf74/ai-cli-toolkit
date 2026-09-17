# 01 - 双端架构与跨平台治理设计

## 1. 架构背景与定位

在复杂 AI Agent 开发实践中，开发人员通常在 **Windows 宿主系统** 与 **WSL 2 Linux 子系统** 之间频繁切换：
- **WSL 2 环境**：运行 Herdr 多 Agent 编排终端、原生 POSIX 守护进程、各种 Bash 自动化脚本、Docker/Dev Container 等；
- **Windows 宿主**：管理日常开发 IDE、代码仓库物理分区（`D:\` 盘挂载）、图形化浏览器调试工具（Chrome DevTools MCP）、系统代理（如 Clash/V2Ray）以及 Windows 原生 CLI。

为了让多 Agent 编排平台（如 `herdr-toolkit`）能够无缝调度两端的所有 AI CLI，必须统一解决**路径不一致、命令别名断层、代理穿透困难、权限确认弹窗阻断**等问题。

本项目（`ai-cli-toolkit`）即为多 Agent 编排环境的**前置基座（Prerequisite Environment）**。

---

## 2. 总体架构拓扑图

```
+-------------------------------------------------------------------------+
|                          Windows 宿主 (Win 11)                           |
|                                                                         |
|  [用户主目录 C:\Users\<user>\.ai-cli]                                    |
|   ├── bin/                 (跨端通用工具: cby, chrome-devtools-mcp 等)     |
|   └── shell/shortcuts.ps1  (PowerShell 核心函数、别名、更新器、UTF-8 编码) |
|                                                                         |
|  [统一技能中心 C:\Users\<user>\.cc-switch\skills]                         |
|   └── 软链接分发 -> .codex/skills, .claude/skills, .gemini/skills ...   |
+------------------------------------+------------------------------------+
                                     |
               (9P 文件系统共享挂载 /mnt/c/ 与 /mnt/d/)
                                     |
+------------------------------------+------------------------------------+
|                         WSL 2 Ubuntu 子系统                             |
|                                                                         |
|  [用户主目录 /home/ubuntu/]                                              |
|   ├── ~/.bash_aliases      (指向挂载的 shortcuts.bash)                  |
|   ├── ~/.claude            (软链接 -> /mnt/c/Users/<user>/.claude)       |
|   ├── ~/.gemini            (软链接 -> /mnt/c/Users/<user>/.gemini)       |
|   └── ~/.codex/skills      (软链接 -> /mnt/c/Users/<user>/.codex/skills) |
|                                                                         |
|  [网络与路径穿透]                                                       |
|   ├── WSLENV: HTTP_PROXY/w:HTTPS_PROXY/w (自动穿透代理至 Win 程序)      |
|   └── wcp / cdw 智能路径转换 (剪贴板路径、反斜杠转义贪心自动修复)         |
+-------------------------------------------------------------------------+
```

---

## 3. 核心机制解析

### 3.1 跨端路径智能无缝转换 (`wcp` & `cdw`)
在 WSL 中操作 Windows 路径时，常常遭遇两个痛点：
1. 从 Windows 资源管理器复制的路径带有反斜杠（如 `D:\AI项目开发\demo`），在 Bash 中直接粘贴未加引号会导致反斜杠被转义吞噬（变成 `D:AI项目开发demo`）；
2. 跨盘符路径映射繁琐。

**解决方案**：
* `wcp`（Windows Clipboard to Posix）：
  * 自动读取 Windows 剪贴板；
  * 若反斜杠被 Shell 转义吞噬，启动智能贪心树搜索算法（Greedy Tree Walk），在 `/mnt/d/` 等真实文件系统中匹配最长有效目录名，**100% 自动恢复被破坏的原始路径**；
* `cdw`（Change Directory Windows）：
  * 接受剪贴板或命令行入参；若目标是文件，**自动进入该文件所在目录**；若目标是目录，直接跳转，彻底消除两端切换阻碍。

### 3.2 环境变量双向穿透 (`WSLENV`)
通过在 WSL 初始化时配置：
```bash
export WSLENV="HTTP_PROXY/w:HTTPS_PROXY/w:ALL_PROXY/w:NO_PROXY/w:$WSLENV"
```
当在 WSL 终端中启动 `agy.exe`（Windows 原生二进制）时，Windows 程序将自动继承 WSL 当前生效的本地代理配置，无需在 Windows 端重复设置环境变量。

### 3.3 集中维护与单源真理（Single Source of Truth）
所有快捷命令与工具脚本存放在集中工程内，并部署到 `~/.ai-cli`：
- 修改一次 `shortcuts.ps1`，所有 PowerShell 实例立即受惠；
- 修改一次 `shortcuts.bash`，所有 WSL 实例立即受惠；
- 两端共享 MCP 配置文件与中央技能库。
