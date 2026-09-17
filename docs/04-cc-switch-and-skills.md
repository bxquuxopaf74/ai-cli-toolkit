# 04 - cc-switch 双端纳管与 Gemini/Agy 技能发现原理

## 1. 统一技能中心与所有权原则

在没有统一治理之前，每个 AI CLI 都有自己分散的技能目录（如 `~/.codex/skills`、`~/.claude/skills`、`~/.gemini/skills`），容易导致：
- 技能代码重复，修改 A 处忘了改 B 处；
- Windows 与 WSL 双端配置割裂；
- 各 CLI 技能元数据（YAML Frontmatter）格式不一致。

### 统一治理方案：cc-switch 集中式纳管
所有跨 CLI 可复用的通用技能统一收拢在：
```text
C:\Users\20636\.cc-switch\skills\
```
每个技能作为一个标准目录存放（包含 `SKILL.md` 与必要脚本）。

---

## 2. 软链接分发与双端共享

通过软链接（Directory Symbolic Links），`cc-switch` 将中央技能按需求映射到各个 CLI 的原生加载路径下：

```mermaid
graph TD
    CS["中央仓库: .cc-switch/skills"] -->|Symlink| CX["~/.codex/skills"]
    CS -->|Symlink| CC["~/.claude/skills"]
    CS -->|Symlink| GM["~/.gemini/skills"]
    CS -->|Symlink| HM["~/.hermes/skills"]
    CS -->|Symlink| GK["~/.grok/skills"]
    CS -->|Symlink| CB["~/.codebuddy/skills"]
    
    GM -.->|发现与共享| AGY["Google Antigravity (Agy)"]
    
    subgraph "WSL 跨端映射"
        W_GM["/home/ubuntu/.gemini"] -->|Symlink| GM
        W_CX["/home/ubuntu/.codex/skills"] -->|Symlink| CX
        W_CC["/home/ubuntu/.claude"] -->|Symlink| CC
        W_CB["/home/ubuntu/.codebuddy"] -->|Symlink| CB
    end
```

### 关键映射关系说明：
1. **WSL 端完全共享**：
   * WSL 内部并不独立维护一套技能文件，而是将 `/home/ubuntu/.gemini`、`/home/ubuntu/.claude` 等直接软链接至 Windows 宿主。
   * 因此，只要在 Windows 端通过 `cc-switch` 启用了某个技能，**WSL 中的所有 Agent 瞬间同步可用**。
2. **Gemini 与 Agy 的协同**：
   * Google Antigravity CLI（Agy）原生设计上会自动探测其配置根目录及其父级上的 `~/.gemini/skills`；
   * 因此，将技能注入到 `~/.gemini/skills`，即可同时为 Google Gemini CLI 和 Antigravity Agy 提供完备的技能支持；
   * 通过多账号工具 `aga`，可以轻松在不同项目和不同身份间无感切换。

---

## 3. 技能添加与维护标准化流程

当需要编写或修改一个多端通用技能时，遵循以下标准流水线：

1. **确定存放位置**：
   * 必须在 `C:\Users\20636\.cc-switch\skills\<skill-name>` 下创建或修改；
   * 禁止直接去改软链接目标目录。
2. **编写标准化 Frontmatter**：
   ```markdown
   ---
   name: my-new-skill
   description: 简明扼要描述该技能适用的场景及触发条件
   ---
   # 技能说明正文...
   ```
3. **同步元数据与建立软链接**：
   在 PowerShell 中运行 cc-switch 工具：
   ```powershell
   python C:\Users\20636\.cc-switch\tools\sync_skill_metadata.py
   python C:\Users\20636\.cc-switch\tools\verify_skill_layout.py
   ```
4. **验证与生效**：
   重启对应 CLI 终端，执行相应技能触发词即可开始使用。
