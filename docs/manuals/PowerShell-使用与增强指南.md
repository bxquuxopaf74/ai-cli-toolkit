# PowerShell 7 增强配置与常用操作指南

更新时间：2026-09-07  
适用环境：PowerShell 7.6.5+ (x64) / Windows Terminal

---

## 一、配置文件与维护位置

| 项目 | 路径 | 说明 |
| :--- | :--- | :--- |
| **PowerShell 7 配置** | `~\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` | 主配置文件（包含 PSReadLine、UTF-8、实用函数等） |
| **Windows PowerShell 5.1** | `~\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` | 旧版配置文件（包含环境检测与切换提示） |
| **快捷指令中心** | `C:\Users\20636\.ai-cli\shell\shortcuts.ps1` | AI CLI 工具链、Volta 更新与窗口标题联动配置 |
| **本指南位置** | `~\文档\PowerShell-使用与增强指南.md` | 本地说明文档（支持 `~/文档` 与 `~/Documents` 双路径访问） |

---

## 二、现代化交互特性与快捷键

### 1. 智能命令预测与历史建议 (Predictive IntelliSense)
- **实现原理**：基于 `PSReadLine 2.4+` 与微软官方 `CompletionPredictor 0.1+` 双引擎驱动。
- **展现形式**：输入命令时，光标后方自动呈现浅灰色幽灵文字（`InlineView`）。
- **采纳建议**：按 **右方向键 `→`**，即可一键补全当前整行建议。
- **视图切换**：按 **`F2`** 键，可在“行内幽灵模式”与“下拉列表模式（List View）”之间自由切换。

### 2. 菜单式 Tab 键补全 (MenuComplete)
- 键入命令或参数前缀后按 **`Tab`**，将在光标下方展开交互式网格菜单。
- 支持使用 **方向键（↑ / ↓ / ← / →）** 自由选择需要的选项，再次按 **`Enter`** 即可确认选中。

### 3. 历史命令前缀过滤检索
- **`↑` (向上方向键)**：根据当前已输入的字符作为前缀，向上快速筛选匹配的历史命令。
- **`↓` (向下方向键)**：根据当前前缀，向下筛选匹配的历史命令。
- *示例*：输入 `git` 后连续按 `↑`，只会轮巡以 `git` 开头的命令，无需翻找无关记录。

### 4. 常用按键速查表

| 按键 | 功能 | 说明 |
| :--- | :--- | :--- |
| **`→` (RightArrow)** | 采纳预测建议 | 一键采纳右侧灰色幽灵文字 |
| **`F2`** | 切换预测视图模式 | 在行内模式 (Inline) 与列表模式 (List) 之间切换 |
| **`Tab`** | 弹出菜单式补全 | 弹出可选参数/文件列表，方向键选参 |
| **`Shift + Tab`** | 反向菜单补全 | 逆向选参 |
| **`↑` / `↓`** | 基于前缀搜索历史 | 根据当前已输入的字符过滤历史记录 |
| **`Ctrl + z`** | 撤销编辑 (Undo) | 恢复上一步编辑 |
| **`Ctrl + r`** | 交互式历史搜索 | 关键字全局正则搜索历史命令 |
| **`Esc`** | 清空当前输入行 | 快速废弃当前编辑 |

---

## 三、常用提效函数与快捷别名

已内置多项贴合 Linux/macOS 习惯的日常高频操作别名与提效函数：

### 1. 文件与路径操作
- **`touch <file1> [file2...]`**  
  快速创建空文件，若文件已存在则刷新修改时间戳。  
  *示例*：`touch app.ts README.md`
- **`which <command>`**  
  查看指定命令或可执行文件的真实绝对路径（类似 Linux `which`）。  
  *示例*：`which git`、`which pwsh`
- **`open [path]`**  
  在 Windows 资源管理器中打开指定目录或选中文件（默认当前目录 `.`）。  
  *示例*：`open .`、`open package.json`
- **`..` / `...` / `....`**  
  多级父目录快速回退。  
  *示例*：输入 `..` 等同于 `cd ..`；输入 `...` 等同于 `cd ../..`

### 2. 系统权限
- **`admin`**  
  快速以管理员身份拉起一个独立的 PowerShell 7 窗口。

### 3. 网络代理管理
端口默认指向本地 Clash/v2ray 常见端口 `127.0.0.1:7897`（支持 HTTP/HTTPS/SOCKS5）。

| 命令 | 别名 | 功能说明 |
| :--- | :--- | :--- |
| `Set-Proxy` | `set_proxy` | 开启控制台代理环境变量（支持指定 `-Port`） |
| `Unset-Proxy` | `unset_proxy` | 清除当前终端的所有代理环境变量 |
| `Test-Proxy` | `test_proxy` | 测试 Google 连接状态并校验代理是否生效 |

### 4. AI CLI 与工具链快捷命令 (来自 shortcuts.ps1)

| 简写 | 对应完整命令 | 说明 |
| :--- | :--- | :--- |
| `cx` | `codex` | 启动 OpenAI Codex CLI |
| `cxf` | `codex --full-auto` | 全自动模式启动 Codex |
| `cxd` | `codex --dangerously-bypass-approvals-and-sandbox` | 全权限模式启动 Codex |
| `cxl` | `list_sessions.py` | 列出 Codex 历史会话 |
| `gmy` | `gemini --skip-trust -y` | 跳过信任提示启动 Gemini CLI |
| `cmy` | `claude --dangerously-skip-permissions` | 跳过权限提示启动 Claude Code |
| `up-cx` / `up-codex` | `update-codex` | 升级 OpenAI Codex CLI |
| `up-cc` / `up-claude` | `update-claude` | 升级 Claude Code |
| `up-cb` / `up-codebuddy` | `update-codebuddy` | 升级 CodeBuddy（自动规避 NODE_OPTIONS 冲突） |
| `up-gk` / `up-grok` | `update-grok` | 升级 Grok CLI |
| `up-pi` | `update-pi` | 升级 Pi Coding Agent |
| `up-hm` / `up-hermes` | `update-hermes` | 升级 Hermes Agent |
| `up-km` / `up-kimi` | `update-kimi` | 升级 Kimi Code CLI（通过 uv tool） |
| `up-hdr` / `up-herdr` | `update-herdr` | 升级 Herdr 终端管理器 |
| `up-agy` | `update-agy` | 升级 Agy (Antigravity CLI) |
| `up-pw` / `up-playwright` | `update-playwright` | 升级 Playwright Test & MCP |
| `up-ai` / `up-all` | `update-ai-clis` | 一键批量更新所有 AI CLI 工具 |

---

## 四、编码与环境标准

- 控制台输入编码、输出编码与默认参数对象全局设为 **UTF-8** (`[System.Text.Encoding]::UTF8`)。
- 彻底避免在 Windows Terminal、VSCode 内置终端等环境处理中文路径、Git Commit 信息时的乱码问题。
- 关闭输入错误时的系统嘀嘀声（`BellStyle None`）。

---

## 五、旧版 5.1 兼容说明

如果不慎在旧版或第三方软件中调起了原版 **Windows PowerShell 5.1**，其 Profile 已内置醒目提醒条幅：

```text
============================================================
[!] 提示: 当前使用的是旧版 Windows PowerShell 5.1
    推荐直接输入 'pwsh' 切换至现代化 PowerShell 7 获得最佳体验！
============================================================
```

直接键入 `pwsh` 并回车，即可平滑切换至 PowerShell 7。
