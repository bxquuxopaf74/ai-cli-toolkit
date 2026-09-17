# Hermes Agent CLI 使用手册 (CheatSheet)

> 适用版本：Hermes Agent (Nous Research)  
> 官方文档：https://hermes-agent.nousresearch.com/docs  
> 特点：持久记忆、技能自我进化、多平台 Gateway、多 Surface（CLI/TUI/Desktop/Dashboard）

---

## 一、 启动方式与核心命令

### 1. 基础启动
| 命令 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`hermes`** | `hermes` | 启动交互式会话（默认 CLI 界面） |
| **`hermes --tui`** | `hermes --tui` | 启动 Ink TUI（支持停靠 widget） |
| **`hermes desktop`** | `hermes desktop` | 启动原生桌面应用（别名 `hermes gui`） |
| **`hermes dashboard`** | `hermes dashboard` | Web 管理面板 + 内嵌聊天 |
| **`hermes proxy`** | `hermes proxy` | 启动 OpenAI 兼容本地代理（可给 Codex/Aider 用，免 API Key） |
| **`hermes chat -q "<q>"`** | `hermes chat -q "解释这段代码"` | 单次查询（非交互） |
| **`hermes -z "<prompt>"`** | `hermes -z "生成日报"` | 一次性提示词执行 |
| **`hermes --yolo`** | `hermes --yolo` | YOLO 模式：全自动执行工具与脚本 |
| **`hermes --worktree`** | `hermes --worktree` | 在隔离 Git Worktree 中运行 |
| **`hermes --in <dir>`** | `hermes --in D:\project` | 指定工作目录启动 |
| **`hermes --continue [name]`** | `hermes --continue` | 继续上次会话 |
| **`hermes --resume <session>`** | `hermes --resume 20260225_143052_a1b2c3` | 恢复指定会话 |
| **`hermes --profile <name>`** | `hermes --profile work` | 使用指定 Profile（隔离配置/技能/记忆） |
| **`hermes --safe-mode`** | `hermes --safe-mode` | 安全模式启动 |
| **`hermes --accept-hooks`** | - | 接受 hooks（配合 YOLO 自动化） |
| **`hermes --ignore-rules`** | - | 忽略项目规则文件 |

### 2. 配置与模型
| 命令 | 说明 |
| :--- | :--- |
| `hermes setup` | 交互式初始化向导 |
| `hermes model` | 选择默认模型和提供商 |
| `hermes moa` | 配置 Mixture of Agents 模型槽位 |
| `hermes fallback` | 管理降级 Provider（主模型失败时启用） |
| `hermes config` | 读写配置项（`hermes config set KEY VAL`） |
| `hermes doctor` | 健康检查诊断 |
| `hermes verify` | 验证配置 |
| `hermes update` | 检查并安装更新 |
| `hermes skin` | 管理主题皮肤 |
| `hermes profile` | Profile 管理 |

### 3. 认证与安全
| 命令 | 说明 |
| :--- | :--- |
| `hermes login` / `logout` | 登录 / 登出 |
| `hermes auth` | 认证管理（`hermes auth add openai-codex` 等） |
| `hermes secrets` | 管理外部密钥源（Bitwarden、1Password） |
| `hermes egress` | 管理 iron-proxy 出口凭据注入防火墙 |
| `hermes security` | 安全设置 |
| `hermes approvals` | 审批模式管理 |

### 4. 扩展能力
| 命令 | 说明 |
| :--- | :--- |
| `hermes skills` | 技能管理（搜索/安装） |
| `hermes bundles` | 技能包管理 |
| `hermes plugins` | 插件管理 |
| `hermes mcp` | MCP 服务器管理 |
| `hermes tools` | 工具管理 |
| `hermes lsp` | Language Server Protocol 管理 |
| `hermes browser` | 真实浏览器 Profile 辅助 |
| `hermes computer-use` | 桌面控制 |
| `hermes curator` | 技能维护（整理/归档） |
| `hermes pets` | 宠物吉祥物 |

