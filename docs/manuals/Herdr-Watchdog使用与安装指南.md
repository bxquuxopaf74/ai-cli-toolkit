# Herdr Watchdog (`herdr-watch`) 使用手册与跨平台安装部署指南

> **核心价值**：消除多 Agent 协作中的大模型轮询消耗，实现 **0 Token 静默挂起**、**事件驱动自动唤醒**、**全 CLI 智能解卡**、**长周期限流冷却死等自愈** 与 **Antigravity 多账号池无缝轮换**。

---

## 一、 工具背景与核心原理

### 1. 痛点：传统主控轮询与长耗时等待的弊端
当使用 **Codex / AGY (Antigravity) / Claude** 作为主控（Coordinator）派发长周期任务给 Worker Agent 时：
- **Token 浪费剧烈**：若主控每隔 1~2 分钟执行一次 `herdr agent get` 查询状态，每次轮询都会带入完整上下文进行大模型推理。等待 1 个小时可能无意义消耗数万至数十万 Token。
- **上下文膨胀与超窗**：大量重复的状态查询输出会污染主控的上下文窗口，导致上下文截断。
- **交互弹窗死锁**：Worker 首次进入项目时常弹出工作区信任确认（`[y/n]`），主控投递任务会因 Worker 处于 `blocked` 状态而卡死。
- **配额限流中断**：大模型遭遇 429、5 小时限流或周限时，任务直接报错终止，人工不介入就无法推进。
- **切号串台与会话冲突**：同一项目下多 Worker 并发时，若盲目使用 `-c`（`--continue`）恢复会话，会按修改时间误打开别的会话导致严重串台。

### 2. 解决方案：Sidecar 看门狗（事件驱动 + 自愈闭环）
`herdr-watch` 是一个轻量级、跨平台的后台守护进程，具备四大自愈能力：
1. **主控交权（0 Token）**：主控派发任务后，使用 `--daemon` 启动 `herdr-watch`，随即结束当前对话回合（进入休眠状态，Token 消耗停滞在 0）。
2. **无人值守自动解卡（Auto-Unblock）**：自动抓取终端，识别工作区信任与权限确认弹窗并模拟按键放行。
3. **限流冷却死等（方案 2）**：遭遇长周期限流自动进入 `[COOLING]` 状态静默挂起，看板实时展示剩余倒计时；用户中途不想等可随时取消与清理；到期自动唤醒接续。
4. **Agy 多账号自动轮换（方案 3）**：Agy 额度用完自动调用 `aga use` 切号，并通过唯一的会话 UUID 精准断点续接；全池耗尽时自动降级到方案 2 死等，绝不无意义死循环切号。
5. **反向唤醒**：任务正常交付或异常解除后，自动通过 `herdr agent prompt` 将事件推送给主控，唤醒主控进入下一阶段！

```mermaid
flowchart TD
    Coord[主控 Coordinator] -->|派发任务| Worker[工作 Agent]
    Coord -->|启动守护| Watch[herdr-watch 后台进程]
    Coord -.->|立即休眠| Idle[0 Token 挂起等待]

    subgraph WatchdogCore [herdr-watch 自愈与监听循环]
        Watch --> Scan[扫描终端输出与 Herdr 状态]
        Scan --> CheckUnblock{检测到权限/信任确认?}
        CheckUnblock -- 是 --> AutoUnblock[Auto-Unblock 自动按键放行]
        
        Scan --> CheckQuota{检测到 429 限流 / 配额耗尽?}
        CheckQuota -- 是 --> RoutePlan{判断 Agent 类型}
        
        RoutePlan -- Antigravity Agy --> Plan3[方案 3: Agy 账号池调度]
        RoutePlan -- 非 Agy --> Plan2[方案 2: 进入 COOLING 冷却挂起]
        
        subgraph Plan3_Inner [方案 3: 账号轮换]
            Plan3 --> HasNext{池内有可用备用号?}
            HasNext -- 有 (如 b->c->da) --> SwitchAcc[1. 停止 Worker\n2. aga use 切号\n3. agy --conversation UUID 精准断点接续]
            HasNext -- 无 (全池耗尽) --> FallbackPlan2[安全降级: 查最早刷新时间]
        end
        
        FallbackPlan2 --> Plan2
        
        subgraph Plan2_Inner [方案 2: 零 Token 冷却死等]
            Plan2 --> CoolingMode[进入 [COOLING] 状态\n看板展示 REMAINING 倒计时]
            CoolingMode --> SleepHeartbeat[低频休眠心跳]
            SleepHeartbeat --> Expired{冷却时间到?}
            Expired -- 否 --> SleepHeartbeat
            Expired -- 是 --> AutoResume[解除冷却，注入恢复提示词继续]
        end
        
        Scan --> CheckDone{交付完成? (Git提交/状态空闲)}
        CheckDone -- 是 --> Wakeup[反向唤醒主控 herdr agent prompt]
    end

    SwitchAcc --> Scan
    AutoResume --> Scan
    AutoUnblock --> Scan
    Wakeup --> Coord
```

