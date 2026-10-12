# 命令与工具使用手册索引

本目录集中管理本机 Windows 与 WSL 环境下的所有快捷命令、CLI 工具、环境增强与维护手册。

---

## 一、AI CLI 工具指令表（核心手册）

### 1. OpenAI Codex CLI
* **[codex指令表.md](./codex指令表.md)**  
  OpenAI Codex CLI 全量会话指令、启动参数、权限模式（`cx`/`cxf`/`cxw`/`cxm`/`cxd`）与日常操作速查（截图粘贴、多行输入、文件引用、Shell 执行等）。

### 2. Claude Code CLI
* **[claude指令表.md](./claude指令表.md)**  
  Claude Code CLI 全量斜杠指令（`/compact`/`/clear`/`/review`/`/security-review` 等）、键盘快捷键（`Ctrl+V` 粘贴截图、`\`+`Enter` 换行等）、CLI 参数（`-p`/`-c`/`--model`/`--allowedTools` 等）与日常操作速查。

### 3. Hermes Agent
* **[hermes指令表.md](./hermes指令表.md)**  
  Hermes Agent 启动方式（`hermes`/`hm`/`hmy`）、多平台使用（CLI/TUI/Desktop/Dashboard）、配置体系（`~/.hermes/`）、技能与记忆系统、日常操作速查。

### 4. Pi Coding Agent
* **[pi指令表.md](./pi指令表.md)**  
  Pi CLI 启动命令（`pi`/`piy`）、斜杠命令（`/models`/`/theme`/`/share`）、思考深度控制（`--thinking`）、Herdr 集成与日常操作速查。

### 5. GitHub Copilot CLI
* **[copilot指令表.md](./copilot指令表.md)**  
  GitHub Copilot CLI 全量指令、多模型与多智能体模式（Fleet）、全自动 YOLO 运行模式（`cpy`）、更新升级与 Herdr 协同调度规范。

### 6. Grok CLI
* **[grok指令表.md](./grok指令表.md)**  
  Grok CLI 启动命令（`grok`/`gk`/`gky`）、配置说明（`~/.grok/`）、YOLO 模式与日常操作速查。

### 6. Gemini CLI / Agy CLI
* **[gemini指令表.md](./gemini指令表.md)**  
  Gemini CLI（`gemini`）与 Agy（`agy`）双工具使用手册：启动参数、子命令、可用模型、多账号管理（`aga`/`asw`/`gsw`）与日常操作速查。

### 7. Kimi Code CLI
* **[kimi指令表.md](./kimi指令表.md)**  
  Kimi Code CLI v1.41.0 全量斜杠命令、键盘快捷键（`Ctrl-V` 粘贴图片、`Ctrl-J` 换行、`Ctrl-S` 运行中转向）、Agent/Shell 双模式、Plan/AFK 模式与日常操作速查。

### 8. CodeBuddy CLI 与 IDE 客户端
* **[codebuddy指令表.md](./codebuddy指令表.md)**  
  CodeBuddy CLI（腾讯 CodeBuddy Code）全量会话指令、多 Agent 与后台 Worker（`--bg`/`--swarm`）、超级授权模式（`cby`/`cbcy`）、升级短命令（`up-cb`）、模型与 MCP 配置、两端 NODE_OPTIONS 冲突规避与日常操作速查。
* **[CodeBuddy-IDE快捷键与使用手册.md](./CodeBuddy-IDE快捷键与使用手册.md)**  
  CodeBuddy IDE 客户端快捷键与功能手册：VS Code 原生通用快捷键（全局搜索 `Ctrl+Shift+F`、文件名搜索 `Ctrl+P`、命令面板 `Ctrl+Shift+P`、多光标编辑等）与 CodeBuddy 专属 AI 快捷键（行内编辑 `Ctrl+I`、对话面板 `Ctrl+L`、`Tab` 补全采纳、`@` 上下文引用、斜杠命令与 Agent 模式）。

---

## 二、多 Agent 协作与管理

### 1. Herdr 管理工具
* **[herdr指令表.md](./herdr指令表.md)**  
  Herdr CLI 核心命令（`herdr agent list`/`prompt`/`wait`）、Pane 管理（`hsync`）、集成安装与日常操作速查。
* **[Herdr-Watchdog使用与安装指南.md](./Herdr-Watchdog使用与安装指南.md)**  
  跨平台 0-Token 异步看门狗工具 `herdr-watch` 的部署、监听与唤醒指南（Git 交付模式、状态监听模式、自定义通知）。
* **[Herdr-Pane名称同步使用手册.md](./Herdr-Pane名称同步使用手册.md)**  
  Windows Terminal 与 WSL Pane 标签名称同步工具 `hsync` 的使用说明与故障处理。

### 2. Agy 账号管理
* **[Agy账号管理使用手册.md](./Agy账号管理使用手册.md)**  
  Agy (Google Antigravity CLI) 多账号切换命令 `aga` 的工作原理、凭据安全管理、槽位绑定与登录流程。

---

## 三、双端统一配置与管理

* **[AI-Agent双端统一管理与新工具使用手册(Hermes-Grok-Pi).md](./AI-Agent双端统一管理与新工具使用手册(Hermes-Grok-Pi).md)**  
  Hermes、Grok、Pi 双端（Windows / WSL）统一配置共享原理、CC Switch 可视化管理、YOLO 模式配置与全局提示词统一切换。

* **[AI-CLI-快捷命令说明.md](./AI-CLI-快捷命令说明.md)**  
  集中维护在 `C:\Users\20636\.ai-cli\` 的双端快捷别名与函数说明（包含 `cdj`、`cdd`、`cx`、`cmy`、批量升级命令等）。

---

## 四、终端与路径互通

### 1. WSL 使用手册
* **[wsl指令表.md](./wsl指令表.md)**  
  WSL 日常使用速查：路径互通（`cdw`/`wcp`）、Windows/WSL 互操作命令、文件操作、常见问题排查。
* **[WSL-Windows路径互通与快速跳转手册(cdw-wcp).md](./WSL-Windows路径互通与快速跳转手册(cdw-wcp).md)**  
  详解 `cdw`（直达目录、免引号、剪贴板直跳）与 `wcp`（路径转换）的使用方法与文件树还原容错机制。

### 2. PowerShell 增强
* **[PowerShell-使用与增强指南.md](./PowerShell-使用与增强指南.md)**  
  Windows PowerShell 7 / Windows Terminal 配置、编码、代理、PSReadLine 智能预测与实用函数。

---

## 五、迁移与备份维护

* **[AI本机环境换机手册.md](./AI本机环境换机手册.md)**  
  本机 AI 开发环境迁移、配置文件备份与新机还原标准化流程。

---

## 六、快捷命令总览速查表

| 工具 | 默认启动 | YOLO/全自动 | 统一更新命令 (`up-xxx`) | 其他常用 |
| :--- | :--- | :--- | :--- | :--- |
| **Codex** | `cx` / `codex` | `cxd` | `up-cx` / `up-codex` | `cxf`, `cxw`, `cxm`, `cxl` |
| **Claude** | `claude` | `cmy` | `up-cc` / `up-claude` | - |
| **Hermes** | `hm` / `hermes` | `hmy` | `up-hm` / `up-hermes` | `henv` |
| **Grok** | `gk` / `grok` | `gky` | `up-gk` / `up-grok` | - |
| **Pi** | `pi` | `piy` | `up-pi` | - |
| **Agy** | `agy` | - | `up-agy` | `aga`, `asw`, `gsw` |
| **Copilot** | `cp` / `copilot` | `cpy` | `up-cp` / `up-copilot` | `copilot -p` |
| **Gemini** | `gemini` | `gemini -y` | `up-gemini` | `gemini -p` |
| **Kimi** | `kimi` | `kimi -y` | `up-km` / `up-kimi` | `kimi -p`, `kimi --afk` |
| **CodeBuddy** | `cb` / `cbc` / `codebuddy` | `cby` / `cbcy` | `up-cb` / `up-codebuddy` | `codebuddy --serve` |
| **Herdr** | `herdr` | - | `up-hdr` / `up-herdr` | `hsync`, `herdr-watch` |
| **Playwright** | `playwright` | - | `up-pw` / `up-playwright` | - |
| **全局一键** | - | - | **`up-all`** / **`up-ai`** | 依次升级以上所有核心 CLI |
| **WSL 跳转** | `cdw` | - | - | `wcp`, `cdj`, `cdd`, `cdc` |

---

## 七、快捷中心维护说明

所有的快捷别名与函数统一维护在以下中心目录，修改后两端自动同步：
* **Windows PowerShell**：`C:\Users\20636\.ai-cli\shell\shortcuts.ps1`
* **WSL Ubuntu Bash**：`C:\Users\20636\.ai-cli\shell\shortcuts.bash`
* **跨端二进制工具**：`C:\Users\20636\.ai-cli\bin`

---

> **最后更新**：2026-09-11  
> **维护者**：周天师
