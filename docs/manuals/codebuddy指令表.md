# CodeBuddy CLI (CodeBuddy Code) 全量会话指令与配置速查手册 (CheatSheet)

> **适用版本**：CodeBuddy Code v2.150.x+（基于 npm 包 `@tencent-ai/codebuddy-code`）  
> **适用环境**：Windows 11 (PowerShell 7) & WSL2 (Ubuntu Linux)  
> **核心定位**：多 Agent 协作（Swarm / Multitask）、后台自主 Worker、Git Worktree 原生支持、MCP 与插件生态、Web UI 与 ACP 协议

---

## 一、 双端快捷启动与短命令（Shell Shortcuts）

本机快捷命令集中维护于 `C:\Users\20636\.ai-cli\`。已配置专属包装函数，全面兼容 Windows 与 WSL 环境。

| 命令 | 实际执行 | 适用场景 / 说明 |
| :--- | :--- | :--- |
| **`cb`** / **`cbc`** | `codebuddy` 安全包装函数 | **标准交互启动**：自动清除 `$env:NODE_OPTIONS='--no-deprecation'` 环境变量冲突，进入 TUI 对话。 |
| **`cby`** / **`cbcy`** | `codebuddy-yolo` | **超级授权模式（YOLO）**：设置 `CODEBUDDY_IS_SANDBOX=1` 并注入全套免审批参数，全自动执行工具与脚本。 |
| **`cb -p "<prompt>"`** | `codebuddy -p "..."` | **单轮直出模式（Headless）**：不进入交互界面，打印执行结果后直接退出，适合管道与脚本自动化。 |
| **`cb -c`** | `codebuddy --continue` | **续接会话**：恢复当前工作目录最近一次对话。 |
| **`cb -r [id]`** | `codebuddy --resume [id]` | **按 ID 恢复会话**：恢复指定历史会话，缺省时弹出交互式会话列表供选择。 |
| **`cb -w [name]`** | `codebuddy --worktree [name]` | **Git Worktree 隔离启动**：自动创建独立的 git worktree 并在其中启动开发，避免污染当前分支。 |
| **`cb --serve`** | `codebuddy --serve --open` | **Web UI 模式**：启动本地 Web 服务并自动打开浏览器界面（支持 REST API 与 ACP 协议）。 |
| **`up-cb`** / **`up-cbc`** / **`up-codebuddy`** | `update-codebuddy` | **独立升级**：通过 Volta 自动下载并升级最新版 `@tencent-ai/codebuddy-code`，升级完成后打印版本。 |
| **`up-all`** / **`up-ai`** | `update-ai-clis` | **全局批量升级**：依次检测并升级 Codex、Claude、CodeBuddy、Grok、Pi、Hermes、Kimi、Herdr、Agy、Playwright 等全部 AI 工具。 |

> [!NOTE]
> **Windows 环境崩溃特殊排查（已由安全包装函数自动解决）**：  
> 当环境导出 `$env:NODE_OPTIONS = '--no-deprecation'` 时，Node.js 会将 `process.noDeprecation` 属性设为只读（`writable: false`）。而 CodeBuddy CLI 启动源码中含有 `process.noDeprecation = true;` 赋值，在严格模式下会直接抛出 `TypeError: Cannot assign to read only property 'noDeprecation' of object '#<process>'` 并瞬间崩溃。  
> 本机维护的 `cb`/`codebuddy` 包装函数在运行时会动态剥离该冲突参数，执行完毕后自动恢复，保证终端无缝可用。

---

## 二、 超级授权模式（Super-Authorization / YOLO Mode）专项解析

在日常开发、长时自主任务或主控调度（如 Herdr）中，AI 需要频繁执行命令行工具、读写工作区文件与调用测试。CodeBuddy CLI 具备严密的权限分层控制，需按需启用超级授权。

### 1. 权限分层机制
* **普通模式（Default）**：读取文件无需审批；写入文件与执行终端 Bash 命令均会逐次弹出确认询问。
* **Level 1：跳过权限询问（`-y` / `--dangerously-skip-permissions`）**  
  跳过常规文件读写和普通命令审批，但在遇到删除、覆盖敏感目录或高危操作（HIGH/CRITICAL）时，内核仍会强制中断等待人工输入。
* **Level 2：权限模式旁路（`--permission-mode bypassPermissions`）**  
  将主代理进程的权限模式直接切换为 `bypassPermissions`，全面放行工具执行。
* **Level 3：终极零阻断超级授权（Ultimate YOLO / Full Pass）**  
  通过注入环境变量 `CODEBUDDY_IS_SANDBOX=1`，让 CodeBuddy 判定自身已处于受保护的隔离沙箱中，从而**彻底解除 HIGH/CRITICAL 高危操作的强制拦截**；同时配合 `--subagent-permission-mode bypassPermissions`，保证主 Agent 派生的任何子代理/Teammates 同样享受全自动免审批待遇。

### 2. 快捷调用方式
本机已将终极超级授权完整封装为短命令 **`cby`**（或 **`cbcy`**）：

```powershell
# Windows PowerShell 下直接运行：
cby

