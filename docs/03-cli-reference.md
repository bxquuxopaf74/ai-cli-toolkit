# 03 - AI CLI 清单、快捷命令与升级命令大全

## 1. 核心 AI CLI 清单

本项目统一纳管以下 11 款主流 AI CLI 与多 Agent 编排工具：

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