---

## 二、 运行环境与 Agent 兼容性

| 维度 | 兼容范围 | 说明 |
| :--- | :--- | :--- |
| **操作系统** | **Windows 10/11** (PowerShell / CMD)<br>**WSL 2** (Ubuntu / Debian 等) | 支持 Windows 原生与 WSL 跨环境无缝调用，路径自动双向转换 |
| **支持的主控 (Coordinator)** | **Codex**, **Antigravity (AGY)**, **Claude Code**, **Pi**, **Grok** 等 | 支持任意在 Herdr 中注册的 Agent 名称或 Pane ID（如 `wJ:p4`） |
| **支持的工人 (Worker)** | **AGY (agy1~agy5)**, **Codex**, **Claude**, **Hermes** 等 | 支持任意工作终端实例 |
| **多账号管理集成** | **AGA (Antigravity Account Manager)** | 深度结合 `aga` 实现多账号动态扫描、轮转与状态账本记录 |
| **外部依赖** | Python 3.8+、Git、Herdr CLI | **零第三方 Python 库依赖**（全部使用标准库实现） |

---

## 三、 CLI 运维与可视化大盘命令（0 Token 实时监控）

用户或监工 Agent 可在任何时候运行以下命令查看系统状态或干预任务，**完全不消耗任何 Token**：

| 命令 | 适用场景 / 说明 |
| :--- | :--- |
| `herdr-watch ps` (或 `list`) | **核心大盘**：查看当前活跃的任务列表（含 `[RUNNING]` 运行中与 `[COOLING]` 冷却中任务）、已耗时、倒计时等 |
| `herdr-watch ps -a` | **全量看板**：查看包含历史已完成、已终止、已取消的全量任务大盘 |
| `herdr-watch ps -g <group>` | **分组看板**：仅查看指定项目/会话分组下的看门狗任务 |
| `herdr-watch top` | **动态监控**：终端全屏交互式刷新大盘（类似 Linux `top`，按 `Ctrl+C` 退出） |
| `herdr-watch logs <worker>` | **日志查看**：查看指定 Worker 的判定与自愈日志（默认输出最后 50 行） |
| `herdr-watch logs <worker> -f` | **实时跟随**：实时跟踪指定 Worker 的看门狗输出（类似 `tail -f`） |
| `herdr-watch stop <worker>` (或 `kill`) | **手动取消**：终止指定 Worker 的后台看门狗守护进程（如冷却中不想等了随时取消） |
| `herdr-watch clean` | **清理历史**：一键清除所有已完成、已终止或陈旧的历史任务状态记录 |
| `herdr-watch takeover <worker> -c <new_coord>` | **跨会话接管**：原主控 Session 关闭后，让新 Session 接管该 Worker 的完成通知 |

### 看板界面展示示例（支持冷却倒计时与目标时间）

