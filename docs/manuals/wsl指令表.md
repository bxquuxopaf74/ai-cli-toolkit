# WSL 日常使用速查手册 (CheatSheet)

> 适用环境：Windows 11 + WSL 2 (Ubuntu)  
> 路径互通与快速跳转详见 → [WSL-Windows路径互通与快速跳转手册(cdw-wcp).md](./WSL-Windows路径互通与快速跳转手册(cdw-wcp).md)

---

## 零、 日常最常用操作速查（必读）

| 高频操作 | 命令 / 方法 | 说明 |
| :--- | :--- | :--- |
| **进入 WSL** | `wsl` 或 `ubuntu` | 从 PowerShell/CMD 进入默认发行版。 |
| **WSL 跳 Windows 目录** | **`cdw`**（无参=读剪贴板直达） | 复制 Windows 路径后直接 `cdw` 回车即达，免引号、容错反斜杠。 |
| **路径格式转换** | **`wcp`**（无参=转剪贴板路径） | Windows 路径 → WSL POSIX 路径输出。 |
| **常用目录秒跳** | `cdj` / `cds` / `cdd` / `cdc` | Java 项目 / STM 规范库 / D 盘 / Windows 用户目录。 |
| **用资源管理器打开当前目录** | **`open .`** | 调起 Windows Explorer。 |
| **在 Windows 终端中粘贴** | **`Ctrl + Shift + V`** 或鼠标右键 | Windows Terminal 的粘贴快捷键（`Ctrl+V` 在 WSL 中是字面字符）。 |
| **输入多行/换行** | **`\` + Enter** 续行，或引号内直接换行 | 长命令分行书写。 |
| **访问 Windows 剪贴板** | `powershell.exe -NoProfile -Command Get-Clipboard` | `wcp`/`cdw` 内部已封装。 |
| **退出 WSL** | `exit` 或 `Ctrl + D` | 返回 Windows 终端。 |
| **中断命令** | `Ctrl + C` | 终止前台进程。 |

---

## 一、 Windows ↔ WSL 互操作命令

| 方向 | 命令 | 示例 | 说明 |
| :--- | :--- | :--- | :--- |
| WSL → Windows 程序 | 直接调用 `.exe` | `explorer.exe .`、`code .`、`notepad.exe file.txt` | Windows 可执行文件在 WSL 中直接可用。 |
| WSL → Windows 路径 | `wslpath` | `wslpath -w /home/ubuntu/a.txt` → `\\wsl$\Ubuntu\home\ubuntu\a.txt` | 路径互转底层工具（`wcp` 已封装增强）。 |
| Windows → WSL 命令 | `wsl <命令>` | `wsl ls -la` | 在 PowerShell 中执行单条 WSL 命令。 |
| Windows → WSL 文件 | `\\wsl$\Ubuntu\...` | 资源管理器地址栏直接输入 | 从 Windows 访问 WSL 文件系统。 |
| 环境变量传递 | `WSLENV` | 已在 `shortcuts.bash` 配置代理变量透传 | 让 `agy.exe` 等 Windows 程序继承 WSL 代理设置。 |

---

## 二、 常用维护命令

| 命令 | 作用 |
| :--- | :--- |
| `wsl --list --verbose`（`wsl -l -v`） | 查看所有发行版及运行状态。 |
| `wsl --shutdown` | 完全关闭 WSL（释放内存，修复异常状态首选）。 |
| `wsl --update` | 更新 WSL 内核。 |
| `wsl --terminate Ubuntu` | 仅关闭指定发行版。 |
| `wsl --export Ubuntu D:\backup\ubuntu.tar` | 导出整个发行版备份。 |
| `wsl --import Ubuntu D:\wsl D:\backup\ubuntu.tar` | 从备份导入恢复。 |
| `df -h` | 查看 WSL 磁盘占用。 |

---

## 三、 常见问题速查

| 问题 | 解决方案 |
| :--- | :--- |
| **WSL 变得很卡/内存占用高** | `wsl --shutdown` 后重开；或在 `.wslconfig` 中限制内存：`[wsl2]` 下 `memory=8GB`。 |
| **访问 /mnt/c 很慢** | 跨 9p 文件系统天然慢，大文件操作请移入 WSL 原生 ext4 路径（如 `~/`）。Hermes 数据库即因此保留在 WSL 本地。 |
| **Windows 路径粘贴后反斜杠丢失** | 直接用 `cdw`（无参数），它自动读取剪贴板原始内容并容错还原。 |
| **WSL 里代理不生效** | `shortcuts.bash` 已配置 `7897` 端口代理；确认 Windows 端代理软件已开启"允许局域网连接"。 |
| **.exe 无法执行** | 检查 `/etc/wsl.conf` 中 `[interop]` 的 `enabled=true`。 |
| **中文乱码** | 确认终端使用 UTF-8（`chcp 65001`，`shortcuts.ps1` 已配置）。 |

---

## 四、 快捷别名速查（WSL 端）

| 别名 | 作用 |
| :--- | :--- |
| `cdw` | 智能 Windows 路径直达（剪贴板/参数/容错还原） |
| `wcp` | Windows 路径 → WSL POSIX 转换 |
| `cdj` / `cds` / `cdd` / `cdc` | 常用目录秒跳 |
| `open` | `explorer.exe` 打开目录 |
| `cx`/`cxf`/`cxw`/`cxm`/`cxd`/`cxl` | Codex 系列（见 codex指令表） |
| `cmy` / `hm`/`hmy` / `gk`/`gky` / `piy` | 各 AI CLI 快捷入口（见各自指令表） |
| `asw` / `gsw` | Agy 账号切换 |
| `hsync` | Herdr Pane 名称同步 |
| `up-ai` / `up-all` | 一键升级全部 AI CLI |
