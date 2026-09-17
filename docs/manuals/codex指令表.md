# OpenAI Codex CLI 全量会话指令与配置速查手册 (CheatSheet)

> 适用版本：Codex CLI (含 Experimental 特性)  
> 适用技术栈：Java (Spring Boot) / Vue 全栈及通用工程

---

## 一、 会话内全量斜杠指令（In-Session Slash Commands）

进入 `codex` 交互界面（TUI）后，在输入框输入 `/` 触发。

### 1. 目标规划与自主任务（Planning & Autonomous Loops）
| 指令 | 完整语法 / 参数 | 详细功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/goal`** | `/goal <任务目标与验收标准>` | **开启自主闭环模式**（需开启 `goals` 特性）。Codex 自动执行 `规划 -> 编写 -> 运行测试 -> 修复`，直至满足验收标准。 | 长时无人值守任务，如全模块重构、补全单元测试并确保通过。 |
| **`/goal status`** | `/goal status` | 查看当前正在执行的 Goal 状态、运行轮次与阶段。 | 监控长任务进度。 |
| **`/goal pause`** | `/goal pause` | 暂停当前自主循环，等待人工干预。 | 发现逻辑偏离或需要修改约束时使用。 |
| **`/goal resume`** | `/goal resume` | 继续执行被暂停的 Goal 任务。 | 调整参数后继续自主执行。 |
| **`/goal clear`** | `/goal clear` | 彻底终止并放弃当前的 Goal 任务。 | 任务方向错误需要重开。 |
| **`/plan`** | `/plan [任务描述]` | **只规划，不改动**。输出技术设计方案与分步步骤，不会触碰任何代码文件。 | 大型架构改动、重构前与架构师/AI 对齐方案。 |
| **`/side`** | `/side <提示词>` | **临时分叉（侧边会话）**。开启一个独立的临时子对话，解答疑问后销毁，**完全不占用/不污染主会话上下文**。 | 临时查阅 API 用法、解释报错，不想让杂乱上下文浪费 Token。 |

---

### 2. 会话管理与上下文控制（Context & Session Management）
| 指令 | 完整语法 / 参数 | 详细功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/compact`** | `/compact` | **压缩当前会话历史**。将早期的对话提炼压缩为摘要，释放有效 Token 窗口容量。 | 进行了长时间对话、上下文即将超标（>80%）时。 |
| **`/clear`** | `/clear` | 清空当前会话的全部历史上下文（等同于重置为新对话）。 | 开始一个全新的不相关任务。 |
| **`/status`** | `/status` | 查看当前会话状态：Token 占用比例、模型参数、当前会话 ID 与沙箱配置。 | 排查上下文容量和生效的环境变量。 |
| **`/fork`** | `/fork` | 将当前会话的所有上下文复制派生为一个新会话分支。 | 探索两条不同的重构技术路线进行对比试错。 |
| **`/history`** | `/history` | 查看当前会话内的历史操作与交互步骤。 | 追溯某次修改是在哪一步生成的。 |

---

### 3. 安全、权限与沙箱边界（Security & Sandbox Boundary）
| 指令 | 完整语法 / 参数 | 详细功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/permissions`** | `/permissions` | 打开权限策略管理面板，配置命令执行和文件修改的询问规则。 | 调整本地修改的安全性。 |
| **`/approvals`** | `/approvals <never\|on-request\|untrusted>` | 快速切换审批模式。可切换为只读、按需审批或全自主执行。 | 快速进入全自动执行测试的无阻断流程。 |
| **`/sandbox-add-read-dir`** | `/sandbox-add-read-dir <绝对路径>` | **向沙箱添加外部读取权限**。允许 Agent 读取当前工程工作区外的指定目录。 | Java/Vue 前后端分离在不同路径时，挂载外部依赖或配置。 |
| **`/setup-default-sandbox`**| `/setup-default-sandbox` | 初始化或重置系统底层的容器/OS 隔离沙箱环境。 | 沙箱权限异常、无法执行网络或编译命令时自愈。 |

---

### 4. 代码审查与执行控制（Execution & Code Review）
| 指令 | 完整语法 / 参数 | 详细功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/review`** | `/review [审查侧重点]` | 对未提交的 `git diff` 进行防御性代码审查（检测 Bug、安全隐患、性能陷阱）。 | 后端写完接口后排查事务安全、SQL 注入；前端排查内存泄漏。 |
| **`/diff`** | `/diff` | 在终端 TUI 中高亮展示本会话改动的所有代码差异对比。 | 不切换外部 Git GUI，快速校验刚刚生成的代码。 |
| **`/undo`** | `/undo` | 回滚并撤销上一步 Agent 对文件所作出的物理修改。 | Agent 改乱代码时一键退回。 |
| **`/mcp`** | `/mcp [status\|refresh]` | 检查与管理已挂载的 **MCP（Model Context Protocol）** 服务。 | 调试外部数据库连接、浏览器调试器等 MCP 扩展。 |

