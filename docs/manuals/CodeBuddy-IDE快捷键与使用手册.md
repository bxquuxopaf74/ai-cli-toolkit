# CodeBuddy IDE 快捷键与智能功能全量速查手册 (CheatSheet)

> **适用客户端**：CodeBuddy IDE (基于 VS Code Code-OSS 深度定制的智能 AI 编辑器)  
> **快捷键基线**：100% 兼容 Visual Studio Code 官方原生快捷键规范  
> **系统环境**：Windows / macOS / Linux  
> **核心定位**：全局与文件极速检索、多光标高效编码、行内 AI 智能编辑、侧边栏 AI 对话与全工程 Agent 协作

---

## 一、 快速检索与文件导航（VS Code & CodeBuddy 共同通用）

CodeBuddy IDE 深度继承了 VS Code 的导航体系，在项目浏览、文件定位与符号搜索中保持完全一致的按键习惯：

| 功能操作 | Windows / Linux 快捷键 | macOS 快捷键 | 详细说明与高频技巧 |
| :--- | :--- | :--- | :--- |
| **快速打开文件** | <kbd>Ctrl</kbd> + <kbd>P</kbd> | <kbd>Cmd</kbd> + <kbd>P</kbd> | **文件名快速搜索**：输入文件名模糊匹配直接打开；支持 `文件名:行号`（如 `app.js:45`）直达指定行。 |
| **全局文本搜索与替换** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>F</kbd> | <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>F</kbd> | **跨文件全局搜索**：展开全局搜索侧边栏，支持正则、大小写匹配以及指定包含/排除的文件路径过滤（`files to include/exclude`）。 |
| **命令面板 (Command Palette)** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>P</kbd> 或 <kbd>F1</kbd> | <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>P</kbd> 或 <kbd>F1</kbd> | **IDE 全功能指令入口**：可执行编辑器所有菜单命令、配置设置、插件指令与 CodeBuddy 专属操作。 |
| **当前文件内查找** | <kbd>Ctrl</kbd> + <kbd>F</kbd> | <kbd>Cmd</kbd> + <kbd>F</kbd> | 在当前激活的编辑器窗口内查找文本，支持高亮和正则。 |
| **当前文件内替换** | <kbd>Ctrl</kbd> + <kbd>H</kbd> | <kbd>Cmd</kbd> + <kbd>Option</kbd> + <kbd>F</kbd> | 打开当前文件替换面板，配合回车快速单步或全局替换。 |
| **跳转到当前文件符号** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>O</kbd> | <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>O</kbd> | **查找函数/类/方法**：输入 `@` 列出当前文件所有符号；输入 `@:` 可按类别（方法、变量、类）自动分组排序。 |
| **工作区全局符号跳转** | <kbd>Ctrl</kbd> + <kbd>T</kbd> | <kbd>Cmd</kbd> + <kbd>T</kbd> | 在整个项目工程（Workspace）中模糊搜索类名、接口名、函数名并跳转。 |
| **跳转到指定行号** | <kbd>Ctrl</kbd> + <kbd>G</kbd> | <kbd>Ctrl</kbd> + <kbd>G</kbd> | 输入行号并回车，光标瞬间定位到目标行；也可输入 `行号:列号`。 |
| **跳转到定义 (Definition)** | <kbd>F12</kbd> | <kbd>F12</kbd> | 光标在函数、变量或类上时，直达源码定义处（或按住 <kbd>Ctrl</kbd>/<kbd>Cmd</kbd> 并单击鼠标左键）。 |
| **速览定义 (Peek)** | <kbd>Alt</kbd> + <kbd>F12</kbd> | <kbd>Option</kbd> + <kbd>F12</kbd> | 在当前代码行内直接弹窗嵌入预览目标定义，无需切换离开当前文件。 |
| **查找所有引用** | <kbd>Shift</kbd> + <kbd>F12</kbd> | <kbd>Shift</kbd> + <kbd>F12</kbd> | 统计并在侧边/浮窗中列出工程内调用该函数/类的所有位置。 |
| **光标前进 / 后退历史** | <kbd>Alt</kbd> + <kbd>←</kbd> / <kbd>→</kbd> | <kbd>Ctrl</kbd> + <kbd>-</kbd> / <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>-</kbd> | 类似浏览器“后退/前进”，在最近跳转过的光标历史位置之间反复穿梭。 |
| **快速跳转问题/语法错误** | <kbd>F8</kbd> / <kbd>Shift</kbd> + <kbd>F8</kbd> | <kbd>F8</kbd> / <kbd>Shift</kbd> + <kbd>F8</kbd> | 快速循环跳转到下一个 / 上一个编译错误或 Warning 警告提示处。 |