运行 `herdr-watch ps`：
```text
===================================================================================================================
WORKER    GROUP             COORDINATOR  MODE  STATUS     ELAPSED  PID    PROGRESS / DETAIL
-------------------------------------------------------------------------------------------------------------------
agy1      stm-rd-platform   wJ:p1        git   [COOLING]  15m30s   12345  REMAINING: 09h 42m | TARGET: 2026-09-12 04:00 | 原因: Weekly quota limit reached
agy2      stm-rd-platform   wJ:p2        git   [RUNNING]  45m10s   12348  ahead: +1 (clean) 4a8b1c2
===================================================================================================================
共计 2 个任务。 (仅展示活跃中任务，加 -a 显示全部)
```

---

## 四、 核心功能一：长周期限流冷却管理与死等自愈（方案 2）

当后台 Worker（Codex、Claude、Agy 等）遭遇大模型速率限制（429 Too Many Requests / Resource Exhausted / Weekly Quota Limit）时，可能需要等待数小时甚至十几个小时。看门狗实现了完备的**长周期零 Token 冷却死等与全链路可观测机制**：

### 1. 智能限流特征与时间解析
看门狗内置双模时间解析引擎：
- **绝对时间解析**：自动解析 ISO 8601 时间戳（如 `2026-09-12T04:00:00Z`）或本地时间（如 `2026-09-12 04:00:00`），精确对齐官方配额重置时间点。
- **相对时长解析**：自动识别控制台文本中的自然语言等待说明（如 `try again in 5h 30m`、`wait 45 minutes`、`resets in 12 hours`）。
- **保底阶梯冷却**：若报错中未标明具体恢复时间，系统按错误严重级别自动设置阶梯冷却期（默认 30 分钟至 12 小时周限）。

### 2. 零 Token 静默死等（`[COOLING]` 状态）
- 进入冷却期后，看门狗**立即停止**向 Worker 发送任何 Prompt，彻底避免在限流期间反复请求导致封禁或浪费 Token；
- 任务状态标记为 `[COOLING]`，看门狗转入低频轻量级休眠心跳（仅维持本地定时器）。

### 3. 全景观板与透明可观测
- 用户随时执行 `herdr-watch ps` 或 `herdr-watch top` 即可看到：
  - 任务处于 `[COOLING]`；
  - 明确标出 **剩余倒计时**（如 `REMAINING: 09h 42m`）；
  - 明确标出 **目标唤醒时间**（如 `TARGET: 2026-09-12 04:00`）；
  - 明确标出 **限流原因**（如 `Weekly quota limit reached`）。
- 一切透明可控，绝不需要人工盲目猜测 Worker 是否挂死。

### 4. 用户随时干预：不想等了如何取消与清理？
如果用户发现需要等十几个小时，中途改变主意不想等了：
1. **取消后台看门狗**：
   ```bash
   herdr-watch stop agy1
   ```
   看门狗后台进程立即安全退出，终止冷却等待。
2. **清理看板记录**：
   ```bash
   herdr-watch clean
   ```
   一键清除该已终止任务的状态文件，看板瞬间恢复清爽。
3. **释放 Worker 终端**（可选）：
   ```bash
   herdr agent stop agy1
   ```

### 5. 冷却到期自动唤醒接续与【统一纯净提示词规范】
- 倒计时归零后，看门狗自动解除 `[COOLING]` 状态；
- **纯净提示词规范（全系统统一）**：看门狗向原会话窗口**仅注入干脆利落的业务指令**：
  > `"请继续执行刚才未完成的任务。"`
- **严禁注入噪音废话**：绝不携带 `[Watchdog]`、`换号完成`、`Sub2API`、`冷却结束` 等对大模型任务而言属于无意义干扰的提示词，确保模型注意力 100% 聚焦于代码与业务本身。

---

## 五、 核心功能二：Codex Sub2API 中转极简心跳探针与周末 48 小时挂机（方式 2）

Codex 通常使用的是自建或第三方中转平台（如 Sub2API），没有其他多账号，且中转站按量计费、根本无法查询固定的额度刷新时间。看门狗内置了**极简旁路心跳探针引擎（方式 2）**，完美支撑周末/节假日公司电脑无人值守挂机：