# WSL Ubuntu 终端下直接运行：
cby
```

其实际等价于：
```bash
CODEBUDDY_IS_SANDBOX=1 codebuddy \
  --dangerously-skip-permissions \
  --permission-mode bypassPermissions \
  --subagent-permission-mode bypassPermissions
```

### 3. 主控/自动化调度调用规范
在配合 Herdr、CI/CD 或批处理脚本调度 CodeBuddy 时，请透传以下标准参数与环境变量：
```bash
CODEBUDDY_IS_SANDBOX=1 codebuddy --dangerously-skip-permissions --permission-mode bypassPermissions --subagent-permission-mode bypassPermissions -p "你的自动化任务描述"
```

---

## 三、 会话内全量斜杠指令（In-Session Slash Commands）

进入 `codebuddy` 交互界面（TUI）后，在输入框输入 `/` 即可触发命令补全面板。

### 1. 会话控制与上下文管理（Context & Session Management）
| 指令 | 完整语法 / 参数 | 功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/clear`** | `/clear` | 清空当前对话的全部历史上下文，开启全新对话（原记录仍可通过 `/resume` 恢复）。 | 开始全新任务，消除前文干扰。 |
| **`/resume`** | `/resume [sessionId]` | 查看所有历史会话列表，或直接切入/恢复指定会话。 | 跨任务无缝切换。 |
| **`/fork`** / **`/branch`** | `/fork` | 在当前对话节点分叉出一个新会话，保留当前所有记忆。 | 探索两条不同的重构路线对比试错。 |
| **`/fork-bg`** | `/fork-bg` | 将当前会话完整复制并转入后台运行，当前终端继续交互。 | 将耗时构建/全量跑测丢给后台分支。 |
| **`/rewind`** | `/rewind` | 回滚代码和/或对话历史到先前的检查点（Beta）。 | Agent 改偏方向时一键时光倒流。 |
| **`/rename`** | `/rename <session-name>` | 为当前会话指定可读名称（便于后续检索）。 | 区分多个并行需求分支。 |
| **`/context`** | `/context` | 以可视化方式展示当前会话 Token 占用分布与健康度。 | 监控上下文，评估是否需要压缩。 |
| **`/autocompact`** | `/autocompact <auto\|tokens>` | 设定上下文自动压缩阈值（如 `400k`、`1m` 或 `auto`）。 | 控制超长大工程上下文窗口。 |
| **`/cost`** | `/cost` | 统计并展示当前会话累计消耗的 Token、费用与运行时长。 | 成本敏感型开发与调用核算。 |
| **`/stats`** | `/stats` | 显示个人 CodeBuddy 使用统计指标与近期活跃趋势。 | 查看代码生成量与会话统计。 |
| **`/exit`** | `/exit` 或 `Ctrl+D` | 安全保存状态并退出当前交互会话。 | 结束日常工作流。 |