> [!TIP]
> **Windows 下全局搜索 `Ctrl+Shift+F` 冲突排查**：  
> 若按下 `Ctrl+Shift+F` 没有弹出全局搜索框，通常是因为**搜狗输入法/微软拼音的“简繁切换”**占用了该系统热键。建议在输入法设置中将“简繁切换”热键关闭，或在 CodeBuddy 中直接通过点击左侧放大镜图标唤起。

---

## 二、 代码编辑与多光标操作（VS Code & CodeBuddy 共同通用）

| 功能操作 | Windows / Linux 快捷键 | macOS 快捷键 | 详细说明与高频技巧 |
| :--- | :--- | :--- | :--- |
| **整行上下移动** | <kbd>Alt</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> | <kbd>Option</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> | 无需先剪切再粘贴，直接将当前光标行（或选中的多行代码）上移或下移。 |
| **快速向上/向下复制行** | <kbd>Shift</kbd> + <kbd>Alt</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> | <kbd>Shift</kbd> + <kbd>Option</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> | 原地克隆当前行到上方或下方，批量构造测试数据或字段极快。 |
| **删除当前整行** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>K</kbd> | <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>K</kbd> | 彻底删除整行且不污染系统剪贴板。 |
| **单行/多行注释切换** | <kbd>Ctrl</kbd> + <kbd>/</kbd> | <kbd>Cmd</kbd> + <kbd>/</kbd> | 自动根据文件语言添加或移除单行注释（`//` 或 `#`）。 |
| **块级块注释 (Block Comment)** | <kbd>Shift</kbd> + <kbd>Alt</kbd> + <kbd>A</kbd> | <kbd>Shift</kbd> + <kbd>Option</kbd> + <kbd>A</kbd> | 将选中区域用块注释包裹（如 `/* ... */` 或 `<!-- ... -->`）。 |
| **选中下一个匹配词 (多光标)** | <kbd>Ctrl</kbd> + <kbd>D</kbd> | <kbd>Cmd</kbd> + <kbd>D</kbd> | 选中当前单词后连续按键，每次增加选中下一处相同单词并建立多光标同时修改。 |
| **撤销上一个多光标选中** | <kbd>Ctrl</kbd> + <kbd>U</kbd> | <kbd>Cmd</kbd> + <kbd>U</kbd> | 当用 `Ctrl+D` 不小心多选了词时，撤销最后一次选中。 |
| **全选所有相同匹配词** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>L</kbd> | <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>L</kbd> | 一键在当前文件中为所有与选中文本一致的词建立光标，批量改名神器。 |
| **任意位置插入多光标** | <kbd>Alt</kbd> + 鼠标左键单击 | <kbd>Option</kbd> + 鼠标左键单击 | 在文档任意不连续行/列点击，同时生成多个编辑点。 |
| **垂直列模式选择 (Box Select)** | <kbd>Shift</kbd> + <kbd>Alt</kbd> + 鼠标拖选 | <kbd>Shift</kbd> + <kbd>Option</kbd> + 鼠标拖选 | 矩形框选多行文本，适合对齐表格或批量处理列字段。 |
| **全文档代码格式化** | <kbd>Shift</kbd> + <kbd>Alt</kbd> + <kbd>F</kbd> | <kbd>Shift</kbd> + <kbd>Option</kbd> + <kbd>F</kbd> | 调用当前语言对应的 Formatter（Prettier、ESLint、Spotless 等）美化代码。 |
| **选中区域格式化** | <kbd>Ctrl</kbd> + <kbd>K</kbd>, 然后 <kbd>Ctrl</kbd> + <kbd>F</kbd> | <kbd>Cmd</kbd> + <kbd>K</kbd>, 然后 <kbd>Cmd</kbd> + <kbd>F</kbd> | 仅美化选中的部分片段，不破坏他人编写的原有排版。 |
| **符号快速重命名 (Refactor)** | <kbd>F2</kbd> | <kbd>F2</kbd> | 智能重命名变量、方法或类名，工程内所有调用与定义同步重构更新。 |
| **快速修复与代码操作 (Quick Fix)** | <kbd>Ctrl</kbd> + <kbd>.</kbd> | <kbd>Cmd</kbd> + <kbd>.</kbd> | 在报错波浪线或建议位置弹出快速修复菜单（如自动导包、提取方法等）。 |

