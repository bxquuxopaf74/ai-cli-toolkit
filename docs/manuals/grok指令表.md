# Grok CLI (Grok Build TUI) 使用手册 (CheatSheet)

> 适用版本：grok（本机实测 `grok --help`）  
> 特点：大上下文长文本解析、Git Worktree 原生支持、Agent Dashboard、跨会话记忆

---

## 一、 启动方式与核心命令

### 1. 基础启动
| 命令 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`grok`** | `grok` | 启动交互式 TUI |
| **`grok "<prompt>"`** | `grok "fix the bug"` | 带初始提示词启动交互会话 |
| **`grok -p "<task>"`** | `grok -p "分析代码结构"` | **单轮模式**：打印响应到 stdout 后退出（headless） |
| **`grok --prompt-file <path>`** | `grok --prompt-file task.md` | 从文件读取单轮提示词 |
| **`grok -c`** | `grok --continue` | 继续当前目录最近一次会话 |
| **`grok -r [id\|title]`** | `grok -r "重构任务"` | 按 ID 或标题恢复会话（无参恢复最近一次；标题不区分大小写） |
| **`grok --fork-session`** | `grok -r xxx --fork-session` | 恢复时分叉为新会话 ID（不污染原会话） |
| **`grok -m <model>`** | `grok -m grok-4` | 指定模型启动 |
| **`grok --reasoning-effort <e>`** | `grok --effort high` | 推理强度（reasoning 模型） |
| **`grok -w [name]`** | `grok -w feat-login "实现登录"` | **在新 Git Worktree 中启动会话**（隔离开发） |
| **`grok --worktree-ref <ref>`** | `grok -w feat --ref v1.3.5` | 指定 Worktree 基于的分支/tag/commit |
| **`grok --cwd <dir>`** | `grok --cwd D:\project` | 指定工作目录 |
| **`grok dashboard`** | `grok dashboard` | 打开 Agent Dashboard（显示所有会话与子代理） |

### 2. 权限与审批
| 参数 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`--always-approve`** | `grok --always-approve` | 自动批准所有工具执行 |
| **`--permission-mode <mode>`** | `grok --permission-mode bypassPermissions` | 权限模式：default / acceptEdits / auto / dontAsk / bypassPermissions / plan |
| **`--allow <rule>`** | `grok --allow "Bash(git *)"` | 权限白名单规则（别名 --allowedTools） |
| **`--deny <rule>`** | `grok --deny "Bash(rm *)"` | 权限黑名单规则 |
| **`--tools <list>`** | `grok --tools read,edit` | 限定可用内置工具（逗号分隔） |
| **`--disallowed-tools <list>`** | - | 移除指定内置工具 |
| **`--sandbox <profile>`** | `grok --sandbox strict` | 沙箱配置（文件系统与网络访问；env: GROK_SANDBOX） |
| **`--no-plan`** | - | 禁用 Plan 模式 |
| **`--no-subagents`** | - | 禁用子代理派生 |
| **`--max-turns <n>`** | `grok -p "..." --max-turns 10` | 限制 Agent 轮次上限 |

### 3. 输出格式（自动化集成）
| 参数 | 说明 |
| :--- | :--- |
| `--output-format plain` | 默认纯文本 |
| `--output-format json` | JSON 输出 |
| `--output-format streaming-json` | NDJSON：每行一个 ACP session update |
| `--output-format streaming-messages-json` | NDJSON：Anthropic Messages API 格式 |
| `--json-schema <schema>` | 结构化输出约束（隐含 json 格式） |
| `--include-partial-messages` | 流式输出增量文本/思考块 |

### 4. 系统提示词定制
| 参数 | 说明 |
| :--- | :--- |
| `--rules <rules>` | 追加额外规则到系统提示词 |
| `--system-prompt-override <p>` | 完全覆盖系统提示词 |
| `--agent <name>` | 使用指定 Agent（名称或定义文件路径） |
| `--agents <json>` | 内联子代理定义 JSON |
| `--verbatim` | 原样发送提示词（不加任何包装） |

