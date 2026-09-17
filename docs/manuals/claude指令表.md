# Claude Code CLI 全量会话指令与配置速查手册 (CheatSheet)

> 适用版本：Claude Code v2.x  
> 适用技术栈：Java (Spring Boot) / Vue 全栈及通用工程

---

## 一、 会话内全量斜杠指令（In-Session Slash Commands）

进入 `claude` 交互界面后，在输入框输入 `/` 触发。

### 1. 会话管理与上下文控制（Context & Session Management）
| 指令 | 完整语法 / 参数 | 详细功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/compact`** | `/compact [focus]` | **压缩当前会话历史**。将早期的对话提炼压缩为摘要，释放有效 Token 窗口容量。`CLAUDE.md` 内容会保留。 | 进行了长时间对话、上下文即将超标（>70%）时。 |
| **`/clear`** | `/clear` | 清空当前会话的全部历史上下文（等同于重置为新对话）。 | 开始一个全新的不相关任务。 |
| **`/context`** | `/context` | 以彩色网格可视化展示当前上下文占用情况，并提供优化建议。 | 监控上下文健康度，判断何时需要 `/compact`。 |
| **`/cost`** | `/cost` | 查看当前会话的 Token 使用量，包含按模型细分和缓存命中率。 | 成本敏感任务时监控消耗。 |
| **`/resume`** | `/resume` | 切换到或恢复另一个会话。 | 多任务并行时快速切换。 |
| **`/rewind`** | `/rewind` | 回退到之前的对话检查点或代码状态。 | 发现当前方向错误时回退。 |
| **`/btw`** | `/btw <question>` | 提出一个旁路问题，不占用主上下文 Token。 | 快速询问不相关的小问题。 |
| **`/status`** | `/status` | 查看版本、连接状态和会话信息。 | 排查连接或版本问题。 |
| **`/todos`** | `/todos` | 列出会话中追踪到的待办事项。 | 查看 AI 识别出的任务清单。 |
| **`/exit`** | `/exit` 或 `Ctrl+D` | 退出当前交互会话并返回原生系统终端。 | 结束工作流。 |

### 2. 开发、审查与规划（Development & Review）
| 指令 | 完整语法 / 参数 | 详细功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/review`** | `/review [审查侧重点]` | 对未提交的 `git diff` 进行代码审查（检测 Bug、安全隐患、性能陷阱）。 | 提交前自我审查，或 Review 他人代码。 |
| **`/security-review`** | `/security-review` | 对当前变更进行专项安全分析（注入、XSS、敏感信息泄露等）。 | 涉及用户输入、文件上传、权限控制的功能。 |
| **`/plan`** | `/plan [description]` | 进入 Plan 模式，自动生成任务规划并自动开始执行。 | 复杂功能开发前的架构对齐。 |
| **`/loop`** | `/loop [interval]` | 在会话中设置循环执行的任务。 | 定时检查、周期性任务。 |
| **`/batch`** | `/batch` | 自动创建多个 Git Worktree 进行大规模并行变更（5-30个）。 | 批量修复多个 Issue 或大规模重构。 |

### 3. 配置、工具与扩展（Configuration & Tools）
| 指令 | 完整语法 / 参数 | 详细功能说明 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`/model`** | `/model [model]` | 切换大模型底座（`sonnet`、`opus`、`haiku`），支持方向键调整推理强度（Effort）。 | 样板 CRUD 选 haiku/low，复杂排查选 opus/high。 |
| **`/effort`** | `/effort <low\|medium\|high\|xhigh\|max>` | 设置推理深度等级。 | 快速任务用 low，复杂架构用 high/max。 |
| **`/init`** | `/init` | 在当前项目根目录生成 `CLAUDE.md` 项目记忆文件框架。 | 项目初次接入 Claude Code 时建立规范基线。 |
| **`/memory`** | `/memory` | 打开并编辑当前项目的 `CLAUDE.md` 文件。 | 更新项目规范、架构决策记录。 |
| **`/config`** | `/config` | 打开交互式设置配置面板。 | 调整权限、模型偏好等。 |
| **`/permissions`** | `/permissions` | 查看和更新工具权限白名单/黑名单。 | 调整安全策略，允许或禁止特定操作。 |
| **`/agents`** | `/agents` | 管理专业化的子代理（Subagents）。 | 创建安全审查、性能优化等专项代理。 |
| **`/mcp`** | `/mcp` | 打开交互式 MCP 服务器管理面板。 | 添加数据库、浏览器调试器等外部工具连接。 |
| **`/add-dir`** | `/add-dir <path>` | 授予 Claude 访问额外工作目录的权限。 | 前后端分离项目，同时挂载前端目录。 |
| **`/usage`** | `/usage` | 显示当前订阅计划的用量限制和速率限制状态。 | 检查是否接近限额。 |
| **`/voice`** | `/voice` | 启用语音输入模式（支持20种语言，按住 Space 说话）。 | 不方便打字时语音输入需求。 |
| **`/release-notes`** | `/release-notes` | 交互式查看版本更新日志。 | 升级后了解新特性。 |