---

## 三、 窗口布局、视图与集成终端（VS Code & CodeBuddy 共同通用）

| 功能操作 | Windows / Linux 快捷键 | macOS 快捷键 | 详细说明与高频技巧 |
| :--- | :--- | :--- | :--- |
| **切换侧边栏显隐 (Side Bar)** | <kbd>Ctrl</kbd> + <kbd>B</kbd> | <kbd>Cmd</kbd> + <kbd>B</kbd> | 快速展开/折叠主侧边栏（资源管理器、搜索、Git、扩展等），最大化代码可视区。 |
| **切换辅助侧边栏显隐** | <kbd>Ctrl</kbd> + <kbd>Alt</kbd> + <kbd>B</kbd> | <kbd>Cmd</kbd> + <kbd>Option</kbd> + <kbd>B</kbd> | 展开/折叠右侧辅助栏（通常用于放置 CodeBuddy AI 对话面板）。 |
| **切换底部面板显隐 (Panel)** | <kbd>Ctrl</kbd> + <kbd>J</kbd> | <kbd>Cmd</kbd> + <kbd>J</kbd> | 展开或收起底部面板（包含终端、输出 Output、调试控制台、问题列表）。 |
| **打开/切换集成终端显隐** | <kbd>Ctrl</kbd> + <kbd>\`</kbd> | <kbd>Ctrl</kbd> + <kbd>\`</kbd> | 在编辑器与底部内置终端之间快速切换聚焦（`\`` 为数字 1 键左侧的反引号键）。 |
| **新建一个终端实例** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>\`</kbd> | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>\`</kbd> | 直接拉起一个新的终端窗口（支持 PowerShell / Bash / WSL）。 |
| **拆分当前编辑器 (Split Editor)**| <kbd>Ctrl</kbd> + <kbd>\\</kbd> | <kbd>Cmd</kbd> + <kbd>\\</kbd> | 左右分屏对照浏览两个文件。 |
| **聚焦第 1/2/3 组编辑器** | <kbd>Ctrl</kbd> + <kbd>1</kbd> / <kbd>2</kbd> / <kbd>3</kbd> | <kbd>Cmd</kbd> + <kbd>1</kbd> / <kbd>2</kbd> / <kbd>3</kbd> | 在分屏排列的多个编辑视窗之间无鼠标快速切换。 |
| **关闭当前标签页** | <kbd>Ctrl</kbd> + <kbd>W</kbd> | <kbd>Cmd</kbd> + <kbd>W</kbd> | 关闭当前激活的代码文件。 |
| **重新打开刚关闭的标签页** | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>T</kbd> | <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>T</kbd> | 恢复手滑误关的文件标签页（支持多级恢复）。 |
| **下一个/上一个标签页切换** | <kbd>Ctrl</kbd> + <kbd>PageDown</kbd> / <kbd>PageUp</kbd> | <kbd>Cmd</kbd> + <kbd>Option</kbd> + <kbd>→</kbd> / <kbd>←</kbd> | 顺序遍历当前组中打开的所有选项卡。 |
| **进入/退出全屏专注模式** | <kbd>F11</kbd> | <kbd>Ctrl</kbd> + <kbd>Cmd</kbd> + <kbd>F</kbd> | 隐藏所有系统标题栏与任务栏，进入沉浸式写代码状态。 |
| **打开键盘快捷键绑定设置** | <kbd>Ctrl</kbd> + <kbd>K</kbd>, 然后 <kbd>Ctrl</kbd> + <kbd>S</kbd> | <kbd>Cmd</kbd> + <kbd>K</kbd>, 然后 <kbd>Cmd</kbd> + <kbd>S</kbd> | 打开可视化快捷键设置列表，支持按键搜索、重设和查看冲突。 |

---

## 四、 CodeBuddy IDE 专属 AI 核心快捷键与交互

作为集成 AI 能力的现代编码器，CodeBuddy IDE 拥有专属的 AI 呼出、行内生成与上下文注入键位：

```
+-------------------------------------------------------------------------------+
|                             CodeBuddy IDE 核心交互架构                         |
|                                                                               |
|  [代码编辑区]                                [右侧辅助栏]                      |
|  选中文本 + 按 Ctrl+I                         按 Ctrl+L                        |
|  ┌─────────────────────────────┐              ┌─────────────────────────────┐ |
|  │ // 行内编辑 (Inline Chat)    │              │ // AI 对话助手 (Chat Panel) │ |
|  │ > 输入自然语言修改指令...     │              │ > 输入问题或指令...          │ |
|  │ [Accept: Ctrl+Enter]        │              │ 支持 @ 引用 / 斜杠指令       │ |
|  └─────────────────────────────┘              └─────────────────────────────┘ |
|                                                                               |
|  [智能代码补全 (Ghost Text)]                                                  |
|  输入代码时光标后灰字建议 ──> 按 [Tab] 采纳 ──> [Alt + ]] 切换候选            |
+-------------------------------------------------------------------------------+
```

### 1. AI 交互核心键位表

| 功能操作 | 快捷键 (Windows/Linux) | 快捷键 (macOS) | 详细功能说明 |
| :--- | :--- | :--- | :--- |
| **打开 AI 对话面板 (Chat)** | <kbd>Ctrl</kbd> + <kbd>L</kbd> | <kbd>Cmd</kbd> + <kbd>L</kbd> | **唤起侧边栏对话面板**：在编辑器中选定一段代码后按 `Ctrl+L`，会自动将该选区作为上下文附带到底部输入框，直接提问。 |
| **行内 AI 智能编辑 (Inline Chat)** | <kbd>Ctrl</kbd> + <kbd>I</kbd> *(或 `Ctrl+K`)* | <kbd>Cmd</kbd> + <kbd>I</kbd> *(或 `Cmd+K`)* | **现场原地生成/修改代码**：在代码光标处弹出行内浮动输入框，输入自然语言需求，AI 现场在当前文件呈现 Diff 改动。 |
| **接受 AI 代码补全建议** | <kbd>Tab</kbd> | <kbd>Tab</kbd> | **采纳灰度补全（Ghost Text）**：当 AI 在光标后展示预测灰字建议时，按 Tab 一键填入全部建议内容。 |
| **部分采纳补全（逐词采纳）** | <kbd>Ctrl</kbd> + <kbd>→</kbd> | <kbd>Cmd</kbd> + <kbd>→</kbd> | 只接受补全建议中的下一个单词，适合按需精细调整。 |
| **放弃 / 关闭当前 AI 建议** | <kbd>Esc</kbd> | <kbd>Esc</kbd> | 关闭当前弹出的行内补全灰字或悬浮建议框。 |
| **切换下一个补全候选** | <kbd>Alt</kbd> + <kbd>]</kbd> | <kbd>Option</kbd> + <kbd>]</kbd> | 查看当前位置 AI 提供的备选补全方案。 |
| **切换上一个补全候选** | <kbd>Alt</kbd> + <kbd>[</kbd> | <kbd>Option</kbd> + <kbd>[</kbd> | 回溯上一条备选补全方案。 |
| **接受行内 Diff 变更** | <kbd>Ctrl</kbd> + <kbd>Enter</kbd> | <kbd>Cmd</kbd> + <kbd>Enter</kbd> | 在行内 Inline Chat 完成改动比对后，确认合并接受该代码变动。 |
| **拒绝行内 Diff 变更** | <kbd>Esc</kbd> 或 <kbd>Ctrl</kbd> + <kbd>Backspace</kbd> | <kbd>Esc</kbd> 或 <kbd>Cmd</kbd> + <kbd>Backspace</kbd> | 放弃本次行内 AI 生成的改动，恢复原始内容。 |
| **换行输入 (未发送时)** | <kbd>Shift</kbd> + <kbd>Enter</kbd> | <kbd>Shift</kbd> + <kbd>Enter</kbd> | 在 AI 对话或行内输入框中插入空行，避免直接回车发送。 |

---

## 五、 CodeBuddy IDE 上下文引用（`@` 语法）与斜杠指令

在 CodeBuddy AI Chat 面板或行内编辑框中，使用 `@` 符号与 `/` 斜杠可精准传递工程信息：

### 1. 上下文精准引用语法 (`@`)

在对话输入框输入 `@`，将弹出上下文候选菜单：

| 引用标识 | 语法示例 | 作用范围与场景 |
| :--- | :--- | :--- |
| **`@Files`** | `@userService.ts` | **精确引用文件**：将某个指定文件的全部内容注入 Prompt，作为上下文参考。 |
| **`@Folders`** | `@src/controller/` | **引用目录**：引入整个文件夹的目录树结构与所有包含文件。 |
| **`@Codebase`** | `@codebase 检索订单状态流转` | **全工程代码库 RAG 检索**：利用向量索引在全局仓库中查找与提问最相关的代码段。 |
| **`@Git` / `@diff`** | `@git 审查未提交修改` | **引用 Git 差异**：自动提取当前工作区暂存或未提交的 diff 变更送入 AI。 |
| **`@Terminal`** | `@terminal 帮我分析构建错误` | **捕获终端输出**：自动获取当前集成终端中刚刚打印的报错日志与调用堆栈。 |
| **`@Docs` / `@Web`** | `@web Spring Boot 3.3 新特性` | **联网检索或官方文档**：允许 AI 查询网络最新技术资料或团队知识库。 |
| **`#` 符号引用** | `#getUserById` | **引用特定代码符号**：精确定位到某一个类、函数或变量声明。 |

