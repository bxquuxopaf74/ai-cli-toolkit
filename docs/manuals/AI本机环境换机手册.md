# AI 本机环境换机与更新手册

更新时间：2026-09-12

---

## 一、 旧电脑导出

在旧电脑（本机）上打开 PowerShell：

```powershell
cd $HOME\cc-switch-migration-kit
.\Export-LocalAiEnvironment.ps1
```

把生成的 `output\ai-local-environment-YYYYMMDD-HHMMSS.zip` 复制到新电脑并解压。

---

## 二、 新电脑一键恢复 / 增量更新

在新电脑上打开 PowerShell（管理员或普通窗口）：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\Bootstrap-NewMachine.ps1
```

### 针对之前已执行过旧版安装脚本的新电脑：
本套件具备**全流程幂等性**：
- **基础软件**：已安装的 Git, Python, Volta, uv 自动识别跳过；
- **Volta / uv 工具**：仅对缺失或更新的包进行增量安装（包含 Grok, Pi, Gemini, Kimi, Hermes 等）；
- **配置与文件**：若目标文件 SHA-256 或内容一致，自动提示 `Already current` 并跳过，不创建多余备份；
- **WSL 软链接**：已存在的正确软链接直接保留；
- **CC Switch 步骤**：若新电脑上已经登录并同步过 CC Switch，脚本提示时直接按 Enter 即可继续。

---

## 三、 自动恢复与配置内容

1. **全套使用手册**：
   - 完整恢复 `Documents\命令使用手册\`（包含 18 本核心手册与 Obsidian 知识库索引，路径已根据新电脑自动重定位）。
2. **终端与快捷命令**：
   - PowerShell Profiles、`.ai-cli\shell\`、`.ai-cli\bin\`、`.ai-cli\tools\`、`.ai-cli\lib\`；
   - 注入 Windows 用户 PATH（`.ai-cli\bin`, `.local\bin`, `agy\bin`）；
   - WSL `~/.bash_aliases` 桥接与路径互通（`cdw`, `wcp`）。
3. **跨平台独立与自定义工具**：
   - **`herdr-watch`**：跨平台零 Token 守护看门狗（含自动解卡、限流挂起冷却、Agy 账号池自愈轮换）；
   - **`aga`**：Agy 多账号管理器（Windows + WSL 桥接）；
   - **`hsync`**：Herdr Pane 标签同步工具；
   - **`herdr`**：Windows 二进制、WSL Linux 原生二进制及 UI 布局配置；
   - **`agy`**：Windows 本地可执行体；
   - **`ai-manage`**：CC Switch 统一管理命令。
4. **AI CLI 本机偏好与双端软链接架构**：
   - **Codex**：安全偏好、规则库、团队配置、WSL 软链接（本地 SQLite 锁保护）；
   - **Claude Code**：安全偏好、团队配置、work-log、自定义命令与 hooks；
   - **Gemini / Agy**：审批模式、受信任目录、本地策略；
   - **Grok**：免审批偏好（`permission_mode = "bypassPermissions"`），WSL 软链接；
   - **Pi**：项目信任偏好（`defaultProjectTrust: "always"`）、Herdr 状态同步扩展，WSL 软链接；
   - **Hermes**：两端共享人设（`SOUL.md`）、长期记忆与画像（`memories`）、技能与插件库，WSL 软链接（`state.db` 与 `kanban.db` 保护在 WSL 本地 ext4）。

---

## 四、 明确不迁移内容（安全隔离）

- CC Switch 数据库、Provider 账号、API Key、Token、OAuth、MCP 密钥（由 CC Switch 云同步恢复）。
- 各 CLI 聊天会话、历史日志、缓存与遥测。
- Agy OAuth 凭据、多账号具体槽位凭证（由 `aga` 在新电脑重新录入）。
- Herdr live sessions、sockets。
- PowerShell 历史命令。

---

## 五、 换机 / 更新后快速验收

### 1. Windows (PowerShell)
```powershell
codex --version
claude --version
agy --version
herdr --version
herdr-watch ps
pi --version
grok --version
kimi --version
aga status
hsync --dry-run
```

### 2. WSL (Bash)
```bash
codex --version
claude --version
hermes --version
pi --list-models
grok --version
kimi --version
herdr-watch ps
aga status
hsync --dry-run
```

> **提示**：因为账号凭证不迁移，初次运行 `aga status` 显示无账号是正常现象。依次重新登录各账号并执行 `aga capture --verify` 即可重新建立本地槽位。

---

## 六、 回退机制

若恢复过程中有任何文件被修改，旧版本均已被安全备份：
- **Windows 旧文件备份根目录**：
  ```text
  %USERPROFILE%\.ai-local-migration-backups\时间戳
  ```
- **WSL 旧文件备份根目录**：
  ```text
  ~/.ai-local-migration-backups/时间戳
  ```
