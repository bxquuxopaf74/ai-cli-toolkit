# GitHub Copilot CLI 使用手册 (CheatSheet)

> 适用版本：copilot（@github/copilot，本机实测 `copilot --version` 1.0.95+）  
> 特点：GitHub 官方原生 CLI、支持多模型切换（Claude 3.7 / GPT-4o / GPT-5 等）、原生 GitHub PR/Issue/跨代码库联动、Fleet 多智能体模式与完整的工具权限管控体系。

---

## 一、 启动方式与核心命令

### 1. 基础启动与交互
| 命令 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`copilot`** | `copilot` | 默认启动交互式会话（底层 wrapper 自动追加 `--allow-all` 全授权） |
| **`cpy`** | `cpy` | **极速免审启动**（快捷命令，显式带 `--allow-all` 启动） |
| **`copilot -i "<prompt>"`** | `copilot -i "分析当前工程架构"` | 启动交互会话并自动执行初始 Prompt |
| **`copilot -p "<prompt>"`** | `copilot -p "检查代码规范" --allow-all` | **非交互模式**：执行单次任务并打印结果后自动退出（适合脚本化） |
| **`copilot -s -p "<prompt>"`** | `copilot -s -p "提取版本号"` | **静默模式**：只输出模型文本内容，隐藏耗时与 Token 等统计信息 |
| **`copilot --fleet`** | `copilot --fleet -i "实现新特性并跑通测试"` | **Fleet 多智能体模式**：并行调度多个子 Agent 协同作业 |
| **`copilot --continue`** | `copilot --continue` | 自动恢复并续接最近一次会话 |
| **`copilot --resume`** | `copilot --resume` | 弹出会话列表选择器以恢复历史会话 |
| **`copilot --resume=<id>`** | `copilot --resume=0a2c1c61` | 指定会话 ID 或前缀精准恢复会话 |
| **`copilot --name "<name>"`** | `copilot --name "重构用户模块"` | 为新会话命名，便于后续跟踪与检索 |

### 2. 模型指定与思考深度
| 参数 | 示例 | 说明 |
| :--- | :--- | :--- |
| **`--model <model>`** | `copilot --model claude-3.7-sonnet` | 指定使用的底层模型（如 `gpt-4o`, `claude-3.7-sonnet`, `auto` 等） |
| **`--reasoning-effort <level>`**| `copilot --reasoning-effort high` | 设置思考/推理强度：`none` / `minimal` / `low` / `medium` / `high` / `xhigh` / `max` |
| **`--context <tier>`** | `copilot --context long_context` | 设置上下文窗口级别（`default` 或 `long_context`） |

### 3. 权限安全与 YOLO 模式控制
| 参数 / 标志 | 效果说明 |
| :--- | :--- |
| **`--allow-all`** / **`--yolo`** | **全授权免审（推荐）**：等价于同时开启 `--allow-all-tools`、`--allow-all-paths`、`--allow-all-urls` |
| `--allow-all-tools` | 自动允许执行所有工具调用（Shell、文件修改等），不弹窗二次确认 |
| `--allow-all-paths` | 解除文件路径校验限制，允许读写工程外任意目录路径 |
| `--allow-all-urls` | 解除网络域名限制，允许访问所有外部 HTTP/HTTPS URL |
| `--allow-tool='<tool>'` | 精准白名单授权特定工具（例如 `--allow-tool='shell(git:*)'`） |
| `--deny-tool='<tool>'` | 明确黑名单禁用特定工具（例如 `--deny-tool='shell(git push)'`） |
| `--no-ask-user` | 禁用向用户提问工具（Agent 遇到不确定完全自主决策，不阻塞等待用户） |