### 5. 后台与调度
| 命令 | 说明 |
| :--- | :--- |
| `hermes cron` | 定时任务管理 |
| `hermes gateway` | 消息网关管理（Telegram/Discord/Slack 等） |
| `hermes webhook` | Webhook 路由与事件驱动运行 |
| `hermes kanban` | 多 Profile 协作看板 |
| `hermes worktree` | 审计与回收累积的 Git Worktree |
| `hermes serve` | 服务模式 |
| `hermes acp` | ACP Server（供 VS Code / Zed / JetBrains 接入） |

### 6. 会话与数据
| 命令 | 说明 |
| :--- | :--- |
| `hermes sessions` | 会话管理 |
| `hermes memory` / `memory-graph` | 记忆管理 |
| `hermes journey` / `learning` | 学习历程 |
| `hermes insights` | 用量分析 |
| `hermes monitoring` | 监控 |
| `hermes checkpoints` | 文件系统检查点 |
| `hermes backup` / `dump` / `import` | 备份/导出/导入 |
| `hermes logs` | 查看日志 |
| `hermes prompt-size` | 提示词体积分析 |

### 7. 消息平台子命令
`hermes whatsapp`、`hermes whatsapp-cloud`、`hermes slack`、`hermes send`、`hermes peer`、`hermes portal`、`hermes pairing`、`hermes sync`、`hermes pause` / `resume`、`hermes status`

### 8. 快捷命令（本机已配置）
| 快捷命令 | 对应完整命令 | 说明 |
| :--- | :--- | :--- |
| `hm` | `hermes` | 默认启动交互会话 |
| `hmy` | `hermes --yolo` | **YOLO 模式**：全自动执行 |
| `henv` | 激活 Hermes Python 环境 | 优先 `D:\tools\hermes-env`，回退自带 venv |
| `up-hm` / `up-hermes` | `hermes update` | 统一快捷升级 |

> 本机已在 `~/.hermes/.env` 写入 `HERMES_YOLO_MODE=1` 与 `HERMES_ACCEPT_HOOKS=1`，`hm` 启动即锁定 YOLO。

---

## 二、 会话内斜杠命令（完整指令表）

### 1. 会话管理
| 指令 | 别名 | 说明 |
| :--- | :--- | :--- |
| **`/new [name]`** | `/reset` | 开新会话 |
| **`/clear`** | - | 清屏 + 新会话 |
| **`/retry`** | - | 重发上一条消息 |
| **`/undo [N]`** | - | 回退 N 个用户轮次并重新提问 |
| **`/title [name]`** | - | 命名会话 |
| **`/prompt`** | `/compose` | 在 `$EDITOR` 中撰写下一条提示词 |
| **`/compress`** | `/compact` | 压缩上下文（`here [N]` 保留 N 轮；`--preview` 预览） |
| **`/stop`** | - | 杀掉后台进程 |
| **`/rollback [N]`** | - | 列出/恢复文件系统检查点 |
| **`/diff [mode] [--stat]`** | - | 查看当前目录 Git 变更（staged/all/session） |
| **`/snapshot [sub]`** | - | 创建/恢复 Hermes 配置+状态快照 |
| **`/bg <prompt>`** | - | 在独立后台会话中运行提示词 |
| **`/btw <question>`** | - | 侧问：不打断主对话的旁路提问 |
| **`/queue <prompt>`** | `/q` | 排队提示词到下一轮 |
| **`/steer <prompt>`** | - | **在下一次工具调用后注入消息（运行中转向）** |
| **`/agents`** | `/tasks` | 显示活跃 Agent 与运行中任务 |
| **`/goal [text\|sub]`** | - | 跨轮次常驻目标（status/pause/resume/clear） |
| **`/subgoal [text]`** | - | 管理当前目标的验收标准 |
| **`/branch [name]`** | `/fork` | 分叉会话 |
| **`/resume [name]`** | - | 恢复命名会话 |
| **`/sessions`** | - | 浏览并恢复历史会话 |
| **`/handoff <platform>`** | - | 把当前会话移交给消息平台 |
| **`/status`** | - | 会话、模型、Token、上下文信息 |
| **`/redraw`** | - | 强制重绘 UI |

