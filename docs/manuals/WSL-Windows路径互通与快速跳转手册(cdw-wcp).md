# WSL 与 Windows 路径互通及快速跳转使用手册

更新时间：2026-09-10  
维护文件：`C:\Users\20636\.ai-cli\shell\shortcuts.bash`（WSL 通过 `~/.bash_aliases` 自动加载）

---

## 一、解决的痛点

在日常使用 WSL (Linux) 配合 Windows 开发时，经常遇到以下问题：
1. **路径格式不同**：Windows 路径为 `D:\ai-coding\stm-knowledge`，WSL 期望 `/mnt/d/ai-coding/stm-knowledge`。
2. **反斜杠被吞（最常见报错）**：在 Linux Bash 中未加引号粘贴 `D:\a\b` 时，Bash 会把 `\` 当作转义符吞掉，变成 `D:ab`，导致任何原生工具报 `No such file or directory`。
3. **加引号麻烦**：每次粘贴都要手动输入双引号 `"` 非常低效且打断心流。
4. **剪贴板易冲刷**：复制路径后如果不小心复制了其他文本，普通的剪贴板脚本就会失效。

为了彻底解决这些问题，系统提供了内置命令 **`cdw`** 与 **`wcp`**，并配备了三层智能容错与还原机制。

---

## 二、命令速查表

| 命令 | 常见用法 | 是否需要引号 | 说明 |
| :--- | :--- | :---: | :--- |
| **`cdw`** | `cdw` | **不需要** | **【最推荐】**在 Windows 复制路径后，WSL 中直接敲 `cdw` 回车，免粘贴、免引号直达目录。 |
| **`cdw <路径>`** | `cdw D:\ai-coding\stm-knowledge` | **不需要** | 随手粘贴路径直接跳转；即便被 Bash 吞掉反斜杠，也会在 0.03 秒内从磁盘文件树还原。 |
| **`cdw <文件>`** | `cdw C:\Users\20636\Downloads\test.json` | **不需要** | 智能识别文件，自动进入其所在的**父级目录**并打印提示。 |
| **`wcp`** | `wcp` | **不需要** | 读取 Windows 剪贴板中的路径，输出对应的 WSL POSIX 路径（如 `/mnt/d/...`）。 |
| **`wcp <路径>`** | `ls -la $(wcp D:\ai-coding\stm-knowledge)` | **不需要** | 转换任意传入的 Windows 路径并输出，便于与其他 Linux 命令管道组合。 |

---

## 三、详细使用场景

### 1. 极致极简：只敲 `cdw` 回车（免粘贴）
* **操作**：
  1. 在 Windows 资源管理器或代码编辑器中复制路径（`Ctrl + C`）。
  2. 切换到 WSL 终端，直接输入：
     ```bash
     cdw
     ```
  3. 按回车，立即进入目标目录。
* **优势**：不仅无需双引号，连鼠标右键或 `Ctrl+Shift+V` 粘贴步骤都省去。

---

### 2. 直觉粘贴：不加引号直接粘贴
* **操作**：
  直接打 `cdw `，紧接着粘贴路径（即使包含反斜杠、空格，都不需要加双引号）：
  ```bash
  cdw D:\ai-coding\stm-knowledge
  ```
* **底层原理**：
  - 虽然 Bash 终端在命令执行前会把 `\` 吃掉（传入函数时变成 `D:ai-codingstm-knowledge`）；
  - `cdw` 内置了 **磁盘文件树贪心还原算法**：从对应盘符（`/mnt/d`）出发，在 0.03 秒内扫描本地目录结构，将缺失的反斜杠硬核还原，完成无缝跳转。
  - **剪贴板覆盖免疫**：即使你的 Windows 剪贴板在此期间被其他内容覆盖，该算法依然 100% 独立还原生效。

---

### 3. 复制了具体文件时的智能处理
很多时候我们复制的是某个具体配置文件的路径（例如 `C:\Users\20636\Downloads\.geminiantigravity-cli\hooks.json`）。
* **操作**：
  ```bash
  cdw C:\Users\20636\Downloads\.geminiantigravity-cli\hooks.json
  ```
* **效果**：
  `cdw` 自动识别目标是一个具体文件，直接切换到该文件所在目录：
  ```text
  提示: 目标是文件，已进入所在目录 -> /mnt/c/Users/20636/Downloads/.geminiantigravity-cli
  ```

---

### 4. `wcp` 配合其他 Linux 命令
`wcp` 专注于路径转换与纯文本输出，适合作为子命令使用：
```bash
# 查看剪贴板中 Windows 目录下的文件
ls -la $(wcp)

# 快速用 WSL 里的工具查看 Windows 文件内容
cat $(wcp 'C:\Users\20636\test.txt')
code $(wcp)
```

---

## 四、配置文件与维护

* **实现代码位置**：  
  `C:\Users\20636\.ai-cli\shell\shortcuts.bash`
* **WSL 自动加载链条**：  
  `~/.bashrc` -> `~/.bash_aliases` -> `/mnt/c/Users/20636/.ai-cli/shell/shortcuts.bash`
* **立即生效命令**：  
  若修改了脚本配置，在打开的 WSL 终端中执行一次重载即可：
  ```bash
  source ~/.bashrc
  ```
  新开的 WSL 终端窗口将自动加载。
