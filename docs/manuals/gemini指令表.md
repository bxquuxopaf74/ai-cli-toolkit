# Gemini CLI / Agy 使用手册 (CheatSheet)

> 本机同时安装了两个 Gemini 相关 CLI：
> 1. **`gemini`** — Gemini CLI（Google 官方，`gemini --help` 实测可用）
> 2. **`agy`** — Antigravity CLI（Google 增强版，多账号管理）
>
> 日常使用以 **Agy** 为主（通过 `aga` 管理多账号），`gemini` CLI 为辅。

---

## 一、 Gemini CLI（`gemini`）

### 1. 启动与核心参数（实测 `gemini --help`）
| 命令 / 参数 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`gemini`** | `gemini` | 启动交互式会话（默认） |
| **`gemini "<query>"`** | `gemini "分析代码结构"` | 带初始提示词启动 |
| **`gemini -p "<prompt>"`** | `gemini -p "检查 TODO"` | **非交互模式**（headless），跑完退出 |
| **`gemini -i "<prompt>"`** | `gemini -i "重构这个类"` | 执行提示词后继续交互 |
| **`gemini -m <model>`** | `gemini -m gemini-2.5-pro` | 指定模型 |
| **`gemini -y`** | `gemini -y` | **YOLO 模式**：自动接受所有操作 |
| **`gemini --approval-mode <m>`** | `gemini --approval-mode yolo` | 审批模式：default/auto_edit/yolo/plan |
| **`gemini --skip-trust`** | `gemini --skip-trust` | 信任当前工作区（本次会话） |
| **`gemini -w [name]`** | `gemini -w feat-x` | 在新 Git Worktree 中启动 |
| **`gemini -s`** | `gemini -s` | 沙箱模式 |
| **`gemini -r <id\|latest\|N>`** | `gemini -r latest` | 恢复之前的会话 |
| **`gemini -d`** | `gemini -d` | Debug 模式（F12 打开调试控制台） |
| **`gemini --acp`** | `gemini --acp` | 以 ACP 模式启动（供 IDE 接入） |

### 2. 子命令
| 命令 | 说明 |
| :--- | :--- |
| `gemini mcp` | 管理 MCP 服务器 |
| `gemini extensions <cmd>` | 管理扩展（别名 `extension`） |
| `gemini skills <cmd>` | 管理 Agent Skills（别名 `skill`） |
| `gemini hooks <cmd>` | 管理 Hooks（别名 `hook`） |
| `gemini gemma` | 管理本地 Gemma 模型路由 |
| `gemini -l` / `--list-extensions` | 列出所有可用扩展 |
| `gemini -e <list>` | 指定使用的扩展 |

### 3. 权限模式说明
| 模式 | 说明 |
| :--- | :--- |
| `default` | 需审批 |
| `auto_edit` | 自动批准编辑工具 |
| `yolo` | 自动批准所有工具 |
| `plan` | 只读模式 |

### 4. Policy Engine（权限策略）
```bash
# 加载额外策略文件
gemini --policy ./policies/strict.json

# 管理员策略
gemini --admin-policy ./policies/admin.json

# 限定 MCP 服务器
gemini --allowed-mcp-server-names db-server,browser-server
```

---

## 二、 Agy CLI（`agy`）

### 1. 启动与核心参数（实测 `agy --help`）
| 命令 / 参数 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`agy`** | `agy` | 启动交互式会话 |
| **`agy -p "<prompt>"`** | `agy -p "检查代码"` | 非交互模式，打印响应后退出 |
| **`agy -i "<prompt>"`** | `agy -i "重构这个类"` | 执行提示词后继续交互 |
| **`agy -c`** | `agy -c` | 继续最近一次对话 |
| **`agy --conversation <id>`** | `agy --conversation abc-123` | 按 ID 恢复对话 |
| **`agy --model <m>`** | `agy --model gemini-3.8-flash-high` | 指定模型 |
| **`agy --effort <level>`** | `agy --effort high` | 推理强度：low/medium/high |
| **`agy --add-dir <dir>`** | `agy --add-dir ../frontend` | 添加额外目录到工作区 |
| **`agy --dangerously-skip-permissions`** | - | 自动批准所有工具权限（YOLO） |
| **`agy --sandbox`** | `agy --sandbox` | 沙箱模式（终端限制） |
| **`agy --mode <m>`** | `agy --mode accept-edits` | 执行模式：accept-edits/plan |
| **`agy --new-project`** | - | 为本次会话创建新项目 |
| **`agy --project <id\|name>`** | `agy --project my-project` | 指定项目 |

### 2. 子命令
| 命令 | 说明 |
| :--- | :--- |
| `agy models` | 列出可用模型 |
| `agy agent` / `agy agents` | 列出可用 Agent |
| `agy update` | 升级 CLI |
| `agy mcp` | 管理 MCP 服务器（add/remove/list/enable/disable） |
| `agy plugin` / `agy plugins` | 管理插件（install/uninstall/list/enable/disable） |
| `agy changelog` | 显示变更日志 |
| `agy install` | 配置环境路径和 Shell 设置 |
| `agy remote-control` | 管理远程控制后台守护进程 |
| `agy mic-serve` | 将本机麦克风提供给远程 CLI |

