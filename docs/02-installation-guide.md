# 02 - 模块化安装、自选与卸载手册

## 1. 快速上手

### 1.1 Windows PowerShell 端安装

在 Windows 终端中（推荐以管理员或普通开发用户打开 PowerShell）：

```powershell
# 1. 进入项目根目录
cd D:\ai-coding\ai-cli-toolkit

# 2. 交互式自选安装 (推荐)
.\scripts\install.ps1
```

执行后将弹出交互式自选菜单：
```text
请选择需要执行的安装或配置操作 (可按需自由自选):

  [1] 全量安装 (Full Setup，包含下述所有配置，推荐)
  [2] 仅配置 Windows PowerShell 快捷命令与 Profile
  [3] 仅配置 WSL Ubuntu 快捷命令与 .bash_aliases
  [4] 检查并安装 AI CLI 工具集 (Volta/uv/Node)
  [5] 配置 cc-switch 双端技能同步与 Gemini/Agy 桥接
  [6] 仅执行双端环境健康检查 (Health Check)
  [0] 退出安装
```

#### 命令行无感静默安装：
```powershell
# 全量一键安装
.\scripts\install.ps1 -All

# 仅配置 PowerShell
.\scripts\install.ps1 -PowerShellOnly

# 仅配置 WSL 环境
.\scripts\install.ps1 -WslOnly

# 仅检测双端健康度
.\scripts\install.ps1 -VerifyOnly
```

---

### 1.2 WSL Ubuntu Linux 端安装

在 WSL 终端中执行：

```bash
cd /mnt/d/ai-coding/ai-cli-toolkit

# 交互式安装
./scripts/install.sh

# 全量静默安装
./scripts/install.sh --all

# 仅安装快捷命令
./scripts/install.sh --shortcuts-only
```

---

## 2. 卸载与纯净还原

如果需要还原系统配置或迁移机器，可运行卸载脚本：

### Windows 端卸载
```powershell
# 全量清理并还原 Profile
.\scripts\uninstall.ps1 -All

# 仅清理 PowerShell Profile 挂载
.\scripts\uninstall.ps1 -PowerShellOnly
```

### WSL 端卸载
```bash
./scripts/uninstall.sh
```

---

## 3. 安装项详细说明

| 安装模块 | 涉及系统路径 | 变更行为说明 |
| :--- | :--- | :--- |
| **PowerShell 模块** | `~/.ai-cli/shell/shortcuts.ps1`<br>`~/.ai-cli/bin`<br>`Documents/PowerShell/*_profile.ps1` | 自动备份原 Profile 为 `.bak-ai-cli`，追加 `. shortcuts.ps1`，注入用户级 PATH。 |
| **WSL Bash 模块** | `~/.bash_aliases`<br>`~/.bashrc` | 自动备份 `~/.bash_aliases.bak-ai-cli`，注入对挂载版 `shortcuts.bash` 的引用。 |
| **底座与 CLI 工具模块** | Volta (`~/.volta`, `Program Files/Volta`)<br>Node.js LTS (`node@22`)<br>uv (`~/.local/bin`), npm | **自动底座自愈与安装**：执行时自动检测 Volta、Node.js LTS (v22) 与 uv。若未安装则自动下载并安装，并刷新当前 PATH；随后通过 Volta 自动拉取或更新各 AI CLI。 |
| **cc-switch 模块** | `/home/ubuntu/.codebuddy`<br>`/home/ubuntu/.claude`<br>`/home/ubuntu/.gemini`<br>`/home/ubuntu/.codex/skills` | 建立指向 Windows 宿主对应配置目录的符号链接（Symlink），使技能实现全网一处编辑、到处生效。 |