### 2. 对话斜杠指令 (`/`)

在 CodeBuddy AI Chat 中输入 `/` 即可触发预置 Prompt 模板：

| 斜杠指令 | 作用说明 | 推荐使用流程 |
| :--- | :--- | :--- |
| **`/explain`** | 逐层剖析选中的函数或逻辑 | 选中文档中复杂嵌套代码 -> 按 `Ctrl+L` -> 输入 `/explain`。 |
| **`/test`** | 一键自动生成配套单元测试用例 | 选中待测业务方法 -> 输入 `/test 使用 JUnit5 与 Mockito 覆盖边界条件`。 |
| **`/fix`** | 分析潜在错误或语法缺陷并给出修复方案 | 遇到编译错误或控制台报错 -> 输入 `/fix` 自动修复。 |
| **`/comment`** | 为代码生成标准文档注释 | 为公用接口添加 JavaDoc、JSDoc 或 Python Docstring。 |
| **`/review`** | 对代码进行规范、安全与并发性能审查 | 提交前审查代码异味（Code Smell）、内存泄漏与 SQL 注入风险。 |
| **`/simplify`** | 在**保证逻辑不变**前提下精简代码 | 消除多余的三元表达式、深层 if-else 嵌套与冗余临时变量。 |

---

## 六、 Agent 模式与多文件自主执行

