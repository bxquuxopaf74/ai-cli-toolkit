# Agy 多账号管理使用手册

## 一、当前状态

- Agy CLI：`1.1.27`
- 管理命令：`aga`
- 已保存账号：`c`
- 当前账号：`c`
- 待建立账号：`b`、`da`

`c` 已通过 `agy models` 验证。账号别名只是本机标签，`aga` 不读取邮箱或输出 Token；首次保存后应在 Agy 界面确认实际邮箱与别名一致。

## 二、工作原理与边界

Agy 1.1.27 不使用旧 Gemini CLI 的 `C:\Users\20636\.gemini\oauth_creds.json`，而是使用 **Windows Credential Manager**：

```text
活动凭据：gemini:antigravity
账号槽位：gemini:antigravity:account:<账号别名>
```

凭据不会导出为普通文件，也不会显示在终端。`aga` 只复制 Windows Credential Manager 内的凭据，并在 `C:\Users\20636\.gemini` 中维护两个不含 Token 的状态文件：

```text
.current_account
.account_login_pending.json
```

`aga` 不修改 CC Switch 管理的 MCP、Prompt、Skills、`.gemini\.env` 或 `.gemini\config\mcp_config.json`。

Windows 与 WSL Agy 最终使用同一个 Windows 凭据。一次切换会影响两端后续新开的 Agy 会话，因此只支持串行切换；切换或保存前必须退出所有 Windows/WSL Agy 会话。

## 三、日常命令

```powershell
aga                       # 等同于 aga list
aga list                  # 列出已保存账号，简写：aga ls
aga status                # 查看当前标记、活动凭据和待登录状态
aga use c                 # 切换到已保存账号 c
aga use c --verify        # 切换并通过模型列表验证凭据
aga verify                # 验证当前活动凭据
```

账号保存完成后，日常切换只需：

```powershell
aga use b
aga use c
aga use da
```

切换不会影响已经运行的 Agy 进程。若检测到活动会话，`aga` 会拒绝操作；退出会话后重试即可。

## 四、首次登录新账号

以登录 `da` 为例：

```powershell
aga login da
agy
```

`aga login da` 会先保存当前账号 `c`，再清除活动凭据，使新启动的 Agy 进入登录流程。根据 Agy 界面提示在浏览器完成 `da` 的授权；登录成功后退出 Agy，再运行：

```powershell
aga capture --verify
```

成功后会生成账号槽位 `gemini:antigravity:account:da`，并把 `da` 设为当前账号。

## 五、建立 b、c、da 三个账号

当前 `c` 已保存。下一步建立 `da`：

```powershell
aga login da
agy
# 登录成功并退出 Agy 后
aga capture --verify
```

原 `b` 登录态此前没有保存到 Windows Credential Manager 的账号槽位，需要重新授权一次：

```powershell
aga login b
agy
# 登录成功并退出 Agy 后
aga capture --verify
```

最后按需切回 `c`：

```powershell
aga use c --verify
```

## 六、登录中断与恢复

执行 `aga login <账号>` 后，如果不想继续登录，先退出 Agy，再运行：

```powershell
aga cancel
```

工具会恢复登录前的账号。若浏览器登录已经成功，应使用 `aga capture --verify`，不要使用 `aga cancel`。

其他管理命令：

```powershell
aga save <别名>           # 把当前已登录凭据直接保存为指定别名
aga archive <别名>        # 可恢复地归档非当前账号
```

`aga save` 只应在明确知道当前实际邮箱时使用。重复保存或覆盖槽位前，旧凭据会保留为 Credential Manager 内的历史项。

## 七、Windows 与 WSL 使用

Windows PowerShell：

```powershell
aga status
aga use c --verify
```

WSL Ubuntu：

```bash
aga status
aga use c --verify
```

两端看到的是同一组账号，不要在 Windows 和 WSL 中同时切换，也不要在任一端仍运行 Agy 时切换。

## 八、常见问题

### 提示缺少 `oauth_creds.json`

这是旧版 `aga` 按 Gemini CLI 文件凭据判断造成的错误。当前版本已改用 Windows Credential Manager，不再依赖该文件。

### 提示“检测到活跃 Agy 会话”

退出所有 Windows 和 WSL Agy 终端后重试。工具不会自动结束用户进程。

### `aga capture` 提示活动凭据尚未生成

浏览器授权尚未完成，或者 Agy 尚未写入凭据。重新启动 `agy` 完成登录并正常退出后再捕获；要放弃本次登录则运行 `aga cancel`。

### `aga verify` 成功，但不确定是不是目标邮箱

验证只证明凭据能访问 Agy 模型，不能可靠判断邮箱。打开 Agy 的账号信息确认邮箱；若别名对应错误，重新执行 `aga login <正确别名>` 和 `aga capture --verify`。

### 与 CC Switch 的关系

CC Switch 的 Gemini 通道继续为 Agy 镜像 MCP、Prompt 与 Skills；`aga` 只管理 Agy OAuth 登录凭据，两者互不覆盖。