### 2. 配置调整
| 指令 | 说明 |
| :--- | :--- |
| **`/config`** | 显示配置 |
| **`/model [name] [--global]`** | 切换模型（默认仅当前会话生效） |
| **`/personality [name]`** | 设置人格 |
| **`/reasoning [level\|show\|hide]`** | 推理强度：none..xhigh/max/ultra |
| **`/fast [normal\|fast]`** | 优先/快速处理通道 |
| **`/verbose`** | 循环工具进度显示：off → new → all → verbose → log |
| **`/voice [on\|off\|tts]`** | 语音模式 |
| **`/yolo`** | 切换审批绕过 |
| **`/busy [queue\|steer\|interrupt]`** | 工作时收到消息的行为 |
| **`/skin [name]`** | 切换主题 |
| **`/indicator [style]`** | TUI 忙碌指示器：kaomoji/emoji/unicode/ascii |
| **`/statusbar`** | `/sb` 切换状态栏 |
| **`/timestamps [on\|off]`** | `/ts` 消息时间戳 |
| **`/footer [on\|off]`** | Gateway 回复的运行时元数据页脚 |
| **`/battery [on\|off]`** | 状态栏电量指示 |
| **`/reload`** | 重新加载 `.env` 到运行中会话 |
| **`/reload-mcp`** | 重载 MCP 服务器 |
| **`/reload-skills`** | 重扫技能目录 |

### 3. 工具与技能
| 指令 | 说明 |
| :--- | :--- |
| **`/tools [list\|enable\|disable]`** | 管理工具 |
| **`/toolsets`** | 列出工具集 |
| **`/skills`** | 搜索/安装/管理技能 |
| **`/bundles`** | 列出技能包 |
| **`/learn <source>`** | 从目录/URL/当前对话学习可复用技能 |
| **`/memory [pending\|approve\|reject]`** | 审查待写入的记忆 / 审批门 |
| **`/cron [sub]`** | 管理定时任务 |
| **`/suggestions`** | `/suggest` 审查建议的自动化 |
| **`/blueprint [name]`** | `/bp` 从蓝图搭建自动化 |
| **`/curator [sub]`** | 技能维护（status/run/pin/archive） |
| **`/kanban [sub]`** | 多 Profile 协作看板 |
| **`/moa <prompt>`** | 单提示词走 Mixture-of-Agents 预设 |
| **`/browser [connect\|status]`** | CDP 连接到你的实时浏览器 |
| **`/plugins`** | 列出插件 |
| **`/pet`** / **`/hatch`** | 宠物吉祥物控制 / 生成新宠物 |

### 4. 信息查询
| 指令 | 说明 |
| :--- | :--- |
| **`/help`** | 显示所有命令（**权威来源**，新命令常增） |
| **`/usage [reset]`** | Token 用量与速率限制 |
| **`/insights [days]`** | 用量分析 |
| **`/whoami`** | 斜杠命令访问级别（admin/user） |
| **`/profile`** | 当前 Profile 信息 |
| **`/platforms`** | `/gateway` 平台连接状态 |
| **`/journey`** | `/learning` 学到的技能与记忆时间线 |
| **`/copy [N]`** | **复制上一条回复到剪贴板** |
| **`/paste`** | **附加剪贴板图片** |
| **`/image <path>`** | **附加本地图片文件** |
| **`/version`** | `/v` 显示版本 |
| **`/update`** | 更新 Hermes |
| **`/debug [nous\|local]`** | 上传调试报告，获取分享链接 |

### 5. Gateway 专用
`/approve [session|always]`、`/deny [all] [reason]`、`/restart`、`/sethome`、`/topic`、`/platform <pause|resume|list>`、`/commands [page]`

### 6. 退出
| 指令 | 说明 |
| :--- | :--- |
| **`/quit`** | `/exit` 退出 CLI；`--delete` 同时删除会话历史 |

---

## 三、 日常最常用操作速查（Daily Operations CheatSheet）

