# Kimi Code CLI 使用手册 (CheatSheet)

> 适用版本：kimi-cli v1.41.0（本机已安装）  
> 官方文档：https://moonshotai.github.io/kimi-cli/  
> 特点：Agent/Shell 双模式、Plan 模式、AFK 模式、支持粘贴图片/视频、Ctrl-S 运行中转向

---

## 一、 启动方式与核心命令

### 1. 基础启动
| 命令 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`kimi`** | `kimi` | 启动交互式会话（Agent 模式） |
| **`kimi -p "<task>"`** | `kimi -p "检查项目 TODO"` | **Print 模式**：非交互单次执行，自动批准工具调用，跑完即退 |
| **`kimi --yolo`** | `kimi -y` | YOLO 模式：自动批准所有操作 |
| **`kimi --plan`** | `kimi --plan` | 以 Plan 模式启动（只读研究与规划） |
| **`kimi --afk`** | `kimi --afk` | AFK 模式：无人值守，自动批准并自动跳过 AI 的提问 |
| **`kimi -m <model>`** | `kimi -m kimi-k2.5` | 指定模型启动 |
| **`kimi --thinking`** | `kimi --thinking` | 开启 Thinking 模式（`--no-thinking` 关闭） |
| **`kimi -C`** | `kimi --continue` | 继续当前目录最近一次会话 |
| **`kimi -S`** | `kimi --session` | 恢复会话（无 ID 时弹出交互选择器） |
| **`kimi -w <dir>`** | `kimi -w D:\project` | 指定工作目录启动 |
| **`kimi --add-dir <dir>`** | `kimi --add-dir ..\frontend` | 挂载额外目录到工作区（可重复） |

### 2. 子命令
| 命令 | 说明 |
| :--- | :--- |
| `kimi login` / `kimi logout` | 登录 / 登出 Kimi 账号（OAuth 浏览器授权） |
| `kimi models` | 无此命令，用会话内 `/model` 刷新并切换模型 |
| `kimi mcp add/remove/list/test/auth` | 管理 MCP 服务器 |
| `kimi plugin` | 管理插件 |
| `kimi web` | 启动 Web UI 界面 |
| `kimi term` | 运行 Toad TUI（基于 Kimi ACP 服务） |
| `kimi vis` | Agent 追踪可视化面板（Wire 事件时间线、用量统计） |
| `kimi export` | 导出会话数据 |
| `kimi info` | 显示版本与协议信息 |
| `kimi acp` | 以 ACP server 运行（供 IDE 接入） |

### 3. 统一快捷升级命令
| 命令 | 对应执行 | 说明 |
| :--- | :--- | :--- |
| **`up-km`** / **`up-kimi`** | `uv tool upgrade kimi-cli` | **一键升级 Kimi CLI**（自动通过 uv tool 升级到 PyPI 最新版并输出版本号） |
| **`up-all`** / **`up-ai`** | `update-ai-clis` | **全局批量升级**：依次更新包含 Kimi 在内的全部 AI CLI 工具 |

---

## 二、 会话内斜杠命令（完整指令表）

### 1. 帮助与信息
| 指令 | 别名 | 说明 |
| :--- | :--- | :--- |
| **`/help`** | `/h`、`/?` | 全屏显示快捷键、所有命令与已加载 Skills（按 `q` 退出） |
| **`/version`** | - | 显示版本号 |
| **`/changelog`** | `/release-notes` | 显示最近版本变更记录 |
| **`/feedback`** | - | 提交反馈（失败时回退到打开 GitHub Issues） |

### 2. 账号与配置
| 指令 | 别名 | 说明 |
| :--- | :--- | :--- |
| **`/login`** | `/setup` | 登录或配置 API 平台（Kimi Code OAuth 或其他平台 API Key） |
| **`/logout`** | - | 登出当前平台并清理凭据 |
| **`/model`** | - | 刷新模型列表并交互式切换模型与 Thinking 模式 |
| **`/editor`** | - | 设置外部编辑器（如 `/editor vim`），`Ctrl-O` 调用 |
| **`/theme`** | - | 切换深色/浅色主题（`/theme dark`、`/theme light`） |
| **`/reload`** | - | 重新加载配置文件 |
| **`/debug`** | - | 显示上下文调试信息（消息数、token 数、检查点） |
| **`/usage`** | `/status` | 显示 API 用量与配额进度条（仅 Kimi Code 平台） |
| **`/mcp`** | - | 显示已连接 MCP 服务器和工具列表 |
| **`/hooks`** | - | 显示当前配置的 hooks |