---

## 二、 交互中的特殊前缀符号

| 符号 / 格式 | 示例 | 核心用途 |
| :--- | :--- | :--- |
| **`!`** | `!npm test` 或 `!git status` | **原生 Shell 逃逸执行**：不经过 Agent 推理，直接在宿主终端执行系统命令。输入 `!` 单独回车可切换 Shell 模式。 |
| **`@`** | `@./src/api/UserController.java` | **引用文件/目录**：在输入框内输入 `@` 触发路径补全，精准限定上下文范围。 |
| **`#`** | `# 统一使用 2 空格缩进` | **快速添加到 CLAUDE.md**：将当前输入追加到项目记忆文件，后续会话自动加载。 |
| **`/`** | `/compact` | **触发斜杠命令**：打开命令面板执行系统指令。 |

---

## 三、 外部终端常用子命令与启动参数（CLI Entry Flags）

| 命令 / 参数 | 示例 | 作用与全栈场景 |
| :--- | :--- | :--- |
| **`claude`** | `claude` | 默认启动当前目录的交互式会话。 |
| **`claude "<prompt>"`** | `claude "修复 UserService 的空指针"` | 带初始任务直接启动交互。 |
| **`claude -p "<task>"`** | `claude -p "分析 auth.py 的安全问题"` | **Print 模式**：非交互单次执行，输出结果后退出。适合脚本和自动化。 |
| **`claude -c`** | `claude -c` | 恢复当前目录最近一次会话。 |
| **`claude -r <id>`** | `claude -r 75e2167f-...` | 恢复指定 ID 的会话。 |
| **`claude --model <alias>`** | `claude --model opus` | 指定模型启动（sonnet/opus/haiku）。 |
| **`claude --effort <level>`** | `claude --effort high` | 设置推理强度（low/medium/high/xhigh/max）。 |
| **`claude --max-turns <n>`** | `claude -p "..." --max-turns 10` | 限制 Agent 循环次数，防止无限执行。 |
| **`claude --allowedTools <tools>`** | `claude -p "..." --allowedTools "Read,Edit"` | 白名单限定可用工具，提高安全性。 |
| **`claude --dangerously-skip-permissions`** | `claude --dangerously-skip-permissions` | **YOLO 模式**：跳过所有权限确认（高风险，仅信任环境使用）。 |
| **`claude --add-dir <paths>`** | `claude --add-dir ../frontend-vue` | 启动时挂载额外工作目录。 |
| **`claude --worktree [name]`** | `claude -w feature-x` | 在隔离的 Git Worktree 中运行，避免污染主分支。 |
| **`claude --image <path>`** | `claude --image ./bug.png "修复样式"` | 多模态输入：带截图直接提需求。 |
| **`claude update`** | `claude update` | 升级到最新版本（或通过统一快捷命令 **`up-cc`** / **`up-claude`** 用 Volta 升级）。 |
| **`claude doctor`** | `claude doctor` | 健康检查：诊断安装、自动更新器状态。 |

---

## 四、 日常最常用操作速查（Daily Operations CheatSheet）

### 1. 如何粘贴截图 / 上传图片

| 方法 | 操作步骤 | 适用场景 |
| :--- | :--- | :--- |
| **启动时带图** | `claude --image ./ui-bug.png "修复这个按钮样式"` | 已保存的截图文件 |
| **会话中粘贴** | 直接按 `Ctrl + V` 粘贴截图（Windows Terminal 支持剪贴板图片） | 截图后无需保存，直接粘贴 |
| **拖拽文件** | 将图片文件拖入终端窗口 | 快速拖放操作 |

> **提示**：Claude 会自动分析图片内容（UI布局、错误提示、代码片段），结合文字描述进行修改。

### 2. 如何在输入框中换行 / 输入多行文本

