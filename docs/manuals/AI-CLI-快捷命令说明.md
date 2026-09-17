# AI CLI 快捷命令说明

更新时间：2026-09-08

## 中心维护位置

所有快捷命令定义现在集中在：

```text
C:\Users\20636\.ai-cli\
```

目录结构：

```text
.ai-cli/
  bin/                 可放跨 Shell 的真实可执行启动器，已加入两端 PATH
  shell/
    shortcuts.ps1      Windows PowerShell 的命令、函数与别名
    shortcuts.bash     WSL Bash 的命令、函数与别名
```

Windows 与 WSL 的脚本语法不同，因此不能共用同一个定义文件；但它们已放在同一中心目录中维护。

## PATH 注入

以下目录已加入 Windows 用户级 PATH，并会在新开 CMD、PowerShell 或终端后生效：

```text
C:\Users\20636\.ai-cli\bin
```

WSL Bash 加载快捷命令时，会将对应路径加入 PATH：

```text
/mnt/c/Users/20636/.ai-cli/bin
```

`bin` 适合未来加入真正的跨 Shell 可执行启动器。`cxd`、`cmy`、`cdj` 等目前是 Shell 函数或别名：其中 `cdj` 必须保持为别名/函数，因为外部程序无法改变当前终端的目录。

## Windows PowerShell

PowerShell Profile 只是加载器，实际定义只在：

```text
C:\Users\20636\.ai-cli\shell\shortcuts.ps1
```

| 命令 | 实际执行 | 说明 |
| --- | --- | --- |
| `codex` | Windows Codex 包装函数 | 先同步 Windows 会话路径，再调用 Volta Codex。 |
| `cx` | `codex` | 默认 Codex。 |
| `cxf` | `codex --full-auto` | 自动执行模式。 |
| `cxw` | `codex -a never -s workspace-write` | 无审批，可写工作区。 |
| `cxm` | `codex -a never -s danger-full-access` | 高风险：完整文件系统权限。 |
| `cxd` | `codex --dangerously-bypass-approvals-and-sandbox` | 最高风险：跳过审批与沙箱。 |
| `cxl` | `list_sessions.py` | 列出 Codex 会话。 |
| `henv` | 激活 Hermes 环境 | 优先激活 `D:\tools\hermes-env`；不存在时使用 Hermes 自带 venv。 |
| `cmy` | `claude --dangerously-skip-permissions` | 高风险：跳过 Claude 权限确认。 |
| `hm` | `hermes` | 默认 Hermes 交互会话。 |
| `hmy` | `hermes --yolo` | Hermes 最高权限 YOLO 模式（全自动执行工具与脚本）。 |
| `gk` | `grok` | 默认 Grok 启动。 |
| `gky` | `grok --always-approve --permission-mode bypassPermissions` | Grok 最高权限模式（双重放行：跳过所有审批与权限检查）。 |
| `cb` / `cbc` | `codebuddy` 安全包装函数 | 默认 CodeBuddy 启动（自动过滤 `$env:NODE_OPTIONS='--no-deprecation'` 规避冲突）。 |
| `cby` / `cbcy` | `CODEBUDDY_IS_SANDBOX=1 codebuddy --dangerously-skip-permissions --permission-mode bypassPermissions --subagent-permission-mode bypassPermissions` | CodeBuddy 超级授权 YOLO 模式（沙箱标记+旁路审批+子代理直通，高危操作免阻断）。 |
| `piy` | `pi -a` | Pi 自动信任项目配置模式（工具天然全自主直跑）。 |
| `aga` | Agy 多账号管理 | `list/status/login/capture/use/verify`，不输出凭据。 |
| `hsync` | 同步 Herdr pane 名 | `--dry-run` 仅预览，默认执行同步。 |

## 升级 CLI

升级命令也在中心脚本中维护。升级会联网下载最新版本；请先结束正在运行的对应 CLI，尤其是 Windows 上的 Codex，以免 Volta 文件被占用。

| 统一快捷命令 (`up-xxx`) | 兼容别名 (`up-xxx` / `update-xxx`) | 底层升级机制 | Windows PowerShell / WSL Ubuntu 行为 |
| --- | --- | --- | --- |
| `up-cx` | `up-codex` / `update-cx` / `update-codex` / `cx-up` | Volta (`@openai/codex`) | 用 Volta 升级 Codex，并输出版本。 |
| `up-cc` | `up-claude` / `update-cc` / `update-claude` | Volta (`@anthropic-ai/claude-code`) | 用 Volta 升级 Claude Code，并输出版本。 |
| `up-cb` | `up-cbc` / `up-codebuddy` / `update-cb` / `update-codebuddy` / `cb-up` | Volta (`@tencent-ai/codebuddy-code`) | 自动清理 NODE_OPTIONS 冲突后升级 CodeBuddy，并输出版本。 |
| `up-gk` | `up-grok` / `update-gk` / `update-grok` | 原生 `grok update` | 调用 Grok 原生升级子命令更新版本。 |
| `up-pi` | `update-pi` | Volta (`@earendil-works/pi-coding-agent`) | 用 Volta 升级 Pi Coding Agent，并输出版本。 |
| `up-hm` | `up-hermes` / `update-hm` / `update-hermes` | 原生 `hermes update` | 激活环境后调用 Hermes 原生更新。 |
| `up-km` | `up-kimi` / `update-km` / `update-kimi` | uv tool (`kimi-cli`) | 用 `uv tool upgrade kimi-cli` 升级 Kimi CLI，并输出版本。 |
| `up-hdr` | `up-herdr` / `update-hdr` / `update-herdr` | 原生 `herdr update` | 调用 Herdr 原生更新子命令，并输出版本。 |
| `up-agy` | `update-agy` | 原生 `agy update` | 调用 Agy 原生升级子命令，并输出版本。 |
| `up-pw` | `up-playwright` / `update-pw` / `update-playwright` | Volta (`@playwright/test` + `@playwright/mcp`) | 用 Volta 升级 Playwright Test 与 Playwright MCP。 |
| `up-gemini` | `update-gemini` | Volta (`@google/gemini-cli`) | 可选升级 Google 官方 Gemini CLI。 |
| `up-all` / `up-ai` | `update-all` / `update-ai-clis` | 全量批量升级 | 依次检测并更新以上所有 AI CLI/工具；某项失败仍会继续其余项，并在结尾汇总失败项。 |