### 1. 旁路极简心跳探针原理
- **零额外进程**：无需在 Herdr 中新建多余的 Codex Agent 终端，看门狗（Python 后台守护进程）直接自动读取 `~/.codex/config.toml` 中的 `base_url`、`token` 和 `model`；
- **微量 Token 消耗**：每隔 30 分钟（默认 1800 秒，可由 `--probe-interval` 调节），看门狗纯后台向 Sub2API 发送一次极简测试包（仅试探 1 个 Token），耗费微乎其微；
- **状态毫秒级裁决**：
  - 若返回 `HTTP 200` 且无错误：判定额度已恢复（后台已充值或通道已畅通）；
  - 若返回 `401` / `402` / `429` / `insufficient_quota`：继续静默休眠等待下一个 30 分钟周期；
- **原会话零污染**：探活过程完全在网络层静默完成，原 Codex 窗口不会产生任何诸如“hello”之类的探活垃圾对话记录。

### 2. 周末 48 小时无人值守挂机与防超时设计
针对“电脑放公司全自动处理完所有任务、没额度就等额度”的挂机需求：
1. **无限超时支持**：支持设置 `--timeout 0`（0 表示无限超时，永不强制退出）；
2. **探活期间冻结超时计时**：一旦 Worker 触发限流进入 `[PROBING]` 状态，看门狗**自动暂停任务运行超时计时器**。无论在探针模式下等待数小时还是数天，看门狗都不会将任务判定为超时报警，安心死等额度恢复；
3. **额度恢复原地接续**：探活成功瞬间，看门狗在原 Codex 窗口直接注入纯净提示词：`"请继续执行刚才未完成的任务。"`，Worker 瞬间满血复活继续干活；完成后提交代码唤醒主控，主控派发下一任务！

### 3. 大盘实时监控（`[PROBING]` 状态）
运行 `herdr-watch ps` 或 `herdr-watch top` 随时掌握探活进度：
```text
===================================================================================================================
WORKER    GROUP             COORDINATOR  MODE  STATUS     ELAPSED  PID    PROGRESS / DETAIL
-------------------------------------------------------------------------------------------------------------------
codex1    stm-rd-platform   wJ:p1        git   [PROBING]  14h20m   12345  Sub2API探活中(每30m | 已试探4次 | 下次剩余: 18m20s)
===================================================================================================================
```

---

## 六、 核心功能三：Agy 多账号智能轮换与集群协同断点接续（方案 3）

Antigravity（Agy）具有多账号配额机制，且系统中所有 Agy CLI 进程共享 Windows 底层凭据（Windows Credential Manager / `gemini:antigravity`）。看门狗深度集成了 Antigravity 账号管理工具（`aga`），为多 Agy Worker 并发环境打造了严密的**全局集群协同切号协议**：

### 1. 动态账号池扫描与状态账本
- 看门狗通过 `aga list` 动态读取本地配置的所有 Agy 账号（如 `b`、`c`、`da` 等）；
- 在本地维护持久化账本：`~/.ai-cli/state/agy_pool_status.json`；
- 记录每个账号的当前状态（`AVAILABLE` / `EXHAUSTED`）、耗尽时间与预计刷新时间（周刷新自动计算至下周一 00:00）；到期后自动恢复为 `AVAILABLE`。

### 2. 额度耗尽自动切号 SOP（全局协同退出机制）
当系统内任一 Agy Worker 报错配额耗尽（`Quota exceeded` / `Resource exhausted` / `Individual quota reached`）时，看门狗执行以下精密流转：
1. **跨进程互斥排队**：获取 `agy_cluster_switch.lock`，防止多 Worker 几乎同时耗尽时并发踩踏切号；
2. **退出前精准记录会话 UUID**：自动扫描 `history.jsonl`，提取系统中全部活跃 Agy Worker（如 `agy1`、`agy2`、`agy4`、`agy5`）工作区一对一对应的独一无二的 `conversationId`（UUID），并持久化保存；
3. **全局协同退出（释放旧凭据）**：除保护主控 Coordinator 外，向系统内所有活跃 Agy Worker 发送 `/exit` + `Enter`，等待它们彻底退回到 Shell 命令行；**这是保证新账号凭据在内存中彻底生效的核心前提**；
4. **系统活动凭据切换**：从池中找到下一个标记为 `AVAILABLE` 的可用账号，调用 `aga use <next_account> --force` 刷新底层凭据并更新 `.current_account`；
5. **精准 UUID 原位拉起（严禁 `-c`）**：使用各自独有的 UUID：`agy --conversation <UUID> --dangerously-skip-permissions` 将所有 Worker 重新拉起，100% 精确回到原会话断点，绝不串台！
6. **纯净提示词接续**：对触发切号的 Worker（及被中断的 working Worker），仅注入干脆利落的业务指令：`"请继续执行刚才未完成的任务。"`，不带任何废话。

