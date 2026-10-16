# CLI 统一管理

需要 Node.js 20+，不依赖额外 npm 包。Windows 使用 `scripts/install.ps1 -PowerShellOnly`，Linux/WSL 使用：

```bash
bash scripts/install.sh --shortcuts-only --dry-run
bash scripts/install.sh --shortcuts-only
source ~/.bash_aliases
```

工具部署到 `~/.ai-cli/{bin,tools,shell}`。安装前备份发生变化的文件，备份目录为 `~/.ai-cli/backups/`，仅当前用户可访问。首次纳管的旧快捷脚本保存在 `shell/shortcuts.legacy.bash`（Windows 为 `.ps1`）并先加载，新的统一管理层最后加载。个性设置放在 `shell/shortcuts.local.bash` / `.ps1`，它最后加载，不被安装覆盖。后续若直接编辑托管文件，安装器报告冲突并保留文件。

| 命令 | 用途 |
| --- | --- |
| `ai-cli status` / `cli-status` | 离线查看实际版本、入口、来源、托管版本、增强状态 |
| `ai-cli doctor` / `cli-doctor` | 检查路径遮蔽、增强冲突、运行时、通知后端 |
| `ai-cli check [name]` | 只读查询 npm/PyPI 稳定渠道；其他安装源显示未知 |
| `ai-cli update <name或all> --dry-run` | 预览更新命令 |
| `ai-cli update <name或all>` | 按来源更新并汇总结果，失败返回非零 |
| `ai-cli enhance status` | 转交已安装的增强器管理入口 |
| `ai-cli enhance accept-config --cli claude --key statusLine` | 明确接受当前个人设置，保留该项并继续检查后续变化 |

查询和更新报告支持 `--json`。JSON 更新模式下子进程输出送到 stderr。`NO_COLOR=1` 可用于其他终端显示组件；管理器默认使用纯文本。

`up-*` / `up-ai` / `up-all` 继续可用，核心 CLI 更新统一交给管理器，包含 Gemini 和 Copilot。缺失工具默认跳过，不借升级安装新 CLI。不支持的来源明确列出；指定单个不支持的工具返回失败。Coze 仅识别，不安装或升级。Grok 保持 1.x 稳定渠道。旧 Kimi 只提示迁移，不自动迁移数据。

`cp` 恢复复制用途，`cpl` 不额外追加 Copilot 权限参数，`cpy` 显式使用 `--allow-all`。本机外部 wrapper 仍可能附加原有策略，管理器不会修改它们。

原生 Linux 默认停用通知，`doctor` 显示 `disabled: headless Linux`，无需桌面服务。已确认的个人配置在总览单独列出，不作为冲突；未经确认或再次变化的配置仍会报警。

若本机原有 Playwright 更新会同步 Chromium，安装器会保留 `AI_CLI_PLAYWRIGHT_BROWSERS=chromium` 在本地覆盖文件中。管理器升级 Playwright 后按此设置同步浏览器。

回退时，从备份恢复变化的文件并重新加载 shell；不要直接覆盖安装后又手工修改的文件。卸载快捷入口只删除工具自己标记的 loader，保留本地脚本、备份和 CLI 本体。

开发验证：`node --test tests/*.test.mjs`、`python3 tests/test_syntax_and_aliases.py`、`python3 tests/test_dual_env_links.py`、`git diff --check`。Windows/WSL 需要分别实机验收，Linux 测试不能替代两端验收。
