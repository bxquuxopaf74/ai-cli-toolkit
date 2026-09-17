# Herdr CLI 使用手册 (CheatSheet)

> 适用版本：herdr（本机实测 `herdr --help`）  
> 核心价值：多 Agent 面板编排与状态管理、0-Token 静默监控、事件驱动唤醒  
> 配套手册：
> - [Herdr-Watchdog使用与安装指南.md](./Herdr-Watchdog使用与安装指南.md)（`herdr-watch`）
> - [Herdr-Pane名称同步使用手册.md](./Herdr-Pane名称同步使用手册.md)（`hsync`）

---

## 一、 主命令与子命令一览（实测 `herdr --help`）

### 1. 顶层命令
| 命令 | 说明 |
| :--- | :--- |
| **`herdr`** | 启动或附加到持久会话 |
| **`herdr status [server\|client]`** | 显示本地客户端与运行中服务端状态 |
| **`herdr update`** | 下载并安装最新版本 |
| **`up-hdr`** / **`up-herdr`** | **统一快捷升级**：调用 `herdr update` 升级并打印版本 |
| **`herdr completion <shell>`** | 生成 Shell 补全脚本（zsh/bash/fish/powershell） |
| **`herdr server stop`** | 通过 API socket 停止运行中的服务端 |
| **`herdr server reload-config`** | 在运行中的服务端重载 `config.toml` |
| **`herdr config reset-keys`** | 备份 `config.toml` 并移除自定义键绑定 |
| **`herdr channel set <stable\|preview>`** | 选择 stable 或 preview 更新通道 |
| **`herdr --session <name>`** | 使用或创建命名持久会话 |
| **`herdr --remote <ssh-target>`** | 通过 SSH 附加到远程 Herdr 服务端 |

### 2. 子命令组（完整列表）
| 子命令组 | 说明 |
| :--- | :--- |
| **`herdr agent <sub>`** | **Agent / 终端面板控制与检查**（list/get/read/send-keys/prompt/rename/focus/wait/attach/start/explain） |
| **`herdr pane <sub>`** | **Pane 终端控制**（list/current/get/rename/split/swap/move/close/resize/zoom/focus/send-keys/send-text/wait-output/run/report-agent 等） |
| **`herdr integration <sub>`** | **管理内置 Agent 集成**（install/uninstall/status） |
| **`herdr session <sub>`** | 管理命名持久会话 |
| **`herdr workspace <sub>`** | 工作区辅助命令 |
| **`herdr worktree <sub>`** | Git Worktree 辅助命令 |
| **`herdr tab <sub>`** | Tab 辅助命令 |
| **`herdr notification <sub>`** | 通知辅助命令 |
| **`herdr machine <sub>`** | 管理已保存的 SSH 机器 |
| **`herdr api <sub>`** | 查看 socket API 元数据与运行时状态 |
| **`herdr config <sub>`** | 配置管理 |
| **`herdr channel <sub>`** | 更新通道管理 |

---

## 二、 Agent 管理命令详解（`herdr agent`）

| 子命令 | 语法 | 说明 |
| :--- | :--- | :--- |
| **`list`** | `herdr agent list` | 列出所有已注册 Agent 及实时状态 |
| **`get`** | `herdr agent get <name>` | 查看指定 Agent 的详细状态 |
| **`read`** | `herdr agent read <name>` | 读取 Agent 终端输出 |
| **`send-keys`** | `herdr agent send-keys <name> <keys>` | 向 Agent 发送按键 |
| **`prompt`** | `herdr agent prompt <name> "<msg>"` | **向 Agent 提交任务/消息** |
| **`rename`** | `herdr agent rename <name> <new>` | 重命名 Agent |
| **`focus`** | `herdr agent focus <name>` | 聚焦到指定 Agent |
| **`wait`** | `herdr agent wait <name> --timeout <s>` | 阻塞等待 Agent 到达指定状态（慎用，可能超时） |
| **`attach`** | `herdr agent attach <name>` | 直接附加到 Agent 终端 |
| **`start`** | `herdr agent start <...>` | 在已有 Pane 中启动支持的交互式 Agent |
| **`explain`** | `herdr agent explain` | 解释 Agent 检测状态 |

---

## 三、 Pane 管理命令详解（`herdr pane`）

