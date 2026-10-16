# AI CLI Toolkit (AI CLI 环境治理与双端协同套件)

首次安装、其他电脑更新、Linux/WSL 与 Windows 操作步骤见 [安装与更新教程](docs/install-update.md)。本次统一管理功能在 `develop` 分支。

> **定位说明**：本项目是多 Agent 编排终端 [`herdr-toolkit`](file:///D:/ai-coding/herdr-toolkit) 的**官方前置环境（Prerequisite Environment）**与多 CLI 治理套件。

## 统一管理（新增）

```bash
ai-cli status                   # 本地版本、路径、来源、增强状态
ai-cli doctor                   # PATH 遮蔽与配置诊断
ai-cli check                    # 只读查询稳定渠道更新
ai-cli update all --dry-run      # 预览已安装 CLI 的更新命令
ai-cli enhance status           # 查看增强器
```

`cpy` 是 Copilot 全授权启动，`cpl` 不额外添加权限参数；`cp` 恢复系统复制命令。
Linux/WSL 安装管理工具：`bash scripts/install.sh --shortcuts-only`，可追加 `--dry-run`。
本命令不会升级 CLI 本体。详细说明见 [统一管理手册](docs/05-cli-management.md)。

---

## 🌟 核心价值与解决的痛点

在基于 Windows + WSL 2 的多 Agent（Codex、Claude、CodeBuddy、Agy 等）协同开发场景中，常面临以下痛点：
1. **命令繁琐易中断**：每次启动不同 CLI 都需要记忆冗长的免审核或绕过沙箱参数（如 `--dangerously-bypass-approvals-and-sandbox`、`--dangerously-skip-permissions`）；
2. **两端环境割裂**：Windows 宿主与 WSL 终端间的路径转换（`wcp`/`cdw`）、代理穿透（`WSLENV`）缺乏统一治理；
3. **升级版本分散**：十多款 AI CLI 采用不同包管理器（Volta、npm、pip、uv、self-update），难以统一一键批量升级；
4. **技能分散难维护**：各 CLI 各自为政，没有中心化的技能共享与双端软链接映射；
5. **底座缺失配置难**：初次配置或在新机部署时，缺少 Volta、Node.js LTS 或 uv 常常导致安装阻断。

**AI CLI Toolkit** 彻底解决了上述所有问题，通过模块化自选安装与**底座依赖自动自愈（自动检测并安装 Volta / Node.js LTS / uv）**，为开发者提供一个**开箱即用、无缝免审核、双端协同**的 AI CLI 底座。

---

## 🚀 快速开始

### 1. Windows PowerShell 端安装

在 PowerShell 中进入本项目根目录：

```powershell
# 交互式自选安装（提供组件勾选菜单）
.\scripts\install.ps1

# 或一键全量静默安装（推荐）
.\scripts\install.ps1 -All
```

### 2. WSL Ubuntu 端安装

在 WSL 终端中执行：

```bash
# 交互式安装
./scripts/install.sh

# 或一键全量静默安装
./scripts/install.sh --all
```

### 3. 原生 Linux Server 端（非 WSL）

服务器/容器等**原生 Linux** 环境由安装器自动选择 `shell/shortcuts.server.bash`，同时部署管理器、托管快捷命令和个人配置加载入口：

```bash
bash scripts/install.sh --shortcuts-only
source ~/.bash_aliases
ai-cli status
```

> **密钥约定**：`shortcuts.server.bash` 不含任何密钥。本机的 `GEMINI_API_KEY` / `DASHSCOPE_API_KEY` / `FEISHU_APP_SECRET`
> 请放在**未纳入版本管理**的 `~/.ai-cli/secrets.env`（建议 `chmod 600`），脚本会自动 source。
> 切勿把真实密钥提交到仓库。

---

## 🛠️ 项目架构与目录结构

```text
ai-cli-toolkit/
├── .gitignore                      # Git 忽略规则
├── README.md                       # 本说明文档
├── docs/                           # 深度设计与使用手册
│   ├── 01-architecture.md          # 双端架构与跨平台治理设计
│   ├── 02-installation-guide.md    # 模块化安装、自选与卸载手册
│   ├── 03-cli-reference.md         # 11 款 AI CLI 清单、快捷命令与升级表
│   ├── 04-cc-switch-and-skills.md  # cc-switch 双端纳管与 Gemini/Agy 技能发现
│   └── manuals/                    # 20 本全量指令表、IDE 快捷键与换机手册
├── bin/                            # 跨端通用启动器 (aga, cby, chrome-devtools-mcp 等)
├── tools/                          # 核心跨端工具引擎 (如 agy_accounts.py)
├── shell/                          # 核心 Shell 快捷命令中心
│   ├── shortcuts.ps1               # Windows PowerShell 核心快捷命令与更新器
│   ├── shortcuts.bash              # WSL Ubuntu Bash 核心快捷命令与路径转换
│   └── shortcuts.server.bash       # 原生 Linux Server Bash 核心快捷命令与 up-all 更新器
├── modules/                        # 模块化引擎
│   ├── powershell/                 # PowerShell Profile 挂载与纯净卸载
│   ├── wsl/                        # WSL .bash_aliases 挂载与纯净卸载
│   ├── clis/                       # 各 CLI 工具的安装/更新脚本 (Volta/uv)
│   └── integration/                # cc-switch 双端纳管与双端连通性健康校验
├── scripts/                        # 顶层安装与卸载总入口 (支持自选交互)
│   ├── install.ps1 / uninstall.ps1 # Windows 主安装器与主卸载器
│   └── install.sh / uninstall.sh   # WSL 主安装器与主卸载器
└── tests/                          # 自动化测试与语法校验
```

---

## ⚡ 常用快捷命令速查

### 1. 免审核全授权模式（Herdr 推荐启动方式）
* `cxd`：启动 **Codex** 最高免审核与沙箱绕过模式；
* `cmy`：启动 **Claude Code** 免确认权限全自动模式；
* `cby`：启动 **CodeBuddy** 免确认沙箱模式；
* `hmy`：启动 **Hermes** `--yolo` 模式；
* `gky`：启动 **Grok** 免审批模式；
* `piy`：启动 **Pi** 自动审批模式；
* `asw <name>` / `gsw <name>`：一键切换 Google Agy / Gemini 账号。

### 2. 智能跨端路径转换 (WSL)
* `cdw <path>`：直接进入剪贴板中或反斜杠路径（若是文件自动进入其所在目录）；
* `wcp`：读取 Windows 剪贴板并输出有效 POSIX 路径，**自动通过贪心算法修复缺失反斜杠的路径**；
* `open`：直接在 Windows Explorer 打开当前目录。

### 3. 一键批量升级 (双端均支持)
* `up-ai` / `up-all`：**依次自动升级所有 10+ 款 AI CLI 工具并输出各版本状态**；
* `up-cx`：升级 Codex；
* `up-cc`：升级 Claude Code；
* `up-cb`：升级 CodeBuddy；
* `up-hm`：升级 Hermes；
* `up-gk`：升级 Grok；
* `up-pi`：升级 Pi；
* `up-km`：升级 Kimi；
* `up-hdr`：升级 Herdr；
* `up-agy`：升级 Agy；
* `up-gemini`：升级 Gemini CLI；
* `up-pw`：升级 Playwright Test & MCP。

---

## 🔄 双端技能统一管理 (cc-switch & Gemini/Agy)

本项目完全对齐 `cc-switch` 统一技能治理规范：
1. **技能单一真实源**：统一在 `C:\Users\<user>\.cc-switch\skills\` 下管理；
2. **跨端软链接自动映射**：WSL 中的 `~/.gemini`、`~/.claude`、`~/.codex/skills` 自动软链接到 Windows 对应目录；
3. **Gemini 与 Agy 自动发现**：`~/.gemini/skills` 目录为 Google Gemini 与 Agy 共享，通过 cc-switch 分发后两端立刻生效。

---

## 🧪 验证与健康检查

在任意时刻，可执行以下命令对双端环境健康度进行全盘体检：

```powershell
python D:\ai-coding\ai-cli-toolkit\modules\integration\verify-dual-env.py
```