CodeBuddy IDE 支持先进的 **Agent 模式**（类似 Composer）：

1. **从“问答模式”切换为“Agent 模式”**：
   - 在 AI 面板顶部将模式由 `Ask` / `Chat` 切换为 `Agent`（或在对话框中选择 Agent 执行模式）。
2. **多文件跨工程修改**：
   - Agent 会自主阅读工程目录、查找依赖、规划修改清单，并**在多个文件中并发编写代码**。
3. **自主终端命令验证**：
   - Agent 可以在 IDE 终端中自动执行 `npm run lint`、`mvn test` 等构建验证命令，发现失败时就地自我纠偏。
4. **可视化 Diff 审查与一键应用**：
   - 生成完毕后，IDE 编辑器中会按文件列出改动对比：
     - 单击右侧绿色勾选标记：**接受单个文件修改**。
     - 单击右侧红色放弃标记：**放弃单个文件修改**。
     - 顶部操作栏提供 **`Accept All` (全部接受)** 与 **`Reject All` (全部丢弃)**。

---

## 七、 常见冲突排查与最佳按键映射建议

### 1. 快捷键冲突速查与解除方法

若在 Windows 下遇到某个快捷键毫无反应：

1. **按下 <kbd>Ctrl</kbd> + <kbd>K</kbd>, 然后 <kbd>Ctrl</kbd> + <kbd>S</kbd>** 打开快捷键管理页面。
2. 在顶部搜索框中直接输入该按键组合（例如搜索 `"ctrl+shift+f"` 或 `"ctrl+i"`）。
3. 查看是否有多个命令绑在同一个按键上，若有不需要的绑定，右键点击选择 **“删除键绑定 (Remove Keybinding)”**。
4. 若在搜索中发现 IDE 内部没有按键响应，检查是否被以下宿主软件劫持：
   - **输入法**：搜狗输入法、百度输入法（常见冲突：`Ctrl+Shift+F` 简繁切换、`Shift+Space` 全半角切换）。
   - **截图工具**：微信、QQ、Snipaste（常见冲突：`Ctrl+Alt+A` 微信截图与代码块注释冲突）。
   - **显卡控制面板**：NVIDIA GeForce Experience (`Alt+Z`)、AMD Radeon Software。