| 子命令 | 说明 |
| :--- | :--- |
| **`list`** | 列出所有 Pane |
| **`current`** | 显示当前 Pane |
| **`get`** | 显示指定 Pane 信息 |
| **`layout`** | 显示 Pane 布局信息 |
| **`rename`** | 重命名 Pane（`herdr pane rename <id> <name>`） |
| **`split`** | 分割 Pane |
| **`swap`** | 交换 Pane 位置 |
| **`move`** | 移动 Pane |
| **`close`** | 关闭 Pane |
| **`resize`** | 调整 Pane 大小 |
| **`zoom`** | 切换 Pane 全屏缩放 |
| **`focus`** | 聚焦到相邻 Pane |
| **`send-keys`** | 向 Pane 发送按键 |
| **`send-text`** | 向 Pane 发送文本 |
| **`wait-output`** | 等待匹配的 Pane 输出 |
| **`run`** | 在 Pane 中运行命令 |
| **`report-agent`** | 上报 Pane Agent 生命周期状态 |
| **`report-agent-session`** | 上报 Pane Agent 会话身份 |
| **`release-agent`** | 释放 Pane Agent 生命周期权限 |

---

## 四、 集成管理（`herdr integration`）

| 子命令 | 说明 |
| :--- | :--- |
| **`status`** | 查看各 CLI 集成状态 |
| **`install`** | 安装指定 CLI 集成 |
| **`uninstall`** | 卸载指定 CLI 集成 |

### 已支持的集成
```bash
herdr integration install claude           # Claude Code 集成
herdr integration install codex            # Codex CLI 集成
herdr integration install antigravity-cli  # Agy (Antigravity) 集成
```

---

## 五、 看门狗工具（`herdr-watch`）

> 详见 [Herdr-Watchdog使用与安装指南.md](./Herdr-Watchdog使用与安装指南.md)

### 核心参数
| 参数 | 缩写 | 说明 |
| :--- | :--- | :--- |
| `--coordinator` | `-c` | 监工 Agent 名称（必填） |
| `--worker` | `-w` | 被监控 Worker Agent 名称（必填） |
| `--mode` | 无 | 判定模式：git/status/flag/auto |
| `--worktree` | 无 | Worker Git Worktree 目录 |
| `--daemon` | `-d` | **后台守护进程（强烈推荐）** |
| `--interval` | 无 | 轮询间隔（秒，默认 30） |
| `--timeout` | 无 | 超时保护（秒，默认 7200） |
| `--message` | `-m` | 自定义完成通知（支持 `{worker}`/`{head}`/`{elapsed}` 等插值） |

### 常用示例
```bash
# Git 交付模式（代码开发任务）——最常用
herdr-watch -c coordinator -w agy1 --worktree "D:\ai-coding\project" --daemon

# 状态监听模式（分析/测试任务）
herdr-watch -c main -w reviewer --mode status --daemon

# 自定义通知
herdr-watch -c main -w agy1 --worktree "D:\project" \
  -m "通知主控：{worker} 已完成并提交 {head}（耗时 {elapsed}）。请合并代码。" --daemon
```

---

## 六、 日常最常用操作速查（Daily Operations CheatSheet）

### 1. 查看所有 Agent 状态
```bash
herdr agent list
```

### 2. 向 Agent 发送任务
```bash
herdr agent prompt cxd-stm "修复登录接口的空指针异常"
herdr agent prompt agy1 "审查刚才提交的代码"
```

### 3. 读取 Agent 终端输出
```bash
herdr agent read agy1
```

### 4. 同步 Pane 名称
```bash
hsync --dry-run    # 先预览
hsync               # 执行同步
```

### 5. 启动后台监控（零 Token 消耗）
```bash
# 启动后立即可做其他事，Worker 完成后自动唤醒 Coordinator
herdr-watch -c coordinator -w agy1 --worktree D:\project --daemon
```

### 6. 检查集成状态
```bash
herdr integration status

# 某个 CLI 状态未上报时重新安装
herdr integration install claude
herdr integration install codex
```

---

## 七、 快捷命令速查表

| 快捷命令 | 对应完整命令 | 说明 |
| :--- | :--- | :--- |
| `hsync` | `herdr-sync-names` | Pane 标签同步为 Agent 名称 |
| `herdr-watch` | `python herdr_watch.py` | 后台看门狗监控 |

---

## 八、 故障排查

| 问题 | 解决方案 |
| :--- | :--- |
| `server_not_running` | 启动或附加 Windows Herdr 会话；WSL 端必须用桥接入口 |
| WSL 找不到 `hsync` | 确认 `~/.local/bin` 在 PATH 中：`command -v hsync` |
| Pane 有标签但 `no live agent` | `herdr integration status` 检查；必要时 `herdr integration install <cli>` |
| `herdr-watch` 前台阻塞 | 加 `--daemon` 参数，立即返回 |

---

> **配置文件**：`C:\Users\20636\AppData\Roaming\herdr\config.toml`  
> **日志目录**：`C:\Users\20636\AppData\Roaming\herdr\logs\`  
> **更新日期**：2026-09-11（基于本机实测 `herdr --help` 及各子命令 `--help` 输出整理）
