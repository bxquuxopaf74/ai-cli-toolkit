# Herdr Pane 名称同步使用手册

更新时间：2026-09-08

## 一、用途

在 Herdr 中通过 `Rename pane` 设置 pane 标签后，运行同步命令可把可见标签同步为对应的 live agent 名称，随后可以直接按名称向 Agent 分发任务：

```bash
herdr agent prompt cxd-stm "检查当前任务状态"
```

## 二、PowerShell 使用

```powershell
hsync --dry-run          # 只预览，不修改 Agent 名称
hsync                    # 执行同步
herdr-sync-names         # 与 hsync 等价
```

PowerShell 命令连接当前 Windows Herdr server。

## 三、WSL 使用

```bash
hsync --dry-run
hsync
herdr-sync-names
```

WSL 入口通过 Windows Python 调用同一同步脚本并连接 Windows Herdr server，不会误连 WSL 中未启动的独立 server。因此 PowerShell 与 WSL 看到的是同一组 pane。

## 四、标签规则

- 必须以小写字母开头。
- 只能包含小写字母、数字、下划线和连字符。
- 长度为 1-32 个字符。
- 所有可见 pane 标签必须唯一。
- 没有 live agent、没有标签、标签非法或标签重复的 pane 会被跳过，不会自动猜测替代名称。

推荐示例：

```text
cxd-stm
claude-test
agy1
backend_1
```

## 五、输出说明

```text
PLAN  预览将要修改的名称
DONE  已完成同步
OK    当前名称已经一致
SKIP  因无标签、无 Agent、非法或重复而跳过
FAIL  Herdr 调用失败
```

## 六、故障处理

### 提示 `server_not_running`

先启动或附加 Windows Herdr 会话，再运行 `hsync`。WSL 端必须使用迁移脚本安装的桥接入口，不能直接用 Linux Herdr CLI 查询 Windows server。

### PowerShell 可以使用但 WSL 找不到 `hsync`

确认 `~/.local/bin` 已加入 WSL `PATH`，并检查：

```bash
command -v hsync
command -v herdr-sync-names
```

### Pane 有标签但显示 `no live agent`

在 WSL 中检查 Herdr 集成：

```bash
herdr integration status
```

新机恢复脚本会重建 `claude`、`codex` 和 `antigravity-cli` 集成。若后续被 CLI 更新覆盖，可重新执行：

```bash
herdr integration install claude
herdr integration install codex
herdr integration install antigravity-cli
```

## 七、迁移说明

新电脑迁移包会恢复 Windows/WSL 两端 Herdr 二进制、无敏感信息的 UI 配置、`hsync`/`herdr-sync-names` 入口和本手册。Herdr 的 `session.json`、socket、日志和运行会话不会迁移。