### 3. 精准断点续接与防串台（为什么严禁使用 `-c`？）
- **为什么绝对不用 `agy -c`**：
  在多 Worker 并发运行或同一个代码工程目录下，`agy -c`（`--continue`）仅依赖会话文件的**最后修改时间**拾取会话。这会导致所有 Worker 争抢最近一个 session，产生**灾难性的会话交叉错乱与代码串台**！
- **精准 UUID 接续实现**：
  看门狗通过工作区精准映射与会话历史解析，在重新拉起时直接以参数化形式指定唯一的会话 ID：
  ```bash
  agy --conversation <UUID> --dangerously-skip-permissions
  ```
  **100% 精确回到原会话上下文断点**，完美兼顾免密执行与绝对防串台！

### 4. 全池耗尽防死锁与自动降级
- **防止无意义死循环**：若池内所有账号的额度全部用尽，看门狗**严禁**发生无意义的循环切号；
- **自动降级**：看门狗自动计算池中“最早恢复的账号时间”，计算出所需等待时间；
- **转入方案 2 冷却死等**：任务状态标记为 `[COOLING]`，看板直观显示倒计时与“所有账号均耗尽，等待最早账号刷新”；
- 刷新时间一到，自动切换到恢复的账号并拉起 Worker 恢复工作。

### 5. 随时无上限添加新账号
如果用户后续觉得现有账号不够用，随时可以扩容，**无需重启任何看门狗或服务**：
```bash
# 1. 登录新账号
aga login <新账号名称>

# 2. 浏览器完成授权后，保存凭证
aga capture --verify
```
看门狗在下一次检查或切号时会自动通过 `aga list` 发现新账号并自动纳入调度池，即配即用！

---

## 六、 核心功能三：无人值守智能自动解卡（Auto-Unblock Engine）

当 Worker 刚拉起或进入全新工作区时，各大 AI CLI（Antigravity、Claude Code、Codex、Pi、Grok、Hermes 等）常会弹出交互式工作区信任或权限确认（如 `Do you trust the contents of this project?`、`Quick safety check: Do you trust... [y/n]`、`Allow tool execution?`）。若无人值守，Worker 将停在确认界面处于 `blocked` 状态，导致主控投递任务死锁。

看门狗内置了**多 CLI 智能自动解卡引擎**（默认开启，零人工干预）：
1. **自动抓取终端**：当 Worker 刚启动或进入 `blocked` 时，自动调用 Herdr 原生快照抓取终端输出。
2. **多 CLI 规则自适应匹配**：
   - **Antigravity / Gemini**：单选高亮菜单自动发送 `enter`；
   - **Claude Code / Codex / Pi / Grok**：中英文 `[y/n]` 确认自动发送 `y` + `enter`；
   - **SSH / Git 连接**：主机可信度 `(yes/no)` 自动发送 `yes` + `enter`；
   - **回车继续提示**：`Press Enter to continue` 自动发送 `enter`。
3. **秒级解开互锁**：自动注入按键后，Worker 状态瞬间恢复为 `idle`，主控 prompt 畅通投递。
4. **防死锁保护**：同一任务最大重试 5 次（可由 `--max-unblocks` 配置），若为复杂未知异常则安全降级并唤醒监工。

---

## 七、 命令行参数详解与配置速查

