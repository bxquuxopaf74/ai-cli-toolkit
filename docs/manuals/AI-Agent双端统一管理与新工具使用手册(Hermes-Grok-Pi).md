# AI Agent 双端统一配置管理与新工具使用手册 (Hermes / Grok / Pi)

本手册详细记录了本机在 **Windows 11** 与 **WSL 2 (Ubuntu)** 环境下，针对新加入的 **Hermes**、**Grok**、**Pi** 等 AI Agent CLI 工具的**双端统一配置架构**、**CC Switch 统一管理流**以及**日常使用速查**。

---

## 一、 核心架构与双端共享原理

为了避免在 Windows 与 WSL 两端重复配置 API Key、模型端点与登录凭证，系统采用 **“Windows 作为主配置中心，WSL 软链接映射（Symlink）”** 的设计模式。

```mermaid
graph TD
    CC[CC Switch 可视化管理面板] -->|写入/切换配置| WIN[Windows 宿主目录 C:\Users\20636]
    WIN -->|~/.hermes 软链接| WSL_H[WSL Hermes]
    WIN -->|~/.grok/config.toml 等软链接| WSL_G[WSL Grok]
    WIN -->|~/.pi/agent/models.json 等软链接| WSL_P[WSL Pi]
    WIN -->|~/.claude 软链接| WSL_C[WSL Claude]
    WIN -->|~/.codex 软链接| WSL_X[WSL Codex]
    WIN -->|~/.gemini 软链接| WSL_M[WSL Gemini]
    WIN -->|~/.codebuddy 软链接| WSL_B[WSL CodeBuddy]
```

### 双端配置映射对照表