---

### 5. 模型调优与环境设定（Model & Environment Tuning）
| 指令 | 完整语法 / 参数 | 详细功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/model`** | `/model` | 切换大模型底座或调整 **Reasoning Effort**（Low/Medium/High 推理强度）。 | 样板 CRUD 选 Low 降延时，排查死锁/深层 Bug 选 High。 |
| **`/fast`** | `/fast` | 开启或关闭快速推理通道（Fast Service Tier）。 | 降低响应延迟，加快单步反馈速度。 |
| **`/personality`** | `/personality <pragmatic\|friendly\|none>` | 切换响应风格：`pragmatic`（极简、直给代码）、`friendly`（详细教学）。 | 工作追求极致效率时设为 `pragmatic`。 |
| **`/experimental`**| `/experimental` | 查看并切换实验性功能开关（如 `goals`、多代理协作等）。 | 提前体验未正式发版的底层能力。 |

---

### 6. 编辑器与操作体验（TUI & Ergonomics）
| 指令 | 完整语法 / 参数 | 详细功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/init`** | `/init` | 扫描工作区，一键初始化生成 **`AGENTS.md`** 规则框架。 | 项目初次接入 Codex 时建立规范基线。 |
| **`/skills`** | `/skills` | 列出或调用预置的 Agent 技能包。 | 执行标准化的项目自检或脚手架脚本。 |
| **`/prompts:<name>`**| `/prompts:review-pr` 等 | 执行存放在 `~/.codex/prompts/` 下的自定义提示词模板。 | 团队统一沉淀的高频提示词一键调用。 |
| **`/ide`** | `/ide` | 捕获当前连接的 IDE 中正在打开的文件或鼠标选中的高亮代码。 | 免去手动拷贝文件路径的繁琐操作。 |
| **`/vim`** | `/vim` | 开启/关闭 TUI 输入框的 Vim 键位绑定（Normal/Insert 模式）。 | 习惯 Vim 终端编辑习惯的开发者必开。 |
| **`/keymap`** | `/keymap` | 显示快捷键指南。 | 快速查阅翻页、多行换行等键盘操作。 |
| **`/raw`** | `/raw` | 切换 Markdown 渲染与纯文本 Raw 视图。 | 需要精准拷贝无格式字符时切换。 |
| **`/copy`** | `/copy` | 一键将上一次 AI 回答的内容拷贝到系统剪贴板。 | 快速取用解释文档或片段。 |
| **`/help`** | `/help` | 打开内置命令帮助面板。 | 遗忘命令时的即时备忘录。 |
| **`/exit`** 或 **`/quit`** | `/exit` | 退出当前交互会话并返回原生系统终端。 | 结束工作流。 |

---

## 二、 交互中的特殊前缀符号

| 符号 / 格式 | 示例 | 核心用途 |
| :--- | :--- | :--- |
| **`@`** | `@src/main/resources/application.yml` | **引用文件/目录**：在输入框内输入 `@` 触发路径补全，精准限定上下文范围。 |
| **`!`** | `!mvn clean compile` 或 `!git status` | **原生 Shell 逃逸执行**：不经过 Agent 沙箱与推理，直接在宿主终端执行系统命令。 |

---

## 三、 外部终端常用子命令与启动参数（CLI Entry Flags）

| 命令 / 参数 | 示例 | 作用与全栈场景 |
| :--- | :--- | :--- |
| **`codex`** | `codex` | 默认启动当前目录的交互式 TUI。 |
| **`codex "<prompt>"`** | `codex "排查 UserService 的空指针异常"` | 带初始任务直接启动交互。 |
| **`codex exec "<task>"`**<br>(简写 `codex e`) | `codex e "npm run build 检查报错并修复"` | **Headless 非交互执行**：跑完即退，极其适合自动化流水线和即时排错。 |
| **`codex resume`** | `codex resume --last` | 恢复最近一次会话现场。 |
| **`codex fork`** | `codex fork --last` | 将上一次会话分叉为一个全新会话。 |
| **`--add-dir <path>`** | `codex --add-dir ../frontend-vue` | **全栈极高频**：在后端仓库启动时，同时赋予前端代码库的读写访问权。 |
| **`--image <path>`** | `codex --image ./ui-bug.png "修复样式"` | 多模态输入：带 UI 截图直接提需求。 |
| **`-C <path>`** | `codex -C ./backend` | 切换工作目录启动。 |
| **`--ask-for-approval <mode>`**| `codex --ask-for-approval never` | 设为 `never` 开启完全自主编码执行（适合受控测试环境）。 |
| **`up-cx`** / **`up-codex`** | `update-codex` | **统一快捷升级**：通过 Volta 自动升级 `@openai/codex` 并输出最新版本。 |

---

## 五、 日常最常用操作速查（Daily Operations CheatSheet）

### 1. 如何粘贴截图 / 上传图片
Codex CLI 支持多模态输入，可直接分析截图：