### 1. 如何粘贴截图 / 上传图片 ⭐
| 方法 | 操作 | 说明 |
| :--- | :--- | :--- |
| **剪贴板图片** | 会话中输入 **`/paste`** | 附加剪贴板中的截图（Hermes 官方推荐方式） |
| **本地图片文件** | **`/image <path>`** | 如 `/image ./screenshots/bug.png` |
| **终端直接粘贴** | `Ctrl+V` | 取决于终端与界面模式支持 |

> **重要**：Hermes 的图片输入是通过 `/paste` 与 `/image` 命令实现的，这是最可靠的方式。

### 2. 如何输入多行 / 换行
| 方法 | 操作 | 说明 |
| :--- | :--- | :--- |
| **外部编辑器（推荐长文本）** | **`/prompt`**（别名 `/compose`） | 在 `$EDITOR`（VS Code/vim）中撰写，保存退出后回填 |
| **换行不发送** | `Shift+Enter` 或 `\`+`Enter` | 取决于终端支持 |
| **多行粘贴** | `Ctrl+V` | 直接粘贴多行日志/代码 |

### 3. 如何复制 AI 回复
- **`/copy`** 或 **`/copy N`** — 把上一条（或第 N 条）回复复制到系统剪贴板

### 4. AI 跑偏了怎么办（运行中转向）⭐
| 方法 | 操作 |
| :--- | :--- |
| **`/steer <prompt>`** | 在下一次工具调用后立即注入你的纠正，不打断整体流程 |
| **`/queue <prompt>`** | 排队到下一轮再发 |
| **`/stop`** | 杀掉后台进程 |
| **`/undo [N]`** | 回退 N 个用户轮次重新提问 |
| **`/rollback [N]`** | 恢复文件系统检查点（代码改坏了用这个） |
| **`/busy steer`** | 设置忙碌时消息默认为转向行为 |

### 5. 如何退出 / 中断
| 操作 | 方法 |
| :--- | :--- |
| 正常退出 | `/quit` 或 `/exit` |
| 退出并删历史 | `/quit --delete` |
| 中断当前操作 | `Ctrl+C` |
| 清屏 + 新会话 | `/clear` |

### 6. 上下文管理（避免超窗降智）
| 操作 | 命令 |
| :--- | :--- |
| 查看上下文占用 | `/status` |
| 压缩上下文 | `/compress`（`/compress here 5` 保留最近 5 轮） |
| 预览压缩效果 | `/compress --preview` |
| 侧问不污染主上下文 | `/btw <问题>` |

### 7. 高频组合操作示例
```bash
# 场景1：粘贴报错截图分析
# Win+Shift+S 截图 → 在 Hermes 中输入 /paste → 补充说明"分析这个报错"

# 场景2：长提示词用编辑器写
/prompt        # 打开 VS Code 写多行需求 → 保存退出自动回填

# 场景3：代码改坏了回滚
/rollback      # 列出检查点 → 选择恢复点

# 场景4：AI 执行中途纠偏
/steer 别改 pom.xml，只改 Service 层

# 场景5：长任务后台跑
/bg 重构整个 service 层并补齐单元测试
/agents        # 查看后台任务进度