### 3. 可用模型（实测 `agy models`）
| 模型 ID | 说明 |
| :--- | :--- |
| `gemini-3.8-flash-high/medium/low` | Gemini 3.8 Flash（高/中/低推理） |
| `gemini-3.7-flash-high/medium/low` | Gemini 3.7 Flash |
| `gemini-3.6-flash-high/medium/low` | Gemini 3.6 Flash |
| `gemini-3.1-pro-high/low` | Gemini 3.1 Pro |
| `claude-sonnet-4-6` | Claude Sonnet 4.6（Thinking） |
| `claude-opus-4-6-thinking` | Claude Opus 4.6（Thinking） |
| `gpt-oss-120b-medium` | GPT-OSS 120B（Medium） |

---

## 三、 多账号管理（`aga`）

> 详见 [Agy账号管理使用手册.md](./Agy账号管理使用手册.md)

### 1. 日常命令
```powershell
aga                       # 等同于 aga list
aga list                  # 列出已保存账号
aga status                # 查看当前状态
aga use c                 # 切换到账号 c
aga use c --verify        # 切换并验证
aga verify                # 验证当前凭据
```

### 2. 首次登录新账号
```powershell
aga login da              # 保存当前账号，清除凭据进入登录流程
agy                        # 启动 Agy，浏览器完成授权
# 授权成功后退出 Agy
aga capture --verify       # 捕获并保存凭据
```

### 3. 其他管理命令
```powershell
aga save <别名>            # 直接保存当前凭据
aga archive <别名>          # 归档账号
aga cancel                 # 取消登录中断
```

### 4. 凭据管理机制
- **存储方式**：Windows Credential Manager（不导出为文件，不显示 Token）
- **活动凭据**：`gemini:antigravity`
- **账号槽位**：`gemini:antigravity:account:<别名>`
- **状态文件**：`~/.gemini/.current_account`（不含 Token）

> Windows 与 WSL 共用同一组凭据，切换影响两端。切换前必须退出所有 Agy 会话。

---

## 四、 日常最常用操作速查

### 1. 如何粘贴截图 / 上传图片
| 方法 | 操作步骤 |
| :--- | :--- |
| **剪贴板直接粘贴** | 截图后直接 `Ctrl + V` 粘贴到输入框 |
| **引用图片文件** | 在输入中描述图片路径 |
| **启动时带图** | `gemini @image.png "分析这个界面"` |

### 2. 如何输入多行文本
| 方法 | 快捷键 |
| :--- | :--- |
| **换行不发送** | `Shift + Enter` |
| **续行符换行** | 行尾输入 `\` 后按 `Enter` |
| **多行粘贴** | 直接 `Ctrl + V` 粘贴多行内容 |

### 3. 如何执行本地命令
| 操作 | 示例 |
| :--- | :--- |
| 执行 git | `!git status` |
| 执行 Maven | `!mvn clean compile` |

### 4. 如何退出 / 中断
| 操作 | 方法 |
| :--- | :--- |
| **正常退出** | `/exit` 或 `Ctrl + D` |
| **中断当前任务** | `Ctrl + C` |

### 5. 高频组合操作示例
```bash
# 场景1：切换账号后使用
aga use da
agy

# 场景2：Gemini CLI YOLO 模式
gemini -y "重构整个 service 层"

# 场景3：headless 批量任务
gemini -p "统计项目代码行数" --approval-mode yolo

# 场景4：粘贴报错日志分析
# Ctrl+V 粘贴多行日志 → 输入"分析这个错误的原因"
```

---

## 五、 配置说明

### 1. 配置文件路径
| 路径 | 说明 |
| :--- | :--- |
| `~/.gemini/` | Gemini/Agy 配置目录 |
| `~/.gemini/GEMINI.md` | 全局提示词文件（CC Switch 管理） |
| `~/.gemini/.env` | 环境变量（API Key 等） |
| `~/.gemini/config/mcp_config.json` | MCP 配置 |

### 2. 与 CC Switch 的关系
- **CC Switch 管理**：Provider、提示词、MCP、Skills
- **aga 管理**：OAuth 登录凭据
- **两者互不覆盖**，可独立使用

---

## 六、 快捷命令速查表

| 快捷命令 | 对应完整命令 | 说明 |
| :--- | :--- | :--- |
| `agy` | `agy` | 默认启动 Antigravity |
| `gemini` | `gemini` | 启动 Gemini CLI |
| `aga` | `aga list` | 多账号管理 |
| `asw` | `aga use <name>` | 快速切换账号 |
| `gsw` | `aga use <name>` | 同上（兼容旧习惯） |
| `up-agy` | `agy update` | 升级 Agy (Antigravity CLI) |
| `up-gemini` | `update-gemini` | 升级 Google Gemini CLI |

---

> **详细多账号管理**：见 `Agy账号管理使用手册.md`  
> **更新日期**：2026-09-11（基于本机实测 `gemini --help` 与 `agy --help` 整理）