| 方法 | 操作步骤 | 适用场景 |
| :--- | :--- | :--- |
| **启动时带图** | `codex --image ./ui-bug.png "修复这个样式问题"` | 已保存的截图文件 |
| **会话中引用** | 在输入框输入 `@` 触发路径补全，选择图片文件后输入图片描述 | 会话中需要补充截图说明 |
| **拖拽文件** | 直接将图片文件拖入终端窗口（Windows Terminal 支持） | 快速拖放操作 |

> **提示**：粘贴截图后，Codex 会分析图片内容并结合你的文字描述进行代码修改。

### 2. 如何在输入框中换行 / 输入多行文本
在 Codex TUI 交互界面中，直接按 `Enter` 会发送消息。输入多行文本的方法：

| 方法 | 快捷键 | 效果 |
| :--- | :--- | :--- |
| **换行不发送** | `Shift + Enter` | 在当前光标位置插入换行，继续输入多行 |
| **换行不发送（备选）** | `\` 然后按 `Enter` | 在行尾输入反斜杠后回车，实现续行 |
| **多行粘贴** | 直接 `Ctrl + V` 粘贴多行文本 | 自动保留换行格式，一次性发送 |

> **常用场景**：粘贴多行错误日志、多行代码片段、多行需求描述时，直接 `Ctrl + V` 粘贴即可。

### 3. 如何引用本地文件 / 目录
在输入框中使用 `@` 符号触发文件路径补全：

| 操作 | 示例 | 说明 |
| :--- | :--- | :--- |
| 引用单个文件 | `@src/main/java/com/example/UserService.java` | 精准限定上下文到该文件 |
| 引用整个目录 | `@src/main/resources/` | 让 Codex 读取目录下所有文件 |
| 引用多个文件 | 连续输入 `@文件1 @文件2` | 同时提供多个文件上下文 |
| 补全触发 | 输入 `@` 后按 `Tab` 或继续输入路径 | 自动补全当前工作区文件路径 |

### 4. 如何执行本地 Shell 命令
在 Codex 会话中，使用 `!` 前缀直接在宿主终端执行命令，不经过 AI 推理：

| 操作 | 示例 | 说明 |
| :--- | :--- | :--- |
| 执行单条命令 | `!git status` | 直接在当前目录执行 git status |
| 执行 Maven 命令 | `!mvn clean compile` | 编译项目，查看编译错误 |
| 执行 npm 命令 | `!npm run build` | 构建前端项目 |
| 查看文件内容 | `!cat application.yml` | 快速查看配置文件 |

> **与 AI 执行的区别**：`!` 命令是原生 Shell 执行，立即返回结果，不消耗 Token，不会修改文件。

### 5. 如何退出 / 中断会话

| 操作 | 方法 | 效果 |
| :--- | :--- | :--- |
| **正常退出** | 输入 `/exit` 或 `/quit` | 优雅退出当前会话 |
| **强制中断当前任务** | `Ctrl + C` | 取消当前正在执行的任务，返回输入框 |
| **紧急退出终端** | `Ctrl + D` | 直接退出 Codex TUI |

### 6. 常用快捷键速查表

| 快捷键 | 功能 | 使用场景 |
| :--- | :--- | :--- |
| `Shift + Enter` | 输入框换行 | 输入多行提示词 |
| `Ctrl + C` | 中断当前任务 | AI 执行偏离时紧急停止 |
| `Ctrl + V` | 粘贴文本/图片路径 | 粘贴多行日志或代码 |
| `@` | 触发文件路径补全 | 引用项目文件 |
| `!` | 执行 Shell 命令 | 快速执行 git/mvn/npm |
| `/` | 触发斜杠命令 | 打开命令面板 |
| `Esc` | 清空当前输入 | 废弃正在输入的内容 |
| `↑` / `↓` | 浏览历史输入 | 重复之前的提问 |

### 7. 高频组合操作示例

```bash
# 场景1：粘贴报错日志让 Codex 修复
# 1. 复制终端报错日志（多行）
# 2. 在 Codex 输入框直接 Ctrl+V 粘贴
# 3. 输入：请分析以上报错并修复

# 场景2：结合截图和文件引用修复 UI Bug
# 1. 保存截图到项目目录 ./screenshots/login-bug.png
# 2. 输入：@./screenshots/login-bug.png @src/views/Login.vue 修复登录按钮样式问题

# 场景3：编译-修复循环
# 1. 输入：!mvn clean compile
# 2. 复制编译错误
# 3. 粘贴到 Codex 并输入：修复这些编译错误
```

---

## 六、 核心配置范例

### 1. `~/.codex/config.toml`（开启 Goal 与高阶特性）
```toml
# 开启实验性自主循环与进阶功能
[features]
goals = true
sandbox = true
fast_tier = true

[editor]
vim_mode = false

[approvals]
mode = "on-request" # 可选: never, on-request, untrusted