# 场景6：复制 AI 生成的报告
/copy          # 上一条回复进剪贴板
```

---

## 四、 配置体系与文件路径

### 1. 核心文件
| 路径 | 说明 |
| :--- | :--- |
| `~/.hermes/config.yaml` | 主配置（**只放设置，不放密钥**） |
| `~/.hermes/.env` | API 密钥与敏感信息（**仅放凭证**） |
| `~/.hermes/auth.json` | OAuth 令牌与凭证池 |
| `~/.hermes/SOUL.md` | 人设/个性设定 |
| `~/.hermes/skills/` | 已安装技能 |
| `~/.hermes/memories/MEMORY.md` | 全局记忆（条目以 `§` 分隔） |
| `~/.hermes/memories/USER.md` | 用户画像 |
| `~/.hermes/state.db` | 会话存储（SQLite + FTS5） |
| `~/.hermes/sessions/` | 网关路由索引、*.jsonl 会话记录 |
| `~/.hermes/logs/` | 网关与错误日志 |
| `~/.hermes/skins/` | 自定义主题 |
| `~/.hermes/desktop-plugins/` | 桌面应用 UI 插件 |
| `~/.hermes/tui-widgets/` | TUI 组件应用 |
| `~/.hermes/pets/` | 宠物吉祥物 |
| `~/.hermes/hermes-agent/` | 源码（git 安装时） |

### 2. Profile 隔离
`~/.hermes/profiles/<name>/` 同构布局，各自独立 skills / plugins / cron / memories。

### 3. 配置修改铁律 ⚠️
**永远用 `hermes config set KEY VAL`，不要手改 `config.yaml`** — 一个缩进错误就会损坏文件并搞挂实时 Gateway。

### 4. 本机双端共享
| 内容 | 共享方式 | 独立保留 |
| :--- | :--- | :--- |
| `config.yaml`、`auth.json`、`.env`、`SOUL.md`、`skills/`、`memories/`、`cron/` | Windows → WSL 软链接 | - |
| `state.db` / `kanban.db` | **不共享** | 保留在 WSL 本地 ext4（避免 9p 挂载点锁机制引发 `disk I/O error`） |

---

## 五、 多平台 Gateway

支持平台：Telegram、Discord、Slack、WhatsApp、iMessage、Signal、Matrix、Teams、Email 等十余种，**具备完整工具访问权限**（不只是聊天）。

```bash
hermes gateway start     # 启动网关
hermes gateway status    # 查看状态
hermes gateway stop      # 停止
```

> **注意**：从 CLI 会话创建的 cron 任务是**本地的**，输出只保存到本地（`cronjob action='list'` 可查），不会回推到当前 CLI 会话。要收到通知，任务的 `deliver` 必须指向已接入网关的消息平台（如 `deliver='telegram'`）。

---

## 六、 多代理与并行

### 1. delegate_task（会话内工具）
直接在对话中描述并行子任务，Hermes 用 `delegate_task` 派生子代理（独立上下文、独立终端会话，仅返回最终摘要）。适合分钟级并行子任务。

### 2. 派生独立 Hermes 进程（长任务）
```bash
# 一次性任务
hermes chat -q "研究 GRPO 论文并写摘要到 ~/research/grpo.md"

# 交互式多实例（tmux）
tmux new-session -d -s backend -x 120 -y 40 'hermes -w'
tmux send-keys -t backend '构建用户管理 REST API' Enter
tmux capture-pane -t backend -p | tail -30
```

> **建议**：改代码的 Agent 加 `-w`（worktree 模式）避免 git 冲突；定时任务用 `cronjob` 工具而非派生进程。

---

## 七、 故障排查

| 问题 | 解决 |
| :--- | :--- |
| 无法启动 | `hermes doctor` 诊断 |
| 模型无响应 | 检查 `~/.hermes/.env` 中 API Key |
| 配置不生效 | 用 `hermes config set`，勿手改 yaml |
| WSL 中 `disk I/O error` | `state.db` 必须留在 WSL 本地 ext4，不能跨 9p |
| Windows 键位/BOM/WinError 10106 | 见技能 `references/windows-quirks.md` |
| 工具缺失/语音异常/网关问题 | 见技能 `references/troubleshooting.md` |
| "Hermes 能不能做 X？" | 查 https://hermes-agent.nousresearch.com/docs/llms.txt（全量特性索引） |

---

## 八、 主题皮肤

```bash
hermes config set display.skin <name>   # 应用皮肤（所有界面约 1 秒内实时重绘）
hermes skin set <key> <hex>             # 微调当前皮肤某个颜色
```

> **规则**：改颜色要编辑**当前激活的皮肤**，不要 fork `default`（会丢掉调色板并重置背景）。

---

> **官方文档**：https://hermes-agent.nousresearch.com/docs  
> **全量特性索引**：https://hermes-agent.nousresearch.com/docs/llms.txt  
> **GitHub**：https://github.com/NousResearch/hermes-agent  
> **更新日期**：2026-09-11（基于本机实测 `hermes --help` 与官方技能参考文档整理）
