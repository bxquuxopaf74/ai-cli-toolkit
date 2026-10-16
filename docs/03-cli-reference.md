# 03 - AI CLI 清单、快捷命令与升级命令大全

## 1. 核心 AI CLI 清单

本项目统一纳管以下工具主流 AI CLI 与多 Agent 编排工具：

| 工具名称 | 对应命令 | 底层包管理器 / 安装源 | 免审核授权参数 |
| :--- | :--- | :--- | :--- |
| **OpenAI Codex** | `codex` | Volta / `@openai/codex` | `--dangerously-bypass-approvals-and-sandbox` |
| **Claude Code** | `claude` | Volta / `@anthropic-ai/claude-code` | `--dangerously-skip-permissions` |
| **CodeBuddy** | `codebuddy` | Volta / `@tencent-ai/codebuddy-code` | `--dangerously-skip-permissions --permission-mode bypassPermissions` |
| **Hermes Agent** | `hermes` | Python venv / uv | `--yolo` |
| **Grok CLI** | `grok` | Volta / grok CLI | `--always-approve --permission-mode bypassPermissions` |
| **Pi Coding Agent** | `pi` | Volta / `@earendil-works/pi-coding-agent` | `-a` |
| **Kimi CLI** | `kimi` | uv tool / `kimi-cli` | 自动执行 |
| **Google Agy** | `agy` | Native Go / Binary | `--yolo` |
| **GitHub Copilot CLI** | `copilot` | Volta / `@github/copilot` 或原生安装 | `--allow-all` |
| **Google Gemini CLI** | `gemini` | Volta / `@google/gemini-cli` | `-y --skip-trust` |
| **Playwright MCP** | `playwright-mcp` | Volta / `@playwright/mcp` | N/A |
| **Herdr** | `herdr` | Native Rust Binary | N/A |

---

## 2. 常用操作快捷别名 (PowerShell & WSL 通用)

| 简写别名 | 完整命令对应 | 用途与说明 |
| :--- | :--- | :--- |
| `cx` | `codex` | 启动 Codex 普通模式 |
| `cxf` | `codex --full-auto` | 启动全自动模式（仍保留常规沙箱） |
| `cxw` | `codex -a never -s workspace-write` | 允许写入工作区文件，不询问 |
| `cxm` | `codex -a never -s danger-full-access` | 允许访问全盘文件系统 |
| `cxd` | `codex --dangerously-bypass-approvals-and-sandbox` | **最高权限免审核启动**（在 Herdr 中推荐） |
| `cxl` | `python ~/.codex/scripts/list_sessions.py` | 列出最近的 Codex 会话列表及会话 ID |
| `cmy` | `claude --dangerously-skip-permissions` | **Claude 免确认全自动模式** |
| `cby` / `cbcy` | `codebuddy --dangerously-skip-permissions ...` | **CodeBuddy 免确认沙箱模式** |
| `hmy` | `hermes --yolo` | Hermes 免确认运行 |
| `gky` | `grok --always-approve ...` | Grok 免审批运行 |
| `piy` | `pi -a` | Pi 自动审批运行 |
| `asw` / `gsw` | `aga use <name>` | 切换 Google Agy / Gemini 账号凭据 |
| `cdw <path>` | 智能进入 Windows 路径 | 支持直接从剪贴板或反斜杠中快速跳转目录 |
| `wcp` | 获取剪贴板中的 POSIX 路径 | 自动恢复反斜杠转义破损的路径 |
| `open` | `explorer.exe` | 在 Windows 文件管理器中打开当前目录 |

---

## 3. 统一升级命令表 (一键更新)

所有 CLI 的更新命令以 `up-xxx` 为核心，向下兼容 `update-xxx` 与 `xxx-up`：