| 参数 | 缩写 | 默认值 | 说明 |
| :--- | :---: | :---: | :--- |
| `--coordinator` | `-c` | *(必填)* | 监工 Agent 的名称或 Pane ID（如 `coordinator` 或 `wJ:p4`） |
| `--worker` | `-w` | *(必填)* | 被监控的 Worker Agent 名称或 ID（如 `agy1`） |
| `--group` | `-g` | 自动推断 | 所属分组/Session/项目（未填则自动从工作区或 Herdr 目录推断，用于日志隔离与任务归类） |
| `--mode` | 无 | `auto` | 完成判定模式：`git`、`status`、`flag` 或 `auto`（根据参数自动推断） |
| `--worktree` | 无 | 无 | Worker 所在的 Git Worktree 目录（支持 Windows 与 WSL 路径） |
| `--base-commit` | 无 | 自动获取 | 任务开始前的 Commit Hash，HEAD 移动且产生新提交时判定完成 |
| `--daemon` | `-d` | `false` | **强烈推荐**：在后台以孤儿进程运行并立即退出前台 |
| `--interval` | 无 | `30` | 状态检测轮询间隔（秒） |
| `--timeout` | 无 | `7200` | 最大超时秒数（默认 2 小时；**传 `0` 表示无限超时**，适合挂机） |
| `--probe-interval` | 无 | `1800` | 针对中转限流/额度耗尽的 Sub2API 极简心跳探针周期（秒，默认 30 分钟） |
| `--no-probe` | 无 | `false` | 禁用针对 Codex Sub2API 的自动心跳探针功能 |
| `--log-file` | 无 | 自动隔离 | 自定义日志路径（默认自动隔离至 `~/.ai-cli/logs/watches/<group>/<worker>.log`） |
| `--message` | `-m` | 预设模板 | 任务正常完成时的通知内容，支持动态插值变量 |
| `--blocked-message`| 无 | 预设模板 | Worker 进入无法自动解卡的异常卡住时的报警通知内容 |
| `--no-auto-unblock` | 无 | `false` | 禁用自动解卡功能（默认开启） |
| `--max-unblocks` | 无 | `5` | 同一任务最大自动解卡尝试次数，超出后转入人工告警 |
| `--no-auto-rotate` | 无 | `false` | 禁用 Agy 账号池自动轮换与限流自愈功能 |
| `--agy-account-pool`| 无 | 自动发现 | 自定义 Agy 账号池列表（逗号分隔，如 `b,c,da`，默认自动由 `aga list` 发现） |
| `--force` | 否 | `false` | 强制覆盖已有同名 Worker 的活跃看门狗进程 |

### 动态插值变量（可用在 `--message` 中）
- `{worker}`：Worker Agent 名称
- `{coordinator}`：Coordinator Agent 名称
- `{head}`：最新提交的 Commit Hash（前 8 位）
- `{commit_msg}`：最新提交的 Commit 说明
- `{elapsed}`：总耗时（如 `25分10秒`）
- `{group}`：任务所属分组/项目

---

## 八、 快速使用与实战工作流示例

### 场景 1：标准代码开发委派（Git 交付模式）
主控委派任务给 `agy1` 进行编码，要求必须提交新代码且工作区干净后才唤醒主控：

#### 在 Windows PowerShell 中：
```powershell
herdr-watch `
  --coordinator "coordinator" `
  --worker "agy1" `
  --worktree "D:\ai-coding\stm-rd-platform-agy1" `
  --daemon
```

#### 在 WSL (Bash) 中：
```bash
herdr-watch \
  --coordinator "wJ:p4" \
  --worker "agy1" \
  --worktree "/mnt/d/ai-coding/stm-rd-platform-agy1" \
  --daemon
```
> **重要**：加上 `--daemon` 后命令会**瞬间返回**，主控无需等待，**立即结束当前对话回答**，进入 0 Token 静默挂起。

---

### 场景 2：非代码类任务（分析/评审/测试/状态模式）
只需监听 Worker 跑完后变回 `idle` 或 `done` 状态：
```bash
herdr-watch --coordinator "main" --worker "reviewer" --mode status --daemon
```

---

### 场景 3：遇到 10 小时限流死等与随时取消
1. Worker 触发限流后，看门狗自动进入冷却模式；
2. 随时运行看板查看剩余时间：
   ```bash
   herdr-watch ps
   ```