| 工具名称 | Windows 路径 (`C:\Users\20636\`) | WSL 映射路径 (`/home/ubuntu/`) | 共享内容说明 | 独立/保护内容 |
| :--- | :--- | :--- | :--- | :--- |
| **Hermes** | `.hermes\` | `~/.hermes\` | `config.yaml`, `auth.json`, `.env`, `SOUL.md`, `skills/`, `memories/`, `cron/` 软链接 | `state.db` / `kanban.db`（保留在 WSL 本地 ext4，避免跨 9p 挂载点锁机制引发 `disk I/O error`） |
| **Grok** | `.grok\` | `~/.grok\` | `config.toml`, `installed-plugins`, `sessions` 软链接 | `bin/`（WSL 保留 Linux 原生 ELF 可执行体） |
| **Pi** | `.pi\agent\` | `~/.pi/agent\` | `models.json`, `models-store.json`, `auth.json`, `settings.json`, `extensions`, `sessions` 软链接 | `bin/`（WSL 保留 Linux 原生 `fd` 二进制） |
| **Claude** | `.claude\` | `~/.claude` | 完整目录及 `.claude.json` 软链接 | - |
| **Codex** | `.codex\` | `~/.codex\` | `auth.json`, `config.toml`, `rules`, `skills`, `sessions`, `AGENTS.md` 软链接 | SQLite 数据库留在 WSL 本地保证并发锁性能 |
| **Gemini** | `.gemini\` | `~/.gemini` | 完整目录软链接 | - |
| **CodeBuddy** | `.codebuddy\` 及 `AppData\Local\CodeBuddyExtension\Data\Public\auth\` | `~/.codebuddy\` 及 `~/.local/share/CodeBuddyExtension/Data/Public/auth\` | 完整 `.codebuddy` 目录（`settings.json`, `models.json`, `mcp.json`, `skills/`, `plugins/`, `sessions/`）及官方登录认证凭据 `auth/` 软链接映射 | -（全 JSON/无 SQLite 锁冲突） |

> **关键优势**：在 Windows 端登录或修改任意模型（`models.json`）、技能（`skills/`）或 MCP，WSL 端即时双向共享，**免去在 WSL 内重复登录认证或同步配置**。

---

## 二、 CC Switch 统一管理与配置切换

本机已安装 **CC Switch**（安装目录：`D:\software\CC Switch\cc-switch.exe`，数据目录：`C:\Users\20636\.cc-switch\`）。

### 1. 启用的工具应用
在 CC Switch 设置或 `settings.json` 中，已为新工具开启可视化管理：
- `hermes`：已开启（支持模型参数、提示词、自定义 Provider）
- `grokbuild`（对应 Grok）：已开启
- `pi`：已开启（对应 Pi Coding Agent，自动维护 `models.json`）

### 2. 在 CC Switch 中切换与新增模型
1. 打开 CC Switch 客户端；
2. 顶部/侧边选择对应的工具标签（如 **Pi**、**Hermes**、**GrokBuild**）；
3. **切换渠道**：直接点击目标 Provider（如已配置的 `DeepSeek`、`自己的 (sub2)`、`Grok Official`），点击激活后立即生效；
4. **新增渠道**：点击「添加提供商」，填入 Base URL、API Key 与模型 ID 列表即可，CC Switch 会自动格式化并写入 Windows 对应的主配置文件，WSL 自动同步。

---

## 三、 三大新工具使用手册

### 1. Hermes Agent (`hermes`)

由 Nous Research 开源的自主进化 Coding Agent，具备持久长期记忆与任务复盘自我提升机制。

* **启动方式**：
  ```bash
  # 交互式进入
  hermes

  # 快速切换/查看当前模型
  hermes model

  # 检查更新
  hermes update
  ```
* **个性化设定与记忆**：
  - 人设设定：`~/.hermes/SOUL.md`（两端共享）
  - 任务与长期记忆库：`~/.hermes/memories/`
  - 自定义技能库：`~/.hermes/skills/`
* **当前配置**：
  - 已通过 CC Switch 接入你的专属中转/直连服务（`sub2` 渠道，默认挂载 `gpt-5.6-terra` 等模型）。

---

### 2. Grok CLI (`grok`)

xAI 官方生态智能体，适合大上下文长文本解析与快速代码审查。

* **启动方式**：
  ```bash
  # 交互式启动
  grok

  # 单次执行任务
  grok "分析当前目录的代码结构并输出简报"

  # 查看版本
  grok --version
  ```
* **配置核心**：
  - 配置文件位于 `~/.grok/config.toml`。
  - Windows 与 WSL 已共享配置、插件目录与会话记录。

---

### 3. Pi Coding Agent (`pi`)

基于 `@earendil-works/pi-coding-agent` 的极简轻量级终端代码助手，响应极快，具备原生多模型循环轮换（Cycling）与精细化思考深度控制（Thinking Level）。

* **启动方式**：
  ```bash
  # 查看当前已加载的可用模型列表（由 CC Switch 注入）
  pi --list-models

  # 交互式启动
  pi

  # 指定模型启动（如已配置的 DeepSeek V4 Pro）
  pi --model deepseek-v4-pro

  # 调节思考等级（minimal, low, medium, high, max）
  pi --thinking high "解决这个复杂的并发竞态问题"

  # 非交互式单次任务处理并退出
  pi -p "检查当前项目是否存在未处理的 TODO"
  ```
* **会话中实用斜杠命令**：
  - `/models`：查看或快速切换模型
  - `/theme`：切换 TUI 终端配色主题
  - `/share`：将当前排错对话导出为 HTML 分享链接
* **当前配置**：
  - 已通过 CC Switch 接入 **DeepSeek** 渠道，预置 `deepseek-v4-pro` 与 `deepseek-v4-flash`。
  - 已安装 Herdr 状态同步集成扩展（`extensions/herdr-agent-state.ts`），在 Herdr 面板中实时上报运行状态。

---

## 四、 常用验证与排错速查

### 1. 快速检查两端配置健康状态
* **Windows (PowerShell)**：
  ```powershell
  # 验证版本
  hermes --version; grok --version; pi --version

  # 查看 pi 模型列表
  pi --list-models
  ```

* **WSL (Bash)**：
  ```bash
  # 验证版本
  hermes --version; grok --version; pi --version

  # 查看 pi 模型列表（应与 Windows 端完全一致）
  pi --list-models

  # 检查软链接指向
  ls -la ~/.pi/agent/models.json
  ls -la ~/.grok/config.toml
  ls -la ~/.hermes
  ```

### 2. 常见问题排查

* **Q：在 CC Switch 里切换了模型，WSL 里没有看到？**  
  *排查*：检查 WSL 内软链接是否有效。在 WSL 执行 `cat ~/.pi/agent/models.json`，确认是否能正常读取到 Windows 内容。若出现权限错误，确保 WSL 能正常访问 `/mnt/c/`。

* **Q：历史配置如何回退？**  
  *说明*：在本次配置前，WSL 端的原有配置已安全备份至：  
  `/home/ubuntu/.ai-local-migration-backups/20260910/`。

### 4. Hermes 全局记忆 (Memory) 与用户画像 (User Profile) 双端共用

Hermes 原生设计了文件驱动的持久化记忆机制，已与 Windows、WSL 及 CC Switch 完成深度互通：

1. **底层物理路径**：
   - **全局记忆**：C:\Users\20636\.hermes\memories\MEMORY.md（WSL 映射为 ~/.hermes/memories/MEMORY.md）
   - **用户画像**：C:\Users\20636\.hermes\memories\USER.md（WSL 映射为 ~/.hermes/memories/USER.md）
   - **格式规范**：多条目之间以特殊符号 `§` 进行分隔。
2. **双端实时共用**：
   - 无论在 Windows 还是 WSL 中运行 hermes，Agent 在对话中提炼出的工作习惯、踩坑记录与个性偏好，均直接写入上述同一物理文件；
   - 双端无须额外同步，跨会话自动注入 System Prompt。
3. **CC Switch 可视化管理**：
   - CC Switch 原生内置了 Hermes 记忆管理器（get_hermes_memory / set_hermes_memory）；
   - 在 CC Switch 的 Hermes 页面中，可直接以可视化列表查看、编辑、删除记忆条目，以及设定记忆字符容量上限。

---

## 五、 完全授权模式 (YOLO Mode) 配置与极简快捷命令

针对习惯了 cxd (Codex bypass) 与 cmy (Claude yolo) 的全自动开发流，新工具已全部配置好**“进门即完全授权”**的自动化工作流：

### 1. 各工具 YOLO 机制与已配置生效项

| 工具 | 原生授权控制机制 | 已配置的默认免确认策略 | 快捷命令 (双端通用) |
| :--- | :--- | :--- | :--- |
| **Hermes** | 原生支持 --yolo 参数及 HERMES_YOLO_MODE 环境变量 | 已在 ~/.hermes/.env 写入 HERMES_YOLO_MODE=1 与 HERMES_ACCEPT_HOOKS=1，启动即锁定 YOLO 模式 | hm / hmy (hermes --yolo) |
| **Grok** | 支持 ypassPermissions 模式与 --always-approve 参数 | 已在 ~/.grok/config.toml 写入 permission_mode = "bypassPermissions"，自动放行所有工具 | gk / gky (grok --always-approve) |
| **Pi** | 架构上天然无工具确认弹窗（内置工具自主直跑）；仅有项目信任询问 | 已在 ~/.pi/agent/settings.json 写入 "defaultProjectTrust": "always"，彻底实现零弹窗直接执行 | pi / piy (pi -a) |

### 2. 双端快捷别名矩阵

以下命令已注入 Windows PowerShell (shortcuts.ps1) 与 WSL Bash (shortcuts.bash)，两端打开终端即可直接使用：

* **hmy**：启动 Hermes 并强制 YOLO 模式（全自动执行工具、写入与命令，会话中也可通过 /yolo 临时开关）；
* **gky**：启动 Grok 并强制跳过所有工具审批确认；
* **piy**：启动 Pi 并自动信任项目配置环境；
* **常规别名**：hm 等同于 hermes，gk 等同于 grok；
* **统一升级**：`up-hm` / `up-hermes` 升级 Hermes，`up-gk` / `up-grok` 升级 Grok，`up-pi` 升级 Pi，`up-all` 一键全量升级。

---

## 六、 全局提示词 (Global Prompts) 统一管理与联动切换

Pi 与 Grok 现已正式纳入 **CC Switch 统一提示词管理体系**，与 Codex、Claude、Gemini/Agy 完全对齐：

### 1. 全局提示词注入映射表

| 工具 | Windows Live 写入文件 | WSL 映射软链接 | 底层注入原理 |
| :--- | :--- | :--- | :--- |
| **Codex** | C:\Users\20636\.codex\AGENTS.md | ~/.codex/AGENTS.md | Codex 官方用户级指令规范 |
| **Claude** | C:\Users\20636\.claude\CLAUDE.md | ~/.claude/CLAUDE.md | Claude Code 官方个人级项目规范 |
| **Gemini / Agy** | C:\Users\20636\.gemini\GEMINI.md | ~/.gemini/GEMINI.md | Agy 官方全局提示词文件 |
| **Grok** | C:\Users\20636\.grok\AGENTS.md | ~/.grok/AGENTS.md | Grok 官方全局 Agent Rules（启动自动注入） |
| **Pi** | C:\Users\20636\.pi\agent\APPEND_SYSTEM.md | ~/.pi/agent/APPEND_SYSTEM.md | Pi 官方全局系统提示词追加规范（启动自动叠加） |

### 2. 五端联动模式一键切换命令

CC Switch 数据库的 prompts 表已统一录入 5 个工具的对应模式预设。当你通过 `ai-manage` 切换模式时，5 个工具的提示词将**同时原子更新，保证协作规范 100% 同步**：

```bash
# 1. 切换为日常精简模式 (沟通、范围、安全、验证和日报基线)
ai-manage prompt-mode daily

# 2. 切换为 STM 新需求开发模式 (追加需求变更/开发/提测入口规范)
ai-manage prompt-mode stm

# 3. 切换为 AI 配置运维模式 (追加 CC Switch/MCP/Skills 运维规范)
ai-manage prompt-mode infra

# 4. 查看当前 5 端提示词状态与同步完整性
ai-manage prompt-mode status
```

> **提示**：在 CC Switch 桌面端中，Grok 对应的是「**Grok Build 提示词管理**」（底层对应 `grokbuild` 通道），已同步展现 `01 日常精简`、`02 STM 新需求开发`、`03 AI 配置运维` 3 个预设，支持在桌面端直接一键点击切换启用。

### 3. 一键校验
无论在 Windows 还是 WSL 中，随时可执行校验脚本：
```powershell
python "C:\Users\20636\.cc-switch\tools\verify_prompt_layout.py"
```
确保 CC Switch 数据库、Windows 实时文件以及 WSL 软链接处于同步就绪状态。