### 2. 推荐实用按键自定义 (`keybindings.json`)

点击快捷键界面右上角的 **“打开键盘快捷键 (JSON)”** 图标，可添加如下符合直觉的增强配置：

```json
[
  // 习惯用 Ctrl+K 呼出行内 AI 编辑的用户，可增加此映射
  {
    "key": "ctrl+k",
    "command": "codebuddy.inlineChat.start",
    "when": "editorTextFocus && !editorReadonly"
  },
  // 快速通过 Alt+Enter 触发 AI 快速修复与建议
  {
    "key": "alt+enter",
    "command": "editor.action.quickFix",
    "when": "editorHasCodeActionsProvider && textInputFocus && !editorReadonly"
  }
]
```

---

## 八、 IDE 与 CLI 协同：双剑合璧工作流

本机在终端中维护了功能强大的 CodeBuddy CLI（`codebuddy-code`），与 CodeBuddy IDE 形成完美互补：

| 场景 | 推荐使用工具 | 协同操作说明 |
| :--- | :--- | :--- |
| **日常精细写码、代码补全、可视化 Diff 审查** | **CodeBuddy IDE** | 享受原生的 `Ctrl+P` 文件搜索、`Tab` 补全与 `Ctrl+I` 局部重构体验。 |
| **大批量跨文件重构、无人值守单测覆盖、全自动构建** | **CodeBuddy CLI (`cby`)** | 在 IDE 内部打开终端（`Ctrl+\``），输入 `cby "你的全自动任务"`，享受无弹窗零阻断的超级授权自动执行。 |
| **多 Agent 后台并行协作** | **Herdr + CodeBuddy** | IDE 作为主代码浏览界面，后台通过 Herdr 看门狗静默调度 CodeBuddy Worker 进行重活累活运算。 |

---

## 九、 常用快捷键高频速查卡（建议打印/贴桌面）

```
========================= CodeBuddy IDE 极速备忘 =========================
[查找与定位]
  Ctrl + P              搜索文件名 / 快速打开文件
  Ctrl + Shift + F      全局文件内容文本搜索
  Ctrl + Shift + P      命令面板 (全功能菜单入口)
  Ctrl + F / Ctrl + H   当前文件查找 / 替换
  Ctrl + Shift + O      查找当前文件内的方法与符号
  Ctrl + G              直达指定行号

[AI 智能交互]
  Ctrl + L              打开右侧 CodeBuddy AI 对话助手 (带上下文)
  Ctrl + I              在光标处呼出行内 AI 编辑 (Inline Edit)
  Tab                   一键采纳 AI 代码补全建议
  Alt + ] / Alt + [     切换下一个 / 上一个备选补全
  Esc                   拒绝或关闭当前 AI 建议
  Ctrl + Enter          采纳行内 Diff 改动

[高效编辑]
  Alt + ↑ / ↓           整行上下移动
  Shift + Alt + ↑ / ↓   整行向上/向下复制
  Ctrl + D              连续选中下一个相同单词并多光标编辑
  Ctrl + /              切换单行/多行注释
  Shift + Alt + F       全文档格式化
  F2                    符号智能重命名重构

[界面与终端]
  Ctrl + B              展开 / 折叠主侧边栏
  Ctrl + `              打开 / 切换底部集成终端
  Ctrl + \              拆分左右编辑器窗口
  Ctrl + W              关闭当前文件
==========================================================================
```