### 2. 开发、代码审查与质量控制（Development & Quality Assurance）
| 指令 | 完整语法 / 参数 | 功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/code-review`** | `/code-review [--fix] [--comment]` | 深度审查当前 `git diff` 变更，排查潜在 Bug 与代码异味。附带 `--fix` 直接就地修复。 | 代码提交前的本地预检与防御性 Review。 |
| **`/review`** | `/review <pr-url>` | 审查远程 Pull Request 代码并给出建议。 | 团队协同 Code Review。 |
| **`/pr-comments`** | `/pr-comments <pr-url>` | 拉取指定 GitHub/GitLab PR 下的所有评审评论并导入上下文。 | 根据 Reviewer 意见批量修改并修复问题。 |
| **`/plan`** | `/plan [description]` | 预览或生成任务规划方案文件（只规划、不擅自改动代码）。 | 复杂需求启动前对齐设计与接口契约。 |
| **`/goal`** | `/goal <target>` | **自主闭环目标模式**：Agent 自动执行“开发-验证-修复”直至满足验收条件。 | 长时无人值守任务，如全量单测覆盖。 |
| **`/simplify`** | `/simplify` | 在**不改变业务行为**前提下精简重构变动代码（去冗余、提升可读性）。 | 快速原型开发完成后的代码瘦身。 |
| **`/verify`** | `/verify` | 自动启动本地工程应用并执行测试套件，验证改动正确性。 | 功能交付前的自动化集成闭环。 |
| **`/deep-research`**| `/deep-research <query>` | 启动多角度网络深度调研，输出带权威引用的专项研究报告。 | 技术选型评估、难点攻坚调研。 |
| **`/todos`** | `/todos` | 查看当前会话中 Agent 识别或规划的全部待办事项状态。 | 追踪复杂任务的执行进度清单。 |

### 3. 多 Agent 协作与后台任务（Multi-Agent & Background Workers）
| 指令 | 完整语法 / 参数 | 功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/agent-mode`** | `/agent-mode <mode>` | 切换空白会话的主 Agent 模式（`Standard`/`PTC`/`Minimal`/`Creator`）。 | 根据任务属性快速匹配最适合的执行 Agent。 |
| **`/agents`** | `/agents` | 打开 Agent 配置管理面板，自定义提示词、模型与子代理架构。 | 构建团队专属定制代理。 |
| **`/multitask`** | `/multitask` | 开启/关闭 Multitask 协作蒙版层，集中协同管理后台 Worker。 | 在主会话中兼顾多个并行后台任务。 |
| **`/background`** / **`/bg`** | `/bg` | 将当前正在进行的会话移至后台脱机运行，并返回终端。 | 解放前台终端，转为异步后台执行。 |
| **`/tasks`** | `/tasks` | 列出并管理所有处于活动或休眠状态的后台任务与 Worker。 | 监控后台任务状态、查阅进度。 |
| **`/workflows`** | `/workflows` | 查看并管理已保存的动态工作流（Dynamic Workflows）。 | 固化并重复执行高频开发管线。 |