| 方法 | 快捷键 | 效果 |
| :--- | :--- | :--- |
| **换行不发送** | `\` + `Enter` | 行尾输入反斜杠后回车，继续输入下一行 |
| **换行不发送（备选）** | `Shift + Enter` | 直接插入换行，不发送消息 |
| **换行不发送（备选）** | `Ctrl + J` | 插入换行符 |
| **多行粘贴** | 直接 `Ctrl + V` | 自动保留换行，一次性发送 |

> **高频场景**：粘贴多行报错日志、多行 SQL、多行代码时，直接 `Ctrl + V` 粘贴即可。

### 3. 如何引用本地文件 / 目录

| 操作 | 示例 | 说明 |
| :--- | :--- | :--- |
| 引用单个文件 | `@src/main/java/com/example/UserService.java` | 精准限定上下文到该文件 |
| 引用整个目录 | `@src/main/resources/` | 让 Claude 读取目录下所有文件 |
| 引用多个文件 | `@文件1 @文件2` | 同时提供多个文件上下文 |
| 补全触发 | 输入 `@` 后按 `Tab` 或继续输入路径 | 自动补全当前工作区文件路径 |

### 4. 如何执行本地 Shell 命令

| 操作 | 示例 | 说明 |
| :--- | :--- | :--- |
| 执行单条命令 | `!git status` | 直接执行，立即返回结果 |
| 执行 Maven 命令 | `!mvn clean compile` | 编译项目，查看错误 |
| 执行测试 | `!npm test` | 运行前端测试 |
| 查看文件 | `!cat application.yml` | 快速查看配置 |
| 切换 Shell 模式 | 输入 `!` 单独回车 | 进入纯 Shell 模式，连续执行命令 |

> **与 AI 执行的区别**：`!` 命令是原生 Shell 执行，不消耗 Token，不会修改文件，立即返回。

### 5. 如何退出 / 中断会话

| 操作 | 方法 | 效果 |
| :--- | :--- | :--- |
| **正常退出** | 输入 `/exit` 或按 `Ctrl + D` | 优雅退出当前会话 |
| **强制中断当前任务** | `Ctrl + C` | 取消当前正在执行的任务，返回输入框 |
| **回退到之前状态** | `Esc Esc`（连按两次） | 回退对话或代码状态到上一个检查点 |

### 6. 常用快捷键速查表

| 快捷键 | 功能 | 使用场景 |
| :--- | :--- | :--- |
| `\` + `Enter` | 输入框换行 | 输入多行提示词 |
| `Shift + Enter` | 输入框换行 | 备选换行方式 |
| `Ctrl + C` | 中断当前任务 | AI 执行偏离时紧急停止 |
| `Ctrl + D` | 退出会话 | 快速退出 |
| `Ctrl + V` | 粘贴文本/图片 | 粘贴多行日志或截图 |
| `Ctrl + R` | 搜索历史命令 | 找回之前输入的命令 |
| `Ctrl + B` | 后台运行当前任务 | 长任务挂后台，继续对话 |
| `Ctrl + O` | 查看 AI 思考过程 | 展开显示推理过程 |
| `Esc Esc` | 回退/撤销 | 回退到之前状态 |
| `Shift + Tab` | 切换权限模式 | Normal → Auto-Accept → Plan |
| `Alt + P` | 切换模型 | 快速切换 sonnet/opus/haiku |
| `Alt + T` | 切换思考模式 | 开关深度思考 |
| `Alt + O` | 切换 Fast 模式 | 开关快速响应 |
| `@` | 触发文件路径补全 | 引用项目文件 |
| `!` | 执行 Shell 命令 | 快速执行 git/mvn/npm |
| `#` | 添加到 CLAUDE.md | 快速记录项目规范 |
| `/` | 触发斜杠命令 | 打开命令面板 |

### 7. 高频组合操作示例

```bash
# 场景1：粘贴报错日志让 Claude 修复
# 1. 复制终端报错日志（多行）
# 2. 在 Claude 输入框直接 Ctrl+V 粘贴
# 3. 输入：请分析以上报错并修复

# 场景2：结合截图和文件引用修复 UI Bug
# 1. 截图后直接 Ctrl+V 粘贴到输入框
# 2. 继续输入：@src/views/Login.vue 修复登录按钮样式问题

# 场景3：编译-修复循环
# 1. 输入：!mvn clean compile
# 2. 复制编译错误
# 3. 粘贴到 Claude 并输入：修复这些编译错误
# 4. 修复后再次输入：!mvn clean compile 验证

# 场景4：代码审查
# 1. 输入：!git diff
# 2. 复制 diff 内容
# 3. 粘贴并输入：/review 请审查以上变更
```

---

## 五、 核心配置范例

### 1. `~/.claude/settings.json`（全局用户配置）
```json
{
  "permissions": {
    "allow": ["Bash(npm run lint:*)", "WebSearch", "Read"],
    "ask": ["Write(*.ts)", "Bash(git push*)"],
    "deny": ["Read(.env)", "Bash(rm -rf *)"]
  }
}
```

### 2. `~/.claude/CLAUDE.md`（全局项目记忆）
```markdown
# 项目通用规范

## 代码风格
- Java 使用 4 空格缩进
- Vue/JS 使用 2 空格缩进
- 类名使用大驼峰，方法名使用小驼峰

## 数据库规范
- 表名使用下划线命名
- 必须添加索引的字段：create_time, update_time, tenant_id

## API 规范
- 统一返回 Result<T> 包装
- 分页参数统一使用 PageQuery
```

---

## 六、 快捷命令速查（本机已配置）

| 快捷命令 | 对应完整命令 | 说明 |
| :--- | :--- | :--- |
| `claude` | `claude` | 默认启动交互式会话 |
| `cmy` | `claude --dangerously-skip-permissions` | **YOLO 模式**：跳过所有权限确认（高风险） |

---

> **官方文档**：https://code.claude.com/docs/en/cli-reference  
> **更新日期**：2026-09-11
