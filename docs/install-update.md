# 安装与更新教程

这次统一管理功能位于两个仓库的 `develop` 分支。首次使用建议将两个仓库克隆到同一目录。需要 Git、Node.js 20+，以及对应 Git 仓库的 SSH 访问权限。CLI 本体和账号登录由各 CLI 自己管理，本教程只部署快捷命令、管理器和已安装 CLI 的增强配置。

```bash
git clone -b develop git@codeup.aliyun.com:667d24b4375bb2acf8b3123c/utils/ai-cli-toolkit.git
git clone -b develop git@codeup.aliyun.com:667d24b4375bb2acf8b3123c/utils/ai-cli-enhancer.git
```

## Linux / WSL 首次安装

```bash
cd ai-cli-toolkit
bash scripts/install.sh --shortcuts-only --dry-run
bash scripts/install.sh --shortcuts-only
source ~/.bash_aliases
cd ../ai-cli-enhancer
node src/installer.mjs install --cli core --dry-run
node src/installer.mjs install --cli core
ai-cli status
ai-cli doctor
```

安装器自动区分原生 Linux 与 WSL。原生 Linux 默认关闭通知，无需桌面服务；WSL 沿用 Windows/终端通知。`core` 包含 Agy、CodeBuddy、Claude、Codex、Gemini、Pi、Copilot；没有安装的 CLI 会跳过，不会替你安装或升级 CLI 本体。Pi 增强通过其原生包管理安装。

## Windows PowerShell 首次安装

```powershell
cd ai-cli-toolkit
.\scripts\install.ps1 -PowerShellOnly
cd ..\ai-cli-enhancer
node .\src\installer.mjs install --cli core --target windows --dry-run
node .\src\installer.mjs install --cli core --target windows
```

新开 PowerShell，然后执行 `ai-cli status`、`ai-cli doctor`。Windows 与 WSL 分别安装各自的入口，不要把原生 Linux 路径填进 Windows 设置。Windows/WSL 尚需在对应机器验收，Linux 的实测结果不能替代两端测试。

## 已安装机器更新本工具

先在两个仓库运行 `git status --short`。源码有个人修改时先保存修改；不要用 `reset --hard` 覆盖。首次从旧 `main` / `master` 切换时，下面的 `git switch develop` 会跟踪刚获取的 `origin/develop`；已有本地 `develop` 则直接切换。

Linux / WSL：

```bash
cd ai-cli-toolkit
git fetch origin
git switch develop
git pull --ff-only origin develop
bash scripts/install.sh --shortcuts-only
source ~/.bash_aliases
cd ../ai-cli-enhancer
git fetch origin
git switch develop
git pull --ff-only origin develop
node src/installer.mjs upgrade --dry-run
node src/installer.mjs upgrade
ai-cli doctor
```

Windows PowerShell：

```powershell
cd ai-cli-toolkit
git fetch origin
git switch develop
git pull --ff-only origin develop
.\scripts\install.ps1 -PowerShellOnly
cd ..\ai-cli-enhancer
git fetch origin
git switch develop
git pull --ff-only origin develop
node .\src\installer.mjs upgrade --target windows --dry-run
node .\src\installer.mjs upgrade --target windows
```

更新源码后必须再次部署。只执行 `git pull` 不会更新用户目录里的程序；已安装的 `ai-cli enhance upgrade` 也不会自动拉取 Git。旧机器新增 Copilot 等尚未登记的增强时，再执行 `node src/installer.mjs install --cli copilot`。其他 CLI 仍按原有启用/禁用状态保留。新开对应 CLI 会话后观察状态栏。

## 日常使用

| 命令 | 用途 |
| --- | --- |
| `ai-cli status` | 离线总览：版本、实际入口、安装来源、增强和个人设置 |
| `ai-cli doctor` | 路径遮蔽、配置冲突、运行时文件完整性 |
| `ai-cli check copilot` | 只读查询稳定渠道版本 |
| `ai-cli update all --dry-run` | 预览 CLI 本体升级，查看来源与跳过项 |
| `ai-cli update copilot` | 明确升级选定 CLI 本体 |
| `ai-cli enhance status` | 查看增强器详细状态 |
| `cpl` / `cpy` | 启动 Copilot / 使用 `--allow-all` 启动 |

`cp` 保留系统复制用途。Grok 限定 1.x 稳定渠道；Coze 只识别，不升级。Kimi 可以保留，未使用时不会发起模型请求。CLI 本体升级后建议先运行 `ai-cli doctor`，再打开 CLI 检查状态栏与菜单；版本偏离适配基线时会显示提醒。

## 个人设置、备份与回退

安装器会保留旧快捷脚本，并将发生变化的文件备份到 `~/.ai-cli/backups/`。个人快捷配置写入 `~/.ai-cli/shell/shortcuts.local.bash` 或 `.ps1`，避免直接编辑托管文件。增强器升级前应自行备份相关 CLI 设置和安装状态；备份可能含凭证，不能上传仓库或共享。

`doctor` 发现差异时先确认原因。若某个键确实是自己的选择，可以登记当前值，例如：

```bash
ai-cli enhance accept-config --cli claude --key statusLine --dry-run
ai-cli enhance accept-config --cli claude --key statusLine
```

登记仅更新增强器状态，升级和卸载保留该键，后续再次变化仍会提示。不要把未排查的 hook、MCP 或认证错误全部忽略。`doctor` 检查的是管理器配置健康，不等同于账号额度和所有 MCP 服务均可用。

暂时停用增强：`ai-cli enhance disable --cli copilot`；恢复：`ai-cli enhance enable --cli copilot`。完全卸载增强：`ai-cli enhance uninstall --all --purge`，仅清理仍归工具所有的文件，保留个人修改。快捷命令卸载：Linux / WSL 运行 `bash modules/wsl/uninstall-wsl.sh`，Windows 运行 `.\modules\powershell\uninstall-ps.ps1`。这些命令不删除 CLI 本体和账号。
