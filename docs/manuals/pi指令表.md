# Pi Coding Agent CLI 使用手册 (CheatSheet)

> 适用版本：pi（@earendil-works/pi-coding-agent，本机实测 `pi --help`）  
> 特点：极简轻量、原生多模型轮换（Ctrl+P Cycling）、7 级思考深度、扩展/技能/主题体系

---

## 一、 启动方式与核心命令

### 1. 基础启动
| 命令 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`pi`** | `pi` | 启动交互式会话 |
| **`pi "<prompt>"`** | `pi "列出 src/ 下所有 .ts 文件"` | 带初始提示词启动交互 |
| **`pi -p "<task>"`** | `pi -p "检查项目 TODO"` | **非交互模式**：处理完退出（可脚本化） |
| **`pi @文件 "<msg>"`** | `pi @prompt.md @image.png "这是什么问题"` | 启动时直接附带文件/图片 |
| **`pi -c`** | `pi --continue "上次说到哪了"` | 继续上一次会话 |
| **`pi -r`** | `pi --resume` | 弹出会话选择器恢复会话 |
| **`pi --name "<n>"`** | `pi -n "重构auth模块"` | 启动命名会话 |
| **`pi --model <pattern>`** | `pi --model openai/gpt-4o "重构代码"` | 指定模型（支持 `provider/id` 前缀） |
| **`pi --model sonnet:high`** | `pi --model sonnet:high "解决复杂问题"` | 模型 + 思考等级简写 |
| **`pi --thinking <level>`** | `pi --thinking high "..."` | 思考等级：off/minimal/low/medium/high/xhigh/max |
| **`pi --models <patterns>`** | `pi --models sonnet:high,haiku:low` | 限定 Ctrl+P 轮换的模型集合（支持 glob：`anthropic/*`） |
| **`pi -a`** | `pi -a` | 信任项目本地文件（免确认；`-na` 相反） |
| **`pi --list-models`** | `pi --list-models sonnet` | 列出可用模型（可模糊搜索） |
| **`pi --export <file>`** | `pi --export session.jsonl out.html` | 导出会话为 HTML |

### 2. 工具控制（安全边界）
| 参数 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`--tools` / `-t`** | `pi --tools read,grep,find,ls -p "审查 src/ 代码"` | **只读模式**：仅允许列出的工具 |
| **`--exclude-tools` / `-xt`** | `pi --exclude-tools ask_question` | 黑名单禁用指定工具 |
| **`--no-tools` / `-nt`** | `pi -nt` | 禁用所有工具（纯对话） |
| **`--no-builtin-tools` / `-nbt`** | `pi -nbt` | 只禁用内置工具，保留扩展工具 |

### 3. 扩展与资源加载
| 参数 | 说明 |
| :--- | :--- |
| `--extension` / `-e <path>` | 加载扩展文件（可多次） |
| `--no-extensions` / `-ne` | 禁用扩展发现 |
| `--skill <path>` | 加载技能文件/目录（可多次） |
| `--no-skills` / `-ns` | 禁用技能发现 |
| `--theme <path>` / `--use-theme <name>` | 加载/指定主题 |
| `--no-context-files` / `-nc` | 不加载 AGENTS.md 和 CLAUDE.md |
| `--append-system-prompt <text>` | 追加系统提示词（可多次） |

### 4. 管理子命令
| 命令 | 说明 |
| :--- | :--- |
| `pi install <source> [-l]` | 安装扩展源（`-l` 装到本地项目） |
| `pi remove/uninstall <source>` | 移除扩展源 |
| `pi update [source\|self\|pi]` | 更新 pi、扩展或模型目录 |
| `pi list` | 列出已安装扩展 |
| `pi config [-l]` | 打开 TUI 启用/禁用包资源（Tab 切换作用域） |
| `pi auth print-api-key --provider openai` | 打印 Provider API Key |
| `pi auth print-bearer-token --provider openai-codex` | 打印 OAuth Bearer Token（过期自动刷新） |