### 4. 扩展工具、环境配置与安全（Configuration & Tool Ecosystem）
| 指令 | 完整语法 / 参数 | 功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/config`** | `/config [set\|get\|list]` | 打开交互式或命令行配置管理器（支持主题、偏好、通知渠道等）。 | 个性化配置开发环境。 |
| **`/permissions`** | `/permissions` | 查看与维护当前工作区的工具权限白名单与黑名单规则。 | 调整文件系统与命令行操作的安全基准。 |
| **`/sandbox`** | `/sandbox` | 配置沙箱隔离策略（文件系统读写保护、网络外联限制等）。 | 防止 AI 误改系统级核心文件。 |
| **`/mcp`** | `/mcp` | 打开 MCP（Model Context Protocol）管理面板，挂载外部数据源。 | 连接本地数据库、Playwright 浏览器、蓝湖等。 |
| **`/plugin`** | `/plugin` | 管理 CodeBuddy 扩展插件（官方源与团队市场）。 | 扩展 Office 解析、浏览器自动化等技能。 |
| **`/reload-plugins`**| `/reload-plugins` | 无需重启 CLI，热重载所有插件、Skills、Hooks 与 MCP 服务。 | 修改插件或 MCP 配置后即时刷新生效。 |
| **`/skills`** | `/skills` | 列出当前生效的所有预置技能（Skills）及其触发条件。 | 查看 AI 具备的专项领域自动化能力。 |
| **`/hooks`** | `/hooks` | 配置工具调用生命周期事件的挂钩（Before/After Hooks）。 | 在 Agent 执行命令前后自动插入审计或通知。 |
| **`/add-dir`** | `/add-dir <path>` | 向当前会话授权挂载额外的工作目录。 | 前后端分离项目跨目录联调。 |
| **`/ide`** | `/ide` | 检查与连接本机正在运行的 IDE（VS Code / Trae / JetBrains）。 | 捕获编辑光标与选区代码。 |
| **`/remote-control`**| `/remote-control [client]` | 管理远程控制长连接（如企业微信 WeCom 机器人联动）。 | 移动端随时接收通知并驱动 CLI。 |

### 5. 账号、模型与终端体验（Model & Ergonomics）
| 指令 | 完整语法 / 参数 | 功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/login`** / **`/logout`** | `/login` | 登录或登出 CodeBuddy 平台账号。 | 激活云端模型与官方服务。 |
| **`/model`** | `/model [model-id]` | 查看或切换大模型底座（支持官方模型与自定义 OpenAI 协议模型）。 | 基础编码用快速模型，复杂架构选大模型。 |
| **`/effort`** | `/effort <level>` | 调整推理深度（`minimal`/`low`/`medium`/`high`/`xhigh`/`max`）。 | 调整模型的 Thinking 思考算力投入。 |
| **`/vim`** | `/vim` | 在 TUI 输入框中切换 Vim 模式（Normal/Insert）与普通编辑模式。 | 终端 Vim 深度用户提升输入效率。 |
| **`/copy`** | `/copy` | 一键将上一次 AI 回答的完整内容复制到系统剪贴板。 | 快速取用生成的代码块或总结文档。 |
| **`/btw`** | `/btw <question>` | 提出旁路问题，**不写入主对话历史**，不浪费后续上下文 Token。 | 临时查阅某个小语法或命令参数。 |
| **`/export`** | `/export` | 导出会话全部历史记录为 Markdown 文件或复制到剪贴板。 | 沉淀技术方案、工作日志与知识库。 |
| **`/doctor`** | `/doctor` | 执行环境自检（检查依赖、Volta 状态、自动更新组件与网络）。 | 遇到异常时一键排障。 |
| **`/help`** | `/help` | 打开内置指令帮助备忘手册。 | 随时查阅斜杠命令。 |

---

## 四、 命令行启动参数（CLI Options & Flags）

在终端启动 `codebuddy` 时可组合使用以下参数：

### 1. 会话与上下文控制
```bash
# 交互式指定初始提示词
cb "分析当前项目的接口性能瓶颈"

# 单轮静默直出（适合 Shell 管道与自动化集成）
cb -p "git status 并输出变更摘要"

# 流式输出结果（实时查看生成过程）
cb -p "分析日志" --output-format stream-json --include-partial-messages

# 指定输出符合特定 JSON Schema
cb -p "提取用户属性" --json-schema '{"type":"object","properties":{"name":{"type":"string"}}}'

# 指定会话 ID
cb --session-id "my-feature-dev-01"

# 临时内存会话（不持久化保存到磁盘）
cb --no-session-persistence
```

### 2. 模型与推理强度
```bash
# 启动时指定模型 ID
cb --model gpt-5.5
cb --model gemini-3.5-flash

# 设置模型推理深度（Reasoning Effort）
cb --effort high

# 挂载工作区外目录
cb --add-dir "D:\stm-ai-dev-standards" "D:\another-repo"
```

### 3. Git Worktree 隔离开发
```bash
# 在新的 Worktree 中开启独立开发会话（完全隔离现有未提交文件）
cb -w feature-user-auth

# 基于特定分支创建 Worktree
cb -w hotfix-pay --worktree-branch release/v2.1
```

### 4. 后台任务与 Swarm 协作模式
```bash
# 脱机后台静默运行
cb --bg --name "build-and-test" "mvn clean test"

# 查看所有运行中的后台会话
codebuddy ps

# 查阅后台任务实时日志
codebuddy logs <pidOrName>

# 重新挂接回前台
codebuddy attach <pidOrName>

# 终止后台会话
codebuddy kill <pidOrName>

# 开启独立多进程群智协作（Swarm 模式）
cb --swarm
```