3. 若用户不想等了，直接执行终止与清理：
   ```bash
   herdr-watch stop agy1
   herdr-watch clean
   ```

---

### 场景 4：Agy Worker 额度耗尽自动切号实战
假设当前使用账号 `b`，任务中途额度耗尽：
1. 看门狗自动捕获配额超限异常；
2. 看门狗执行 `herdr agent stop agy1`；
3. 执行 `aga use c` 切换到备用账号 `c`；
4. 读取会话 UUID，执行 `agy --conversation <UUID> -- --dangerously-skip-permissions` 重启；
5. Worker 在完全相同的会话上下文中继续编码，主控与人类全程无感知！

---

## 九、 在新电脑上的安装与配置步骤

在新电脑上部署这套工具只需 2 分钟，分为以下四步：

### 第 1 步：确保基础依赖
1. **Python 3.8+**：确保已安装并已加入系统 PATH（Windows 执行 `python --version`，WSL 执行 `python3 --version`）。
2. **Herdr CLI**：确保已安装 Herdr（Windows 默认在 `AppData\Local\Programs\Herdr\bin`）。
3. **Git**：确保 `git` 命令可用。
4. **AGA (可选)**：若需要 Agy 多账号轮换功能，确保已安装 `aga`。

### 第 2 步：放置核心文件
将工具文件复制到用户的主目录（以当前电脑架构为例）：
1. 核心 Python 脚本：
   - 放置于：`%USERPROFILE%\.ai-cli\tools\herdr_watch.py`
2. Windows 入口脚本：
   - 放置于：`%USERPROFILE%\.ai-cli\bin\herdr-watch.cmd`
3. WSL / Linux 入口脚本：
   - 放置于：`%USERPROFILE%\.ai-cli\bin\herdr-watch`

### 第 3 步：在 WSL 中建立快捷链接
打开 WSL 终端，执行以下命令建立软链接：
```bash
chmod +x /mnt/c/Users/$USER/.ai-cli/bin/herdr-watch
mkdir -p ~/.local/bin
ln -sf /mnt/c/Users/$USER/.ai-cli/bin/herdr-watch ~/.local/bin/herdr-watch
```

### 第 4 步：验证安装
- 打开 Windows PowerShell，输入：`herdr-watch --help`
- 打开 WSL 终端，输入：`herdr-watch --help`
均能正常输出使用帮助，且 `herdr-watch ps` 能正常显示看板即代表安装部署完成！

---

## 十、 常见问题与排查 (FAQ)

### 1. 为什么在恢复 Agy 会话时绝对不能使用 `-c`（`--continue`）？
因为在同一个项目代码仓库或多 Agent 协作时，`agy -c` 只会寻找“最新被修改的会话文件”。如果有多个 Worker 在跑，或者你在别的窗口也开过 Agy，`-c` 会直接把当前 Worker 导入到别的会话中，造成严重的会话错乱和代码覆盖。看门狗通过提取会话专属的 `$conversationId`，使用 `agy --conversation <UUID>` 恢复，具有 100% 确定性和安全性。

### 2. 冷却模式下看门狗会消耗 Token 吗？
**完全不消耗任何 Token**。进入 `[COOLING]` 状态后，看门狗会关闭对 Worker 的一切 Prompt 推送，纯粹在操作系统后台以低功耗定时器方式沉睡，只有在本地系统时间到达解封时刻后才会触发唤醒。

### 3. 主控所在的终端会话关闭了怎么办？
可以使用看门狗的接管机制：在新主控终端中运行 `herdr-watch takeover <worker> -c <新主控名称>`，后台看门狗会自动把最终通知的目标改绑为新主控，避免任务交付物无人认领。

### 4. 日志保存在哪里？如何排查异常？
看门狗实行**按分组隔离的独立日志存储**：
- Windows: `C:\Users\<username>\.ai-cli\logs\watches\<group>\<worker>.log`
- WSL: `/home/ubuntu/.ai-cli/logs/watches/<group>/<worker>.log`
随时可以通过 `herdr-watch logs <worker> -f` 跟踪实时判定细节。