| 目标 CLI | 主升级命令 | 兼容别名 | 底层执行动作 |
| :--- | :--- | :--- | :--- |
| **Codex** | `up-cx` | `up-codex`, `update-cx`, `cx-up` | `volta install @openai/codex` |
| **Claude** | `up-cc` | `up-claude`, `update-cc` | `volta install @anthropic-ai/claude-code` |
| **CodeBuddy**| `up-cb` | `up-cbc`, `up-codebuddy`, `cb-up` | `volta install @tencent-ai/codebuddy-code` |
| **Hermes** | `up-hm` | `up-hermes`, `update-hm` | `hermes update` |
| **Grok** | `up-gk` | `up-grok`, `update-gk` | `grok update` |
| **Pi** | `up-pi` | `update-pi` | `pi update` (或 Volta 重装) |
| **Kimi** | `up-km` | `up-kimi`, `update-km` | `uv tool upgrade kimi-cli` |
| **Herdr** | `up-hdr`| `up-herdr`, `update-hdr` | `herdr update` |
| **Agy** | `up-agy`| `update-agy` | `agy update` |
| **Gemini** | `up-gemini` | `update-gemini` | `volta install @google/gemini-cli` |
| **Playwright**| `up-pw` | `up-playwright`, `update-pw` | 更新 Playwright Test 与 MCP 运行库 |
| **全部更新**| `up-ai` | `up-all`, `update-all` | **依次批量更新上述所有 CLI 并汇总失败项** |

---

## 4. 全量专用指令表与手册索引 (`docs/manuals/`)

本项目内置了各 AI CLI 工具详尽的使用手册、斜杠命令与操作指南（共 20 本核心手册）：

- **Codex**: [`codex指令表.md`](./manuals/codex指令表.md) - 全量会话指令、审批参数与日常速查
- **Claude Code**: [`claude指令表.md`](./manuals/claude指令表.md) - 斜杠命令、快捷键与自动化参数
- **CodeBuddy**: [`codebuddy指令表.md`](./manuals/codebuddy指令表.md) 与 [`CodeBuddy-IDE快捷键与使用手册.md`](./manuals/CodeBuddy-IDE快捷键与使用手册.md) - 多 Agent / Worker 架构与 IDE 快捷键
- **Hermes**: [`hermes指令表.md`](./manuals/hermes指令表.md) - 长期记忆、人设 SOUL.md 与 TUI/CLI 使用
- **Pi**: [`pi指令表.md`](./manuals/pi指令表.md) - 思考深度控制、模型切换与项目信任
- **Grok**: [`grok指令表.md`](./manuals/grok指令表.md) - 启动配置与 YOLO 模式
- **Gemini / Agy**: [`gemini指令表.md`](./manuals/gemini指令表.md) 与 [`Agy账号管理使用手册.md`](./manuals/Agy账号管理使用手册.md) - 多账号切换工具 `aga` 工作原理与槽位管理
- **Kimi**: [`kimi指令表.md`](./manuals/kimi指令表.md) - Agent/Shell 双模式与 Plan/AFK 模式
- **Herdr 与 看门狗**: [`herdr指令表.md`](./manuals/herdr指令表.md)、[`Herdr-Watchdog使用与安装指南.md`](./manuals/Herdr-Watchdog使用与安装指南.md) 及 [`Herdr-Pane名称同步使用手册.md`](./manuals/Herdr-Pane名称同步使用手册.md)
- **终端增强与路径**: [`wsl指令表.md`](./manuals/wsl指令表.md)、[`WSL-Windows路径互通与快速跳转手册(cdw-wcp).md`](./manuals/WSL-Windows路径互通与快速跳转手册(cdw-wcp).md) 与 [`PowerShell-使用与增强指南.md`](./manuals/PowerShell-使用与增强指南.md)
- **环境治理与换机**: [`AI本机环境换机手册.md`](./manuals/AI本机环境换机手册.md) 与 [`AI-CLI-快捷命令说明.md`](./manuals/AI-CLI-快捷命令说明.md)


## 统一状态与诊断

`ai-cli status` 显示实际启动版本和托管版本；`ai-cli doctor` 检测多版本遮蔽。
`ai-cli check` 查询更新；`ai-cli update <名称|all> --dry-run` 预览更新。
支持 `--json`，查询超时或离线时明确显示未知。`cpl` / `cpy` 启动 Copilot，`cp` 保留复制用途。