### 5. 快捷命令（本机已配置）
| 快捷命令 | 对应完整命令 | 说明 |
| :--- | :--- | :--- |
| `pi` | `pi` | 默认启动 |
| `piy` | `pi -a` | 自动信任项目配置（零弹窗直跑） |
| **`up-pi`** | `update-pi` | **统一升级**：通过 Volta 自动升级 `@earendil-works/pi-coding-agent` 并输出版本 |

> 注：Pi 架构上天然无工具确认弹窗（内置工具自主直跑），`-a` 解决的是项目信任询问。

---

## 二、 日常最常用操作速查（Daily Operations CheatSheet）

### 1. 如何粘贴截图 / 图片
- 会话中直接 **`Ctrl+V`** 粘贴剪贴板图片
- 启动时引用图片文件：`pi @screenshot.png "分析这个界面问题"`

### 2. 如何输入多行 / 换行
| 方法 | 操作 |
| :--- | :--- |
| 换行不发送 | `Shift+Enter`（终端支持时）或 `\` + `Enter` |
| 多行粘贴 | 直接 `Ctrl+V` 粘贴多行文本 |

### 3. 如何引用本地文件
- 输入 **`@`** 触发文件路径补全（内置 read/grep/find/ls 工具配合）
- 启动时批量引用：`pi @src/Main.java @pom.xml "分析依赖问题"`

### 4. 如何切换模型（多模型轮换）
- 会话中按 **`Ctrl+P`** 循环切换模型
- 限定轮换范围：`pi --models claude-sonnet,claude-haiku,gpt-4o`
- 带思考等级轮换：`pi --models sonnet:high,haiku:low`

### 5. 如何退出 / 中断
| 操作 | 方法 |
| :--- | :--- |
| 正常退出 | `Ctrl+C` 两次 或 `/exit` |
| 中断当前操作 | `Ctrl+C` |

### 6. 高频组合操作示例
```bash
# 场景1：只读代码审查（不可能改文件）
pi --tools read,grep,find,ls -p "审查 src/ 的代码质量并输出报告"

# 场景2：复杂问题高思考
pi --thinking high "分析这个分布式锁的竞态条件"

# 场景3：快速模型对比
pi --models sonnet:high,gpt-4o "这个 SQL 怎么优化" # Ctrl+P 轮换对比答案

# 场景4：非交互脚本集成
pi -p --output json "统计项目代码行数" > stats.json
```

---

## 三、 配置说明

### 1. 配置文件路径（CC Switch 统一管理）
| 路径 | 说明 |
| :--- | :--- |
| `~/.pi/agent/models.json` | 可用模型列表（CC Switch 注入） |
| `~/.pi/agent/models-store.json` | 模型目录缓存 |
| `~/.pi/agent/settings.json` | 设置（已配 `"defaultProjectTrust": "always"`） |
| `~/.pi/agent/auth.json` | 认证信息 |
| `~/.pi/agent/APPEND_SYSTEM.md` | 全局系统提示词追加（启动自动叠加） |
| `~/.pi/agent/extensions/` | 扩展目录（已装 herdr-agent-state.ts 状态同步） |
| `~/.pi/agent/sessions/` | 会话记录 |

### 2. 支持的环境变量（部分）
`ANTHROPIC_API_KEY`、`OPENAI_API_KEY`、`DEEPSEEK_API_KEY`、`GEMINI_API_KEY`、`XAI_API_KEY`、`GROQ_API_KEY`、`OPENROUTER_API_KEY`、`MISTRAL_API_KEY`、`MINIMAX_API_KEY`、`ZAI_API_KEY` 等 20+ Provider。

### 3. 当前本机配置
- 已通过 CC Switch 接入 DeepSeek 渠道（`deepseek-v4-pro` / `deepseek-v4-flash`）
- 已安装 Herdr 状态同步扩展，运行状态实时上报 Herdr 面板
- Windows 与 WSL 双端软链接共享配置

---

> **更新日期**：2026-09-11（基于本机实测 `pi --help` 输出整理）