### 5. Web UI 服务化与 ACP 协议
```bash
# 启动本地 Web UI，并在浏览器自动打开
cb --serve --open

# 自定义服务端口与免密码本地模式
cb --serve --port 8088 --auth none

# 启动 ACP（Agent Client Protocol）协议供上层客户端集成（stdio 传输）
cb --acp --acp-transport stdio
```

---

## 五、 管理子命令（CLI Subcommands）

除交互式会话外，CodeBuddy 提供了丰富的外围管理命令：

```bash
# 1. 配置管理
codebuddy config list                          # 查看全部当前配置
codebuddy config get <key>                     # 获取特定配置
codebuddy config set -g theme dark             # 全局设置暗黑主题

# 2. MCP 外部工具服务管理
codebuddy mcp list                             # 查看已配置的 MCP 服务
codebuddy mcp add db-server node server.js     # 添加 stdio 类型的 MCP
codebuddy mcp add-json <name> '{"url":"..."}'  # 通过 JSON 添加 SSE/HTTP MCP
codebuddy mcp remove <name>                    # 移除 MCP 服务

# 3. 插件与市场
codebuddy plugin list                          # 列出已安装插件
codebuddy plugin search <keyword>              # 搜索插件市场
codebuddy plugin install <name>                # 安装插件

# 4. 后台任务与会话管理
codebuddy ps                                   # 列出所有交互、后台与守护进程会话
codebuddy logs <idOrName>                      # 查看日志
codebuddy attach <idOrName>                    # 附加连接到后台会话
codebuddy kill <idOrName>                      # 终止会话
codebuddy respawn <idOrName>                   # 恢复并重启该会话

# 5. 维护与清理
codebuddy doctor                               # 检查环境健康状况
codebuddy cleanup --days 7                     # 清理 7 天前的本地缓存与会话垃圾
codebuddy update                               # 检测并执行升级
```

---

## 六、 配置文件、自定义模型与双端无缝共享（Configuration & Dual-Platform Architecture）

本机已实现 **Windows 主控 + WSL 软链接映射（Symlink）** 的双端完全无缝衔接。无论在哪一端登录、修改配置、安装技能或挂载 MCP，双端数据均即时同步共享。