### 4. 高级模式与系统集成
| 命令 / 参数 | 说明 |
| :--- | :--- |
| `copilot --autopilot` | **Autopilot 自动驾驶模式**：全自主多轮执行并连续推进任务 |
| `copilot --plan` | **Plan 计划模式**：仅生成执行方案，不直接动手改代码 |
| `copilot --add-dir <path>` | 额外加载外部项目目录，并读取其 `.github/skills` 与 `.github/agents` |
| `copilot mcp` | 查看与管理 MCP 服务器集成 |
| `copilot skill` | 查看与管理本地扩展技能 |
| `copilot sessions` | 会话管理（清理、归档、导出等） |

---

## 二、 快捷命令与升级体系

### 1. 快捷别名对照表
| 快捷命令 | 对应完整命令 | 说明 |
| :--- | :--- | :--- |
| **`cpl`** | `copilot` | 简写启动 Copilot（底层 wrapper 自动补齐免审入参） |
| **`cpy`** | `copilot --allow-all` | **标准 YOLO 免审启动**（符合 Herdr 调度规范） |
| **`copilot-yolo`** | `copilot --allow-all` | 完整语义别名 |
| **`up-cp`** / **`up-copilot`** | `update-copilot` | **独立快捷升级**：自动调用 Volta 更新 `@github/copilot` 并输出版本 |
| **`up-all`** / **`up-ai`** | `update-ai-clis` | **全局一键全量升级**：已包含 Copilot 在内的所有 AI CLI 工具 |

### 2. 升级命令调用方式
```bash
# 1. 仅升级 GitHub Copilot CLI
up-cp
# 或完整命令
up-copilot

# 2. 一键批量更新所有 10+ 款 AI CLI 工具（含 Copilot）
up-all
```

---

## 三、 Herdr 协同与 Agent 调度规范

### 1. 作为 Worker 被调度
在 Herdr 调度体系（`herdr-agent-runner`）中，Copilot 已纳入一等公民：
- **启动命令**：推荐在 Herdr Pane/Tab 中执行 **`cpy`** 或 **`copilot --allow-all`**；
- **免审保障**：系统底层在 `/usr/local/bin/copilot` 已部署智能 wrapper，即使仅输入 `copilot` 也会自动追加 `--allow-all`，绝不因命令执行或改写文件弹出确认死锁；
- **看门狗守护**：配合 `herdr-watch` 使用时，Worker 标签支持命名为 `copilot1`、`cp1` 等（注意：切忌直接将通用名称 `copilot` 传给 `-w` 参数）。

### 2. 经典调度示例
```bash
# 在 Herdr 中创建专用 Tab 并拉起 Copilot Worker
herdr tab create --workspace "$HERDR_WORKSPACE_ID" --label "copilot1" --cwd "$PWD"
herdr pane run "$PANE_ID" "cpy"

# 向 Copilot Worker 投递首轮开发任务
herdr agent prompt copilot1 "请阅读需求文档并修复 src/ 下的相关 Bug"

# 启动后台看门狗静默守护
herdr-watch --coordinator "$HERDR_PANE_ID" --worker "copilot1" --mode status --daemon
```

---

## 四、 常见问题与技巧

1. **凭证与登录状态**：
   - 查看/重新登录：`copilot login`（可通过 GitHub 账号或 Personal Access Token 授权）；
   - 检查版本与更新：`copilot --version` 或 `up-cp`。
2. **多轮执行次数限制**：
   - 默认 autopilot 最多连续执行 5 轮，若任务较长可通过 `--max-autopilot-continues 15` 调大连续推进轮次。
3. **输出导出与分享**：
   - 可在非交互模式下增加 `--share ./session.md` 直接将执行全记录落盘为 Markdown 总结文件。

## 统一管理入口（2026-10 更新）

`cp` 现在保留为系统复制命令；使用 `cpl` 或 `cpy` 启动 Copilot。
`ai-cli status` 显示实际版本、路径与增强状态；`ai-cli doctor` 检测旧版本遮蔽。
原生 footer 支持模型/推理、目录、分支、context、agent 和权限状态；通过 Enhancer 安装 Copilot adapter。