### 3. 会话管理
| 指令 | 别名 | 说明 |
| :--- | :--- | :--- |
| **`/new`** | - | 创建新会话并立即切换 |
| **`/sessions`** | `/resume` | 列出当前目录所有会话，方向键选择切换（`Ctrl-A` 切换范围） |
| **`/title`** | `/rename` | 查看或设置会话标题（`/title <text>`，最长 200 字符） |
| **`/undo`** | - | **回退到之前轮次重试**：弹出历史轮次选择器，fork 新会话并预填该轮消息。API 回复异常时的救命命令 |
| **`/fork`** | - | 从当前会话 fork 出新会话（复制完整历史，原会话保留） |
| **`/export`** | - | 导出当前会话为 Markdown（`/export <path>` 指定路径） |
| **`/import`** | - | 从文件或其他会话导入上下文（`/import <file>` 或 `/import <session_id>`） |
| **`/clear`** | `/reset` | 清空当前会话上下文 |
| **`/compact`** | - | 手动压缩上下文（可带指引：`/compact 保留数据库相关讨论`） |

### 4. Skills 与工作区
| 指令 | 说明 |
| :--- | :--- |
| **`/skill:<name>`** | 加载指定 Skill 作为提示词（可附加任务：`/skill:git-commits 修复登录问题`） |
| **`/flow:<name>`** | 执行 Flow Skill 工作流（按流程图从 BEGIN 跑到 END） |
| **`/add-dir`** | 添加额外目录到工作区（`/add-dir <path>`；无参列出已添加目录） |
| **`/init`** | 分析当前项目并生成 `AGENTS.md` |

### 5. 模式与其他
| 指令 | 说明 |
| :--- | :--- |
| **`/plan`** | Plan 模式管理：`/plan` 切换、`/plan on/off`、`/plan view` 查看方案、`/plan clear` 清除 |
| **`/yolo`** | 切换 YOLO 模式（自动批准所有工具调用，状态栏显示黄色标识） |
| **`/afk`** | 切换 AFK 模式（自动批准 + 自动 dismiss AI 提问，状态栏橙色标识） |
| **`/task`** | 交互式后台任务浏览器（三列 TUI：任务列表/详情/输出预览） |
| **`/btw`** | `/btw <问题>` 侧问：不打断主对话的快速提问（隔离上下文，禁用工具） |
| **`/web`** | 切换到 Web UI 继续对话 |
| **`/vis`** | 打开 Agent 追踪可视化面板 |
| **`/upgrade`** | 安装新版 Kimi Code（自动迁移配置与会话） |

> **命令补全**：输入 `/` 自动弹命令列表，支持模糊匹配（`/ses` → `/sessions`，`/clog` → `/changelog`），别名也可匹配。

---

## 三、 键盘快捷键（官方完整表）

| 快捷键 | 功能 |
| :--- | :--- |
| `Ctrl-X` | **切换 Agent / Shell 模式**（Shell 模式下输入直接作为本地命令执行） |
| `Shift-Tab` | 切换 Plan 模式（只读研究与规划） |
| `Ctrl-O` | 在外部编辑器中编辑当前输入（`$VISUAL`/`$EDITOR`/VS Code/vim） |
| `Ctrl-J` | **插入换行**（多行输入） |
| `Alt-Enter` | 插入换行（同 `Ctrl-J`） |
| `Ctrl-S` | **Steer**：streaming 期间将输入立即注入正在运行的轮次（运行中转向） |
| `Ctrl-V` | **粘贴（支持图片和视频文件）** |
| `Ctrl-E` | 展开审批请求完整内容（长命令/Diff 被截断时） |
| `1`–`3` | 审批面板快速选择 |
| `4` | 附带反馈拒绝（输入拒绝原因，反馈会传给 Agent 指导下次尝试） |
| `1`–`5` | 问题面板按编号选择选项 |
| `Ctrl-D` | 退出 Kimi CLI（输入框为空时） |
| `Ctrl-C` | 中断：输入框中清空输入；Agent 运行时中断当前操作 |
| `Enter`（streaming 中） | 消息排队，等当前轮次完成后发送（`↑` 可召回最后一条排队消息编辑） |