### 1. 双端配置与凭据映射矩阵
| 项目                    | Windows 宿主路径                                                        | WSL 映射路径                                             | 共享原理与说明                                                                                                                               |
| :-------------------- | :------------------------------------------------------------------ | :--------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------ |
| **登录账号与凭据**           | `C:\Users\20636\AppData\Local\CodeBuddyExtension\Data\Public\auth\` | `~/.local/share/CodeBuddyExtension/Data/Public/auth` | **软链接直接映射**。包含 `Tencent-Cloud.coding-copilot.info` 与 `workbuddy-desktop.info`，Windows 登录后 WSL 自动继承，无需重复扫码或 `/login`。                  |
| **主配置与核心数据**          | `C:\Users\20636\.codebuddy\`                                        | `~/.codebuddy`                                       | **全局目录软链接**。直接映射整个 `.codebuddy` 目录，完全共享所有子模块。                                                                                         |
| **自定义技能库 (Skills)**   | `C:\Users\20636\.codebuddy\skills\` 及 `skills-marketplace\`         | `~/.codebuddy/skills` 及 `skills-marketplace`         | **双端共用同一个技能库**。已通过符号链接接入本机 CC-Switch 核心技能池（含 `herdr-watch`、`herdr-agent-name-sync` 等），CodeBuddy 可直接作为 Herdr 主控调度其他 Agent 并零 Token 挂起。 |
| **MCP 外部工具服务**        | `C:\Users\20636\.codebuddy\mcp.json`                                | `~/.codebuddy/mcp.json`                              | **双端共用同一个 MCP 注册表**。通过 `codebuddy mcp add` 添加的工具两端立即可见。                                                                               |
| **自定义模型配置**           | `C:\Users\20636\.codebuddy\models.json`                             | `~/.codebuddy/models.json`                           | **双端共用模型配置**。例如已配置的私有 `gpt-5.5` 渠道，两端均可无缝通过 `--model gpt-5.5` 调用。                                                                     |
| **扩展插件 (Plugins)**    | `C:\Users\20636\.codebuddy\plugins\`                                | `~/.codebuddy/plugins`                               | **双端共用插件仓库**。已安装的插件与团队市场缓存保持 100% 同步。                                                                                                 |
| **历史会话记录 (Sessions)** | `C:\Users\20636\.codebuddy\sessions\`                               | `~/.codebuddy/sessions`                              | **双端会话互通**。在 Windows 开启的开发对话，在 WSL 终端通过 `cb -c` 或 `cb -r` 可直接继续接管。                                                                    |

### 2. 全局配置 `~/.codebuddy/settings.json`
用于控制插件、沙箱规则、自动压缩以及终端显示偏好：
```json
{
  "autoCompactEnabled": true,
  "alwaysThinkingEnabled": true,
  "cleanupPeriodDays": 30,
  "enabledPlugins": {
    "general-skills@cb_teams_marketplace": true,
    "pdf@codebuddy-plugins-official": true,
    "playwright-cli@codebuddy-plugins-official": true
  }
}
```

### 2. 自定义模型配置 `~/.codebuddy/models.json`
CodeBuddy 支持接入任意 OpenAI 兼容的第三方大模型 API 或自建推理网关（本机已配置 `gpt-5.5` 样例）：
```json
{
  "models": [
    {
      "id": "gpt-5.5",
      "name": "gpt-5.5",
      "vendor": "user",
      "url": "http://47.254.69.118:8080/v1",
      "apiKey": "sk-***",
      "maxInputTokens": 1050000,
      "maxOutputTokens": 128000,
      "supportsToolCall": true,
      "supportsImages": true,
      "supportsReasoning": true
    }
  ]
}
```
配置完成后，启动时直接传入 `--model gpt-5.5` 或在会话内输入 `/model` 即可无缝调用。

---

## 七、 升级指南与短命令维护

### 1. 为什么采用 Volta 统一维护升级
在 Windows 与 WSL 两端，CodeBuddy 均通过 Volta 作为 Node.js 工具包管理器安装。通过 Volta 管理能够确保 Node.js 运行时版本与全局 shim 的一致性，避免 npm 全局软链接断裂。

### 2. 独立升级短命令
在任何终端窗口执行以下短命令即可自动拉取最新包：
```powershell
# Windows PowerShell
up-cb
# 或
update-codebuddy
```

```bash
# WSL Ubuntu 终端
up-cb
# 或
update-codebuddy
```

升级脚本内部执行流程：
1. 临时屏蔽当前 Shell 环境变量中的 `--no-deprecation` 冲突标志。
2. 调度 `volta install @tencent-ai/codebuddy-code` 下载并编译最新版本。
3. 自动执行 `codebuddy --version` 验证新版本可用性并回显给用户。

### 3. 全量 AI 工具一键升级
在日常维护或换机部署后，只需执行：
```bash
up-ai
# 或
up-all
```
将全自动按序升级：
1. Codex (`@openai/codex`)
2. Claude Code (`@anthropic-ai/claude-code`)
3. **CodeBuddy (`@tencent-ai/codebuddy-code`)**
4. Playwright (`@playwright/test` & `@playwright/mcp`)
5. Agy CLI (`agy update`)
6. Hermes Agent (`hermes update`)

---

## 八、 快捷操作与实用技巧（CheatSheet 核心备忘）

1. **一键进入全自主放行状态**：
   在需要快速批量修改代码并运行测试时，不要用普通模式手动回车确认数十次，直接用 `cby` 启动：
   ```bash
   cby
   ```
2. **多终端协作与脱机长任务**：
   大型构建或分析时，在 TUI 中输入 `/bg` 即可丢入后台；随时通过 `codebuddy ps` 查看状态，通过 `codebuddy attach <name>` 接回控制权。
3. **干净隔离试错**：
   排查偶现 Bug 或验证实验性方案时，使用 `cb -w debug-issue-9`。CodeBuddy 会自动拉起一个独立的 git worktree，搞砸后直接删掉该 worktree 即可，主工作区毫发无损。
4. **旁路提问保上下文**：
   会话中临时想了解一个小函数或 Linux 命令用法，输入 `/btw 这个正则是什么意思`，AI 的解答不会占用主上下文 Token。
5. **代码提交前自我防线**：
   功能写完后，输入 `/code-review --fix`，AI 会以审查者视角找出边界 Bug、未处理的异常并自动完成纠偏。

---

## 九、 Herdr 多 Agent 协作与编排规范（Herdr Multi-Agent Orchestration SOP）

### 1. 推荐协同架构
- **主控调度者（Coordinator）**：推荐使用 **Claude / Codex / Agy**，原生具备 Herdr 一等公民的 Socket 唤醒通道，不需要向终端屏幕盲打按键。
- **业务执行者（Worker）**：使用 **CodeBuddy (`cby`)**，作为高性能独立 Worker 进行代码开发、计算或并行子模块实现。

### 2. 正确的派发姿势（彻底杜绝卡回车与卡审批）
- **姿势 A（最推荐）：新建窗格直接带任务启动**
  ```bash
  herdr pane spawn -- cby "你的任务需求描述"
  ```
  *特点：启动即执行，无交互 TUI，不需要手动敲回车，执行完毕后自动产出结果并退出。*

- **姿势 B：向已处于交互 `>` 输入框的窗格注入任务**
  ```bash
  herdr pane send-text <PANE_ID> "任务指令"
  sleep 0.25
  herdr pane send-keys <PANE_ID> Enter
  ```
  *注意：切勿在 `send-text` 之后不留延迟立即发送 Enter，因为 TUI 原始模式（Raw Mode）在重绘上屏时需要 100~200ms 的缓冲区就绪时间。*

### 3. 坚决使用 `cby` 命令，避免手动 `--allowedTools`
- 手动拼装 `--allowedTools 'Bash(echo:*)'` 极易因脚本中调用了未声明的小工具（如 `cat`、`grep` 等）触发 `Do you want to proceed? > 1. Yes` 交互审批弹窗，导致无人值守时挂死。
- 本机已在 Windows 与 WSL 两端配置全局可执行的 `cby` 命令（自动跳过审批、自动放行工具、启用沙箱安全隔离）。

### 4. 看门狗零 Token 挂起与完成通知
- 派发代码开发任务：
  ```bash
  herdr-watch --coordinator "<主控名称>" --worker "<Worker名称>" --worktree "<工作区路径>" --base-commit "<SHA>" --daemon
  ```
- 派发标志文件任务：
  ```bash
  herdr-watch --coordinator "<主控名称>" --worker "<Worker名称>" --mode flag --flag-file "/tmp/task.done" --daemon
  ```
- 本机 `herdr-watch` 看门狗内建双通道自适应唤醒：优先通过 Herdr 原生 API 唤醒；若遇到第三方 Agent 自动降级为延时防吞键的 Pane 唤醒通道，100% 确保主控被唤醒。

---

## 十、 CodeBuddy IDE (客户端) 快捷键与常用功能指引

> 详尽手册请参阅独立文档：**[CodeBuddy-IDE快捷键与使用手册.md](./CodeBuddy-IDE快捷键与使用手册.md)**

CodeBuddy IDE（客户端编辑器）底层基于 VS Code 构建，**100% 继承 VS Code 原生键盘快捷键**，同时深度集成了 Tencent AI 智能开发交互体系。

### 1. 核心通用高频快捷键 (VS Code & CodeBuddy 100% 相同)
| 功能类别 | 操作说明 | 快捷键 (Windows/Linux) | 快捷键 (macOS) |
| :--- | :--- | :--- | :--- |
| **文件/文本搜索** | **快速打开文件 / 搜索文件名** | <kbd>Ctrl</kbd> + <kbd>P</kbd> | <kbd>Cmd</kbd> + <kbd>P</kbd> |
| | **全局文本搜索与替换** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>F</kbd> | <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>F</kbd> |
| | **命令面板 (全功能菜单入口)** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>P</kbd> / <kbd>F1</kbd> | <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>P</kbd> / <kbd>F1</kbd> |
| | **当前文件查找 / 替换** | <kbd>Ctrl</kbd> + <kbd>F</kbd> / <kbd>Ctrl</kbd> + <kbd>H</kbd> | <kbd>Cmd</kbd> + <kbd>F</kbd> / <kbd>Cmd</kbd> + <kbd>Option</kbd> + <kbd>F</kbd> |
| **代码导航跳转** | **跳转到当前文件函数/符号** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>O</kbd> | <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>O</kbd> |
| | **跳转到工作区全局符号** | <kbd>Ctrl</kbd> + <kbd>T</kbd> | <kbd>Cmd</kbd> + <kbd>T</kbd> |
| | **跳转到指定行号** | <kbd>Ctrl</kbd> + <kbd>G</kbd> | <kbd>Ctrl</kbd> + <kbd>G</kbd> |
| | **跳转到定义 / 速览定义** | <kbd>F12</kbd> / <kbd>Alt</kbd> + <kbd>F12</kbd> | <kbd>F12</kbd> / <kbd>Option</kbd> + <kbd>F12</kbd> |
| | **查找所有引用** | <kbd>Shift</kbd> + <kbd>F12</kbd> | <kbd>Shift</kbd> + <kbd>F12</kbd> |
| **多光标与高效编辑** | **连续选中下一个相同词 (多光标)** | <kbd>Ctrl</kbd> + <kbd>D</kbd> | <kbd>Cmd</kbd> + <kbd>D</kbd> |
| | **整行上下移动** | <kbd>Alt</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> | <kbd>Option</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> |
| | **整行向上/向下复制** | <kbd>Shift</kbd> + <kbd>Alt</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> | <kbd>Shift</kbd> + <kbd>Option</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> |
| | **单行/多行注释切换** | <kbd>Ctrl</kbd> + <kbd>/</kbd> | <kbd>Cmd</kbd> + <kbd>/</kbd> |
| | **全文档格式化** | <kbd>Shift</kbd> + <kbd>Alt</kbd> + <kbd>F</kbd> | <kbd>Shift</kbd> + <kbd>Option</kbd> + <kbd>F</kbd> |
| **窗口与终端** | **展开/折叠主侧边栏** | <kbd>Ctrl</kbd> + <kbd>B</kbd> | <kbd>Cmd</kbd> + <kbd>B</kbd> |
| | **切换底部集成终端显隐** | <kbd>Ctrl</kbd> + <kbd>\`</kbd> | <kbd>Ctrl</kbd> + <kbd>\`</kbd> |
| | **关闭当前文件 / 恢复误关标签** | <kbd>Ctrl</kbd> + <kbd>W</kbd> / <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>T</kbd> | <kbd>Cmd</kbd> + <kbd>W</kbd> / <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>T</kbd> |

### 2. CodeBuddy IDE 专属 AI 核心交互
| 功能操作 | 快捷键 / 触发方式 | 说明与场景 |
| :--- | :--- | :--- |
| **AI 对话面板 (Chat)** | <kbd>Ctrl</kbd> + <kbd>L</kbd> | 调出侧边栏 AI 助手。选中代码后按此快捷键自动带入选区上下文。 |
| **行内智能编辑 (Inline Chat)** | <kbd>Ctrl</kbd> + <kbd>I</kbd> *(或 `Ctrl+K`)* | 在代码编辑区直接唤起 AI 输入框，原地生成或重构代码并呈现 Diff。 |
| **采纳代码补全建议** | <kbd>Tab</kbd> | 一键接受 AI 预测生成的灰度补全代码（Ghost Text）。 |
| **切换候选补全建议** | <kbd>Alt</kbd> + <kbd>]</kbd> / <kbd>Alt</kbd> + <kbd>[</kbd> | 查看下一个 / 上一个 AI 补全候选项。 |
| **上下文引用语法** | `@Files`, `@Folders`, `@Codebase`, `@Git` | 在 AI Chat / Inline Chat 中输入 `@` 精确挂载特定上下文。 |
| **内置 Prompt 模板** | `/explain`, `/test`, `/fix`, `/review`, `/simplify` | 在 AI 面板中输入 `/` 触发代码解释、单测生成、Bug 修复等任务。 |
| **Agent 模式** | AI 面板切换为 `Agent` | 多文件跨工程自主阅读、改动编写与终端命令测试验证。 |