> **统一规范**：所有更新命令统一以 **`up-`** 作为首选前缀，支持**高频简称**（如 `up-cx`, `up-cc`, `up-cb`, `up-gk`, `up-hm`, `up-km`, `up-hdr`, `up-pw`）与**完整名称**（如 `up-codex`, `up-claude`, `up-codebuddy`, `up-grok`, `up-hermes`, `up-kimi`, `up-herdr`, `up-playwright`）。同时无缝兼容历史的 `update-*` 命令。升级均在 Windows 与 WSL 两端保持完全一致。

## WSL Ubuntu Bash

WSL 的兼容加载文件仍是 `~/.bash_aliases`，它只负责加载：

```text
/mnt/c/Users/20636/.ai-cli/shell/shortcuts.bash
```

| 命令 | 实际执行 | 说明 |
| --- | --- | --- |
| `cx` | `/usr/local/bin/codex` | 默认 Codex 包装入口。 |
| `cxf` | `codex --full-auto` | 自动执行模式。 |
| `cxw` | `codex -a never -s workspace-write` | 无审批，可写工作区。 |
| `cxm` | `codex -a never -s danger-full-access` | 高风险：完整文件系统权限。 |
| `cxd` | `codex --dangerously-bypass-approvals-and-sandbox` | 最高风险：跳过审批与沙箱。 |
| `cxl` | WSL `list_sessions.py` | 列出 Codex 会话。 |
| `cmy` / `claude-yolo` | `claude --dangerously-skip-permissions` | 高风险。 |
| `cb` / `cbc` | `codebuddy` 安全包装函数 | 默认 CodeBuddy 启动（自动清理 NODE_OPTIONS 冲突）。 |
| `cby` / `cbcy` | `CODEBUDDY_IS_SANDBOX=1 codebuddy --dangerously-skip-permissions --permission-mode bypassPermissions --subagent-permission-mode bypassPermissions` | CodeBuddy 超级授权 YOLO 模式（完全免审批直通）。 |
| `asw` / `gsw` | `aga use` | Agy 账号切换兼容入口。 |
| `cdj` / `cds` / `cdd` / `cdc` | 目录跳转 | 分别进入常用 Java、STM、D 盘和 Windows 用户目录。 |
| `cdw` | 智能 Windows 路径跳转 | 直跳 Windows 目录；支持无参剪贴板直达、免引号粘贴容错与文件父目录识别。 |
| `wcp` | Windows 路径转 WSL 格式 | 将 Windows 剪贴板或参数转换为 WSL POSIX 路径输出。 |
| `up-cx` / `up-cc` / `up-cb` / `up-gk` / `up-pi` / `up-hm` / `up-km` / `up-hdr` / `up-agy` / `up-pw` | 统一更新对应 CLI | 统一 `up-*` 前缀，升级后输出实际版本。 |
| `up-all` / `up-ai` | 全局批量升级 | 依次检测并更新所有核心 AI CLI。 |
| `hsync` | Windows Herdr server 桥接 | 与 PowerShell 查看并同步同一组 pane。 |

## 真正的 CLI bin

真正的 `codex`、`claude` 仍由 Windows/WSL 各自的 Volta 管理；当前实际 Google CLI 使用 Agy，未使用的 Gemini CLI 保持非必需：

```text
Windows: C:\Users\20636\AppData\Local\Volta\bin\
WSL:     ~/.volta/bin/
```

不要手动修改这些 Volta shim。快捷命令只应修改 `.ai-cli/shell/shortcuts.ps1` 或 `.ai-cli/shell/shortcuts.bash`。

## CC Switch 托管配置

三个 CLI 的 Provider、Prompt、Skills 与 MCP 均由 CC Switch 统一管理。不要使用快捷命令直接编辑 `.codex/config.toml`、`.claude.json`、`.gemini/settings.json` 或 Agy MCP 镜像；在 CC Switch 中修改并等待同步即可。

Windows 与 WSL 通过共享链接使用同一组 CC Switch 投影。换机时 CC Switch 数据通过其云同步恢复，本机迁移包只恢复 Shell、UI、审批偏好、信任目录和辅助工具。

## 生效方式

- 修改 `shortcuts.ps1` 后：新开 PowerShell，或执行 `. $PROFILE`。
- 修改 `shortcuts.bash` 后：执行 `source ~/.bash_aliases`，或重开 Ubuntu 终端。
- 新增真正的跨 Shell 启动器：放入 `.ai-cli\bin`，并提供 Windows `.cmd` 与 WSL Bash 两种版本。