### 提示符含义
| 提示符 | 模式 |
| :--- | :--- |
| `✨` | Agent 模式（普通） |
| `💫` | Agent 模式（Thinking） |
| `📋` | Plan 模式 |
| `$` | Shell 模式 |

---

## 四、 日常最常用操作速查（Daily Operations CheatSheet）

### 1. 如何粘贴截图 / 图片 / 视频
- 截图后直接 **`Ctrl-V`** 粘贴：图片缓存到磁盘并显示为 `[image:xxx.png,WxH]` 占位符，发送时图片数据一并传给模型（需模型支持 `image_in`）
- 视频文件同样 `Ctrl-V` 粘贴，路径以文本插入（需模型支持 `video_in`）
- 启动时直接带图：`kimi @image.png "这张图里的问题是什么"`

### 2. 如何输入多行 / 换行
| 方法 | 操作 |
| :--- | :--- |
| **换行不发送** | `Ctrl-J` 或 `Alt-Enter` |
| **外部编辑器** | `Ctrl-O` 打开 vim/VS Code 编辑长 prompt，保存退出后回填 |
| **多行粘贴** | 直接 `Ctrl-V`；超过 1000 字符或 15 行自动折叠为 `[Pasted text #n]` 占位符，发送时自动展开 |

### 3. 如何引用本地文件
- 输入 **`@`** 触发工作目录文件路径补全，方向键选择、`Enter` 确认
- 启动时直接引用：`kimi @prompt.md @src/Main.java "重构这个类"`

### 4. 如何执行本地 Shell 命令
- **`Ctrl-X`** 切换到 Shell 模式（提示符变 `$`），输入即本地执行；再按 `Ctrl-X` 切回 Agent 模式
- Shell 模式下仍可用部分斜杠命令：`/help`、`/exit`、`/version`、`/editor`、`/theme`、`/export`、`/task` 等

### 5. AI 跑偏了怎么办（运行中转向）
- **`Ctrl-S`（Steer）**：不等当前轮次结束，立即把你的纠正注入运行中的上下文
- **`Enter` 排队**：想说的话先排队，当前轮次完成后自动发送
- **`Ctrl-C`**：直接中断当前操作
- **`/undo`**：回退到出问题的轮次之前，fork 重试（原会话保留）

### 6. 如何退出 / 中断
| 操作 | 方法 |
| :--- | :--- |
| 正常退出 | `Ctrl-D`（输入框为空时） |
| 中断当前操作 | `Ctrl-C` |
| 清空输入 | `Ctrl-C`（在输入框中） |

### 7. 高频组合操作示例
```bash
# 场景1：粘贴报错日志修复
# Ctrl+V 粘贴多行日志（自动折叠为占位符）→ 输入"分析并修复" → Enter

# 场景2：截图问 UI 问题
# 截图 → Ctrl+V → 输入 @src/views/Login.vue 修复这个样式问题

# 场景3：长任务无人值守
kimi --afk -p "重构整个 service 层并补齐单元测试"

# 场景4：先规划后执行
# Shift+Tab 进入 Plan 模式 → 让 AI 探索并产出方案 → /plan view 审阅 → 批准后退出 Plan 模式执行

# 场景5：会话导出归档分享
/export D:\reports\session-kimi.md
```

---

## 五、 配置文件

| 路径 | 说明 |
| :--- | :--- |
| `~/.kimi/config.toml` | 主配置文件（模型、主题、平台等） |
| `--config` / `--config-file` | 启动时覆盖配置（此时 `/login`、`/model` 不可用） |

模型选择：默认 Provider 为 Kimi Code（OAuth 登录），也可通过 `/login` 配置其他 OpenAI 兼容平台并选择模型。

---

> **官方文档**：https://moonshotai.github.io/kimi-cli/  
> **LLM 友好版**：https://moonshotai.github.io/kimi-cli/llms.txt  
> **更新日期**：2026-09-11（基于本机 kimi-cli v1.41.0 实测 `--help` 与官方中文文档整理）