### 5. 管理子命令
| 命令 | 说明 |
| :--- | :--- |
| `grok login` / `grok logout` | 登录 / 登出（清除缓存凭据） |
| `grok models` | 列出可用模型 |
| `grok sessions` | 列出、搜索或恢复会话 |
| `grok export` | 导出会话记录为 Markdown |
| `grok usage` | 打印会话 Token 与费用统计 |
| `grok memory` | **管理跨会话记忆** |
| `grok mcp` | 管理 MCP 服务器配置 |
| `grok plugin` | 管理插件与市场源 |
| `grok worktree` | 管理 Git Worktree |
| `grok doctor` | 检查终端、剪贴板、颜色与输入支持 |
| `grok inspect` | 显示当前目录发现的配置 |
| `grok du` | 查看 ~/.grok 磁盘占用 |
| `grok trace` | 导出/上传会话追踪数据 |
| `grok update` | 检查更新或安装指定版本 |
| `grok clone` | 通过 grove 懒克隆 git 仓库（Linux 用 FUSE） |
| `grok wrap <cmd>` | 用本地剪贴板支持运行任意命令（OSC 52 转发） |
| `grok leader` | 管理运行中的 leader 进程 |
| `grok completions` | 生成 Shell 补全脚本（bash/zsh/fish/powershell） |

### 6. 快捷命令（本机已配置）
| 快捷命令 | 对应完整命令 | 说明 |
| :--- | :--- | :--- |
| `gk` | `grok` | 默认启动 |
| `gky` | `grok --always-approve --permission-mode bypassPermissions` | **YOLO 模式**：双重放行所有审批与权限 |
| **`up-gk`** / **`up-grok`** | `grok update` | **统一升级**：调用官方原生 `grok update` 更新并打印版本 |

---

## 二、 日常最常用操作速查（Daily Operations CheatSheet）

### 1. 如何粘贴截图 / 图片
- 会话中直接 **`Ctrl+V`** 粘贴剪贴板图片（`grok doctor` 可检查剪贴板支持是否正常）
- WSL / SSH 远程环境剪贴板不可用时：`grok wrap <命令>` 提供 OSC 52 剪贴板转发

### 2. 如何输入多行 / 换行
| 方法 | 操作 |
| :--- | :--- |
| 换行不发送 | `Shift+Enter` 或 `\` + `Enter` |
| 多行粘贴 | 直接 `Ctrl+V` 粘贴多行文本 |

### 3. 如何执行本地 Shell 命令
- 输入 `!` 前缀直接执行本地命令（如 `!git status`）

### 4. 如何退出 / 中断
| 操作 | 方法 |
| :--- | :--- |
| 正常退出 | `/exit` 或 `Ctrl+D` |
| 中断当前任务 | `Ctrl+C` |
| 中断生成 | `Esc` |

### 5. 高频组合操作示例
```bash
# 场景1：Worktree 隔离开发（不污染主分支）
grok -w feat-sales-plan "实现销售计划接口"
# 完成后：grok worktree 管理/清理

# 场景2：headless 批量任务
grok -p "检查所有 TODO 注释并输出清单" --output-format json > todos.json

# 场景3：恢复昨天的会话继续干
grok -r                # 弹出会话选择器
grok -c                # 直接继续最近一次

# 场景4：结构化提取
grok -p "列出所有 REST 接口" --json-schema '{"type":"object","properties":{"apis":{"type":"array"}}}'
```

---

## 三、 配置说明

### 1. 配置文件路径（CC Switch 统一管理）
| 路径 | 说明 |
| :--- | :--- |
| `~/.grok/config.toml` | 主配置（已写入 `permission_mode = "bypassPermissions"`） |
| `~/.grok/AGENTS.md` | 全局 Agent Rules（启动自动注入；CC Switch 提示词模式管理） |
| `~/.grok/leader.sock` | leader 进程 socket |
| `~/.grok/sessions/` | 会话记录 |
| `~/.grok/installed-plugins/` | 已安装插件 |

> **注意**：Provider、提示词、MCP 由 CC Switch 统一管理，勿手改配置文件。`ai-manage prompt-mode daily/stm/infra` 切换提示词模式。

### 2. 双端共享
- Windows 与 WSL 共享配置、插件目录与会话记录（软链接）
- WSL 保留 Linux 原生 `bin/`（ELF 可执行体）

---

> **更新日期**：2026-09-11（基于本机实测 `grok --help` 输出整理）
