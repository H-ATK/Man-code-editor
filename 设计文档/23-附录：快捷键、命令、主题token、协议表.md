# 23 附录：快捷键、命令、主题 token、协议表

> 本章是**速查附录**：命令 ID、快捷键、主题 token、LSP/DAP 方法、CLI 参数、平台差异、AS 功能对照、目标目录树。
> **单一源约定**：命令 ID 与主题 token **名**以本章为索引；色值/命名与默认值以 07 章为准（token API/默认值归 man-ui，本章只做 AS 映射与索引）。LSP/CLI 的语义与现状以语言文档 14 章 + `status/manifest.json` 为准（**校准日 2026-12-14**），本章只做"编辑器用到子集"的速查；**不手写 HEAD/测试数**。
> **契约快照（ED-44）**：本章数字（**84 诊断码 / 77 `TokenKind` / 27 关键字 / 14 CLI 子命令 / 91 主题 token / 113 命令**）是**校准日 2026-12-14 的快照**，正式值由 `scripts/gen-editor-contracts.ps1` 从 status + `lanc env --json`/CLI/LSP/DAP 实测生成并 CI diff（计划）；**手写快照禁止**。
> 状态标记：✅ 已实现（仅指语言侧能力，编辑器当前无源码）/ 🟡 部分 / ⬜ 目标（编辑器未实现）/ ⛔ 不做。
> **编辑器本身全部 ⬜**：`Man编辑器开发` 目前只有 `AGENTS.md`/README/scripts/环境准备，无 `src/`（01 章 §9、22 章 §10）。

---

## 1. 本章约定

### 1.1 命令 ID 命名规则

```text
<域>.<动作>[.<对象>]      全小写、点分、无空格、无版本号
域：editor / file / edit / find / navigate / view / build / run / debug / tool / help
```

- ID **一经发布不得改名**（改名 = 破坏用户 keymap/脚本）；废弃用 `⛔` 标注并保留一个 minor。
- ID 与标题分离：标题可 i18n，ID 不变。
- 每条命令必须可 `when` 条件化（上下文），否则会在错误场景可执行（02 章命令体系）。
- **与 02/06 章对齐（第 2 轮已收口，ED-34）**：命令 ID 统一为 `<域>.<动作>`（如 `tool.format`）；06 章示例已改为 `tool.format`。本章表是命令 ID 权威表。

### 1.2 上下文（`when`）变量

| 变量 | 含义 |
|---|---|
| `editorFocus` | 焦点在编辑器 |
| `editorTextFocus` | 编辑器可编辑且获得焦点 |
| `hasSelection` | 有选区 |
| `readOnly` | 只读（如反编译视图/差异只读侧） |
| `projectOpen` | 打开了项目（有 `mans.toml`） |
| `singleFile` | 无模式文档页（单文件；不是项目；D500/26.2.4） |
| `lancAvailable` | `lanc` 探测成功 |
| `lspReady` | LSP 初始化完成 |
| `dapSession` | 调试会话进行中 |
| `buildRunning` | 构建任务进行中 |
| `problemsVisible` | Problems 面板可见 |

### 1.3 状态列含义（本附录专用）

| 标记 | 含义 |
|---|---|
| ⬜ | 编辑器未实现（全部如此，除非另注） |
| 🟡 | 编辑器未实现，但**依赖的语言侧能力**已具备 |
| ⛔ | 明确不做（写理由） |
| ✅ | 仅用于"语言侧能力"列：已实现 |

---

## 2. 命令 ID 总表（113 条**目标**；E0–E2 只实现 20–40 条核心）

> **命令 ID 冻结（ED-35；按 D497 修订）**：113 条是**全局目标 ID 池/兼容参考**；**每个模式的允许命令集由单一策略表派生**：模式禁止的命令在该模式**不注册、不进命令面板、不绑快捷键、不进菜单/上下文/任务模板/脚本/深链**（不是隐藏/置灰）；允许但尚未实现的命令才可置灰/提示未实现。实现推进只填函数体，**允许命令不改 ID**；改 ID 必须带迁移表并更新用户 keymap/脚本；已发布后不得改名。
> **实现范围（ED-45/25 章 §5；D497）**：113 条不是每模式交付范围；E0–E2 只实现 20–40 条核心。各模式命令集合必须等于策略表允许集合（禁止命令 0 注册）；**不得用“全局全注册 + 置灰”代替模式裁剪**。
> **E0 首日实测清单**：`Ctrl+W`（扩展选区）与 `Ctrl+F4`（关闭标签）在 **Windows / Linux X11 / Wayland / 输入法（fcitx/ibus）/ 窗口管理器**下的拦截情况必须实测并记录；`Ctrl+W` 被 WM/IME 吃掉时，把"扩展选区"降级为可配置的第二键位（15/18 章验证项）。

> 默认键格式：`Win / Linux`。`Ctrl` 在 Linux 也用 `Ctrl`（不用 `Meta` 替代，除非显式标注 `Meta`）。
> "可配置"= 允许用户改键；`⛔` = 固定不可改（极少）。

### 2.1 编辑器窗口（editor.*，8 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `editor.focus` | 聚焦编辑器 | `Esc` / `Esc` | 任意 | ✅ | ⬜ |
| `editor.splitRight` | 向右分屏 | `Ctrl+\` / `Ctrl+\` | `editorFocus` | ✅ | ⬜ |
| `editor.splitDown` | 向下分屏 | `Ctrl+Shift+\` / `Ctrl+Shift+\` | `editorFocus` | ✅ | ⬜ |
| `editor.closeTab` | 关闭标签 | `Ctrl+F4` / `Ctrl+F4` | 任意 | ✅ | ⬜ |
| `editor.closeAllTabs` | 关闭全部标签 | `Ctrl+Shift+F4` / `Ctrl+Shift+F4` | 任意 | ✅ | ⬜ |
| `editor.reopenClosedTab` | 重新打开关闭的标签 | `Ctrl+Shift+T` / `Ctrl+Shift+T` | 任意 | ✅ | ⬜ |
| `editor.nextTab` | 下一个标签 | `Ctrl+Tab` / `Ctrl+Tab` | 任意 | ✅ | ⬜ |
| `editor.prevTab` | 上一个标签 | `Ctrl+Shift+Tab` / `Ctrl+Shift+Tab` | 任意 | ✅ | ⬜ |

### 2.2 文件与项目（file.*，14 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `file.new` | 新建文件 | `Alt+Insert` / `Alt+Insert` | 任意 | ✅ | ⬜ |
| `file.open` | 打开文件… | `Ctrl+O` / `Ctrl+O` | 任意 | ✅ | ⬜ |
| `file.openRecent` | 打开最近文件 | `Ctrl+E` / `Ctrl+E` | 任意 | ✅ | ⬜ |
| `file.save` | 保存 | `Ctrl+S` / `Ctrl+S` | `editorTextFocus` | ✅ | ⬜ |
| `file.saveAs` | 另存为… | `Ctrl+Shift+S` / `Ctrl+Shift+S` | `editorTextFocus` | ✅ | ⬜ |
| `file.saveAll` | 全部保存 | `Ctrl+Alt+S` / `Ctrl+Alt+S` | 任意 | ✅ | ⬜ |
| `file.close` | 关闭文件 | `Ctrl+Alt+F4` / `Ctrl+Alt+F4` | `editorFocus` | ✅ | ⬜ |
| `file.closeAll` | 关闭全部文件 | `Ctrl+Shift+W` / `Ctrl+Shift+W` | 任意 | ✅ | ⬜ |
| `file.revealInExplorer` | 在文件管理器中显示 | `Alt+F5` / `Alt+F5` | 任意 | ✅ | ⬜ |
| `file.copyPath` | 复制路径 | `Ctrl+Alt+C` / `Ctrl+Alt+C` | 任意 | ✅ | ⬜ |
| `file.copyRelativePath` | 复制相对路径 | `Ctrl+Shift+Alt+C` / `Ctrl+Shift+Alt+C` | `projectOpen` | ✅ | ⬜ |
| `file.newProject` | 新建项目… | 无 / 无 | 任意 | ✅ | ⬜（`lanc new` ✅，以 status 为准） |
| `file.openProject` | 打开项目… | `Ctrl+Shift+O` / `Ctrl+Shift+O` | 任意 | ✅ | ⬜ |
| `file.reloadFromDisk` | 从磁盘重新加载 | `Ctrl+Alt+R` / `Ctrl+Alt+R` | `editorFocus` | ✅ | ⬜ |

### 2.3 编辑（edit.*，16 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `edit.undo` | 撤销 | `Ctrl+Z` / `Ctrl+Z` | `editorTextFocus` | ✅ | ⬜ |
| `edit.redo` | 重做 | `Ctrl+Y` / `Ctrl+Shift+Z` | `editorTextFocus` | ✅ | ⬜ |
| `edit.cut` | 剪切 | `Ctrl+X` / `Ctrl+X` | `hasSelection` | ✅ | ⬜ |
| `edit.copy` | 复制 | `Ctrl+C` / `Ctrl+C` | `hasSelection` | ✅ | ⬜ |
| `edit.paste` | 粘贴 | `Ctrl+V` / `Ctrl+V` | `editorTextFocus` | ✅ | ⬜ |
| `edit.pastePlain` | 粘贴为纯文本 | `Ctrl+Shift+V` / `Ctrl+Shift+V` | `editorTextFocus` | ✅ | ⬜ |
| `edit.selectAll` | 全选 | `Ctrl+A` / `Ctrl+A` | `editorFocus` | ✅ | ⬜ |
| `edit.selectLine` | 选中当前行 | `Ctrl+L` / `Ctrl+L` | `editorFocus` | ✅ | ⬜ |
| `edit.expandSelection` | 扩大选区 | `Ctrl+W` / `Ctrl+W` | `editorFocus` | ✅ | ⬜（`Ctrl+W` 独占；关闭标签改用 `Ctrl+F4`，ED-20 修订） |
| `edit.shrinkSelection` | 缩小选区 | `Ctrl+Shift+W` / `Ctrl+Shift+W` | `editorFocus` | ✅ | ⬜ |
| `edit.toggleComment` | 切换行注释 | `Ctrl+/` / `Ctrl+/` | `editorTextFocus` | ✅ | ⬜ |
| `edit.duplicateLine` | 复制当前行 | `Ctrl+D` / `Ctrl+D` | `editorTextFocus` | ✅ | ⬜ |
| `edit.moveLineUp` | 上移行 | `Alt+Up` / `Alt+Up` | `editorTextFocus` | ✅ | ⬜ |
| `edit.moveLineDown` | 下移行 | `Alt+Down` / `Alt+Down` | `editorTextFocus` | ✅ | ⬜ |
| `edit.deleteLine` | 删除当前行 | `Ctrl+Shift+K` / `Ctrl+Shift+K` | `editorTextFocus` | ✅ | ⬜ |
| `edit.joinLines` | 合并行 | `Ctrl+J` / `Ctrl+J` | `hasSelection` | ✅ | ⬜ |

> **注意**：Man 用换行分隔语句（语言文档 04/05 章），`edit.joinLines` 会改变语义 → 默认**不绑定**到常用键（这里给的是可配置建议），执行前需确认。

### 2.4 查找与替换（find.*，10 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `find.find` | 文件内查找 | `Ctrl+F` / `Ctrl+F` | `editorFocus` | ✅ | ⬜ |
| `find.replace` | 文件内替换 | `Ctrl+H` / `Ctrl+H` | `editorFocus` | ✅ | ⬜ |
| `find.findNext` | 查找下一个 | `F3` / `F3` | `editorFocus` | ✅ | ⬜ |
| `find.findPrev` | 查找上一个 | `Shift+F3` / `Shift+F3` | `editorFocus` | ✅ | ⬜ |
| `find.findInFiles` | 全局搜索 | `Ctrl+Shift+F` / `Ctrl+Shift+F` | 任意 | ✅ | ⬜ |
| `find.replaceInFiles` | 全局替换 | `Ctrl+Shift+R` / `Ctrl+Shift+R` | 任意 | ✅ | ⬜ |
| `find.gotoLine` | 跳到行… | `Ctrl+G` / `Ctrl+G` | `editorFocus` | ✅ | ⬜ |
| `find.gotoFile` | 快速打开文件 | `Ctrl+Shift+N` / `Ctrl+Shift+N` | 任意 | ✅ | ⬜ |
| `find.gotoSymbol` | 跳到符号… | `Ctrl+Alt+Shift+N` / `Ctrl+Alt+Shift+N` | `projectOpen` | ✅ | ⬜（符号源见 10 章：LSP documentSymbol ⬜（GAP-21）时降级文本 outline） |
| `find.gotoClass` | 跳到类型/结构… | `Ctrl+N` / `Ctrl+N` | `projectOpen` | ✅ | ⬜（同上） |

### 2.5 导航（navigate.*，10 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `navigate.definition` | 跳转定义 | `Ctrl+B` / `Ctrl+B` | `editorFocus` | ✅ | ⬜（LSP `definition` ⬜，GAP-21） |
| `navigate.references` | 查找引用 | `Alt+F7` / `Alt+F7` | `editorFocus` | ✅ | ⬜（LSP `references` ⬜，GAP-21） |
| `navigate.back` | 后退 | `Ctrl+Alt+Left` / `Ctrl+Alt+Left` | 任意 | ✅ | ⬜ |
| `navigate.forward` | 前进 | `Ctrl+Alt+Right` / `Ctrl+Alt+Right` | 任意 | ✅ | ⬜ |
| `navigate.lastEdit` | 上次编辑位置 | `Ctrl+Shift+Backspace` / `Ctrl+Shift+Backspace` | 任意 | ✅ | ⬜ |
| `navigate.nextProblem` | 下一个问题 | `F2` / `F2` | 任意 | ✅ | ⬜ |
| `navigate.prevProblem` | 上一个问题 | `Shift+F2` / `Shift+F2` | 任意 | ✅ | ⬜ |
| `navigate.breadcrumb` | 聚焦面包屑 | `Alt+Shift+B` / `Alt+Shift+B` | `editorFocus` | ✅ | ⬜ |
| `navigate.structure` | 转到结构视图项 | `Alt+7` / `Alt+7` | `projectOpen` | ✅ | ⬜ |
| `navigate.callHierarchy` | 调用层级 | `Ctrl+Alt+H` / `Ctrl+Alt+H` | `editorFocus` | ✅ | ⬜（依赖索引+LSP，⬜） |

### 2.6 视图与工具窗口（view.*，14 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `view.toggleProject` | 项目工具窗口 | `Alt+1` / `Alt+1` | 任意 | ✅ | ⬜ |
| `view.toggleStructure` | 结构工具窗口 | `Alt+7` / `Alt+7` | 任意 | ✅ | ⬜ |
| `view.toggleProblems` | Problems 面板 | `Alt+6` / `Alt+6` | 任意 | ✅ | ⬜ |
| `view.toggleBuild` | Build 面板 | `Alt+4` / `Alt+4` | 任意 | ✅ | ⬜ |
| `view.toggleRun` | Run 面板 | `Alt+5` / `Alt+5` | 任意 | ✅ | ⬜ |
| `view.toggleDebug` | Debug 面板 | `Alt+8` / `Alt+8` | 任意 | ✅ | ⬜ |
| `view.toggleTerminal` | Terminal 面板 | `Alt+F12` / `Alt+F12` | 任意 | ✅ | ⬜ |
| `view.toggleNotifications` | Notifications | `Alt+0` / `Alt+0` | 任意 | ✅ | ⬜ |
| `view.toggleMinimap` | 显示/隐藏 minimap | 无 / 无 | `editorFocus` | ✅ | ⬜（minimap 延后，22 章 EOQ-22-12） |
| `view.toggleWordWrap` | 自动换行 | `Ctrl+Alt+W` / `Ctrl+Alt+W` | `editorFocus` | ✅ | ⬜ |
| `view.toggleZenMode` | 专注模式 | `Ctrl+Shift+F11` / `Ctrl+Shift+F11` | 任意 | ✅ | ⬜ |
| `view.zoomIn` | 放大字号 | `Ctrl+=` / `Ctrl+=` | 任意 | ✅ | ⬜ |
| `view.zoomOut` | 缩小字号 | `Ctrl+-` / `Ctrl+-` | 任意 | ✅ | ⬜ |
| `view.themeMenu` | 切换主题 | 无 / 无 | 任意 | ✅ | ⬜ |

### 2.7 构建（build.*，6 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `build.make` | 构建 | `Ctrl+F9` / `Ctrl+F9` | `lancAvailable` | ✅ | ⬜ |
| `build.rebuild` | 重新构建 | `Ctrl+Shift+F9` / `Ctrl+Shift+F9` | `lancAvailable` | ✅ | ⬜ |
| `build.cancel` | 取消构建 | `Ctrl+F2` / `Ctrl+F2` | `buildRunning` | ✅ | ⬜ |
| `build.clean` | 清理产物 | 无 / 无 | `projectOpen` | ✅ | ⬜ |
| `build.selectTarget` | 选择目标… | 无 / 无 | `lancAvailable` | ✅ | ⬜（`lanc target list/add/remove` ✅，以 status 为准；GAP-16 风险） |
| `build.showOutput` | 显示构建输出 | `Ctrl+Shift+F10` / `Ctrl+Shift+F10` | 任意 | ✅ | ⬜ |

### 2.8 运行（run.*，5 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `run.start` | 运行 | `Shift+F10` / `Shift+F10` | `lancAvailable` | ✅ | ⬜ |
| `run.stop` | 停止 | `Ctrl+F2` / `Ctrl+F2` | `buildRunning` | ✅ | ⬜ |
| `run.rerun` | 重新运行 | `Ctrl+F11` / `Ctrl+F11` | 任意 | ✅ | ⬜ |
| `run.editConfigurations` | 编辑运行配置… | 无 / 无 | 任意 | ✅ | ⬜ |
| `run.runInQemu` | 在 QEMU 中运行镜像 | 无 / 无 | `projectOpen` | ✅ | ⬜（依赖 `--boot-image` ✅ 与 QEMU 外部安装） |

### 2.9 调试（debug.*，14 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `debug.start` | 调试 | `Shift+F9` / `Shift+F9` | `lancAvailable` | ✅ | ⬜（依赖 `lanc dap` 🟡 v1：Windows x64 行断点/单帧；变量/多帧/pause/Linux 无） |
| `debug.stop` | 停止调试 | `Ctrl+F2` / `Ctrl+F2` | `dapSession` | ✅ | ⬜ |
| `debug.restart` | 重启调试 | `Ctrl+Shift+F5` / `Ctrl+Shift+F5` | `dapSession` | ✅ | ⬜ |
| `debug.pause` | 暂停 | `Alt+F8` / `Alt+F8` | `dapSession` | ✅ | ⬜ |
| `debug.resume` | 继续 | `F9` / `F9` | `dapSession` | ✅ | ⬜ |
| `debug.stepOver` | 单步跳过 | `F8` / `F8` | `dapSession` | ✅ | ⬜ |
| `debug.stepInto` | 单步进入 | `F7` / `F7` | `dapSession` | ✅ | ⬜ |
| `debug.stepOut` | 单步跳出 | `Shift+F8` / `Shift+F8` | `dapSession` | ✅ | ⬜ |
| `debug.toggleBreakpoint` | 切换断点 | `Ctrl+F8` / `Ctrl+F8` | `editorFocus` | ✅ | ⬜ |
| `debug.toggleBreakpointEnabled` | 启用/禁用断点 | `Ctrl+Shift+F8` / `Ctrl+Shift+F8` | `editorFocus` | ✅ | ⬜ |
| `debug.removeAllBreakpoints` | 删除全部断点 | 无 / 无 | `projectOpen` | ✅ | ⬜ |
| `debug.editBreakpoints` | 编辑断点… | `Ctrl+Shift+F8`（冲突见 §5.3）/ `Ctrl+Shift+F8` | `projectOpen` | ✅ | ⬜ |
| `debug.showMemory` | 内存视图 | 无 / 无 | `dapSession` | ✅ | ⬜ |
| `debug.showDisassembly` | 反汇编视图 | 无 / 无 | `dapSession` | ✅ | ⬜ |

### 2.10 工具（tool.*，9 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `tool.format` | 格式化文件 | `Ctrl+Alt+L` / `Ctrl+Alt+L` | `editorTextFocus` | ✅ | ⬜（`lanc fmt` ✅，14 章 §3.6） |
| `tool.formatOnSaveToggle` | 保存时格式化开关 | 无 / 无 | 任意 | ✅ | ⬜ |
| `tool.rename` | 重命名符号 | `Shift+F6` / `Shift+F6` | `editorFocus` | ✅ | ⬜（依赖 LSP `rename` ⬜，GAP-21） |
| `tool.quickFix` | 快速修复 | `Alt+Enter` / `Alt+Enter` | `editorFocus` | ✅ | ⬜（依赖 LSP `codeAction` ⬜，GAP-21） |
| `tool.auditUnsafe` | 审计 unsafe | 无 / 无 | `projectOpen` | ✅ | ⬜（`lanc audit unsafe` ✅） |
| `tool.settings` | 设置 | `Ctrl+Alt+S`（冲突见 §5.3）/ `Ctrl+Alt+S` | 任意 | ✅ | ⬜ |
| `tool.plugins` | 插件 | 无 / 无 | 任意 | ✅ | ⬜ |
| `tool.lancDoctor` | 工具链自检 | 无 / 无 | 任意 | ✅ | ⬜（`lanc doctor` ✅，以 status 为准；D1–D16，GAP-16 风险） |
| `tool.openInTerminal` | 在此处打开终端 | `Alt+F12`（同 `view.toggleTerminal`）/ `Alt+F12` | 任意 | ✅ | ⬜ |

### 2.11 帮助（help.*，7 条）

| ID | 标题 | 默认键（Win / Linux） | 上下文 | 可配置 | 状态 |
|---|---|---|---|---|---|
| `help.commandPalette` | 命令面板 | `Ctrl+Shift+A` / `Ctrl+Shift+A` | 任意 | ✅ | ⬜ |
| `help.keymap` | 快捷键参考 | `Ctrl+Alt+K` / `Ctrl+Alt+K` | 任意 | ✅ | ⬜ |
| `help.keymapEdit` | 编辑快捷键… | 无 / 无 | 任意 | ✅ | ⬜ |
| `help.docs` | Man 文档 | `F1` / `F1` | 任意 | ✅ | ⬜（随包本地文档，22 章 ED-18） |
| `help.diagnosticDoc` | 当前诊断的文档 | `Ctrl+F1` / `Ctrl+F1` | `editorFocus` | ✅ | ⬜（诊断码→18 章锚点） |
| `help.about` | 关于 | 无 / 无 | 任意 | ✅ | ⬜ |
| `help.checkUpdates` | 检查更新 | 无 / 无 | 任意 | ✅ | ⬜（默认不自动下载，22 章 EOQ-22-26） |

**命令总数**：8 + 14 + 16 + 10 + 10 + 14 + 6 + 5 + 14 + 9 + 7 = **113 条**（≥60 要求，且覆盖 AS 常用面）。

---

## 3. 主题 token 全表

> **命名与色值的唯一权威是 07 章**（07 章 §3.5/§3.6/§3.13 明确"本章是 token 命名的权威"，并规定 `ui.editor.unused.fg` 不是合法别名）；**token API/默认值归 man-ui**，本章只做 AS 映射与索引。
> **数量目标**：约 **91** 个主题 token（校准日 2026-12-14 快照，07 章合计 ≈91）——标**目标/待 man-ui 校准**，E0–E2 不要求全量实现（25 章 §5）；旧"全量冻结"说法作废。
> 本章 §3 是**索引/对照表**，不是第二套定义：
> 1. 代码与主题文件**只允许**使用 07 章名（`syntax.*` / `ui.*`）。
> 2. 下表"本章草名"列只用于**检索历史文档**，不得出现在代码/主题/测试里。
> 3. 两处数值不一致 → 以 07 章为准（ED-21）；发现差异登记 EOQ-23-03。

**草名 → 07 章名 对照（关键项）**：

| 本章草名（废弃） | 07 章正式名 | 备注 |
|---|---|---|
| `token.keyword` | `syntax.keyword.fg` / `syntax.keyword.control.fg` | 07 章区分声明/控制两类 |
| `token.type` | `syntax.type.fg`（+ `.builtin`/`.capability`/`.format`） | `Cap<T>`/`Format` 单列 |
| `token.function` | `syntax.function.fg`（库函数 `.lib`） | — |
| `token.property` | `syntax.field.fg` | 字段访问 |
| `token.attribute` | `syntax.attribute.fg`（+ `.argument`） | 属性名/参数分色 |
| `token.asm` | `syntax.keyword.fg` + `syntax.asm.placeholder.fg` | `asm` 是关键字；占位符单列 |
| `token.format` | `syntax.literal.string.interp.fg` + `syntax.type.format.fg` | 插值片段 / `Format` 类型 |
| `unused.fg` | `syntax.unused.fg` | **HC-06 唯一入口** |
| `deprecated.fg` | `syntax.deprecated.fg` | 继承原色 + 删除线 |
| `diag.error` / `diag.warning` | `ui.state.error.fg` / `ui.state.warning.fg`；波浪线 `ui.state.squiggle.*` | — |
| `diag.error.bg` / `diag.warning.bg` | `ui.state.error.bg` / `ui.state.warning.bg` | 只用于选中/当前行/悬停（07 章 S-3） |
| `diag.info` / `diag.success` | `ui.state.info.fg` / `ui.state.success.fg` | — |
| `bg.editor` / `bg.panel` / `bg.popup` | `ui.editor.bg` / `ui.panel.bg` / `ui.popup.bg` | 07 章 §3.2 |
| `fg.default` / `fg.muted` | `syntax.text.fg` / `ui.text.muted` | — |
| `selection.bg` / `caret` | `ui.editor.selection.bg` / `ui.editor.caret` | — |
| `current.line` | `ui.editor.current-line.bg` | — |
| `bracket.match.*` | `ui.editor.bracket-match.*` | — |
| `debug.breakpoint*` | `ui.debug.breakpoint*` | 断点/命中/禁用 |
| `search.*` | `ui.search.*` | 结果/命中/当前 |
| `bookmark.fg` | `ui.bookmark.fg` | — |
| `inlay.*` | `ui.inlay.*` | — |

> 下表的**色值仅作"设计示意"**，供 07 章未覆盖的 token 兜底；07 章已给的 token **以 07 章为准**。若发现下表与 07 章不一致，直接按 07 章改，不需要改本章。
> 来源层：`UI` = 框架/面板；`词法` = 编辑器词法分类（非语义）；`LSP` = 语义 token/诊断；`状态` = 编辑器运行状态（断点/搜索/当前行）。

### 3.1 界面与文本基础

| token | 暗色 | 亮色 | 用途 | 来源层 |
|---|---|---|---|---|
| `bg.app` | `#1E1F22` | `#F7F8FA` | 窗口底色 | UI |
| `bg.editor` | `#2B2B2B` | `#FFFFFF` | 编辑区背景 | UI |
| `bg.panel` | `#3C3F41` | `#F2F3F5` | 工具窗口/面板 | UI |
| `bg.popup` | `#45494A` | `#FFFFFF` | 弹出层/补全列表 | UI |
| `bg.gutter` | `#313335` | `#F7F8FA` | 行号槽 | UI |
| `fg.default` | `#A9B7C6` | `#1F1F1F` | 正文 | 词法 |
| `fg.muted` | `#808080` | `#6E6E6E` | 次要文本（状态栏/提示） | UI |
| `fg.disabled` | `#5A5A5A` | `#A0A0A0` | 禁用文本 | UI |
| `border.default` | `#4E5254` | `#D1D3D9` | 分隔线/边框 | UI |
| `border.focus` | `#8384FF` | `#8384FF` | 焦点边框（默认强调色；2026-12-19；深浅主题同色） | UI |
| `selection.bg` | `#214283` | `#BBDDFF` | 选区背景 | 状态 |
| `selection.fg` | `#FFFFFF` | `#000000` | 选区文本 | 状态 |
| `selection.inactive.bg` | `#3A3F45` | `#D9E7F8` | 失焦选区 | 状态 |
| `caret` | `#A9B7C6` | `#000000` | 光标 | 状态 |
| `current.line` | `#323232` | `#F2F7FF` | 当前行背景 | 状态 |
| `current.line.gutter` | `#3A3A3A` | `#E8EEF7` | 当前行行号槽 | 状态 |
| `gutter.fg` | `#606366` | `#A0A0A0` | 行号文本 | UI |
| `indent.guide` | `#404040` | `#E0E0E0` | 缩进参考线 | UI |
| `bracket.match.bg` | `#2E4B3F` | `#D6E9D5` | 括号匹配背景 | 状态 |
| `bracket.match.border` | `#4E9A6A` | `#59A869` | 括号匹配边框 | 状态 |
| `minimap.bg` | `#2B2B2B` | `#FFFFFF` | minimap 背景 | UI |
| `minimap.viewport` | `#4B4B4B` | `#E0E0E0` | minimap 视窗 | UI |
| `scrollbar.thumb` | `#4B4B4B` | `#C4C4C4` | 滚动条滑块 | UI |
| `ui.locator.fn.bg` | `#FBBF24` | `#D97706` | 函数定位条色块（D500 初值；U2 对比度验收） | UI |
| `ui.locator.fn.current.bg` | `#FBBF24` + 高亮/描边 | `#D97706` + 高亮/描边 | 当前 fn 色块（基色 D500；精确高亮/描边 U2 视觉 QA） | UI |

> **函数定位条 token（D497/D500）**：`ui.locator.fn.bg` 为独立橙色 token（浅 `#D97706` / 深 `#FBBF24` 初值，U2 对比度验收）；位置=代码区右侧、滚动条/minimap 左侧，竖条 12px、块间隙 2px、块高 4–64px；当前 fn 声明行背景独立层/token（精确色值 U2 视觉 QA）；不得用 minimap/current-line 代替（详见 07 §3.4.1、27 章）。

### 3.2 Man 语言 token（词法级）

| token | 暗色 | 亮色 | 用途 | 来源层 |
|---|---|---|---|---|
| `token.comment` | `#808080` | `#8C8C8C` | 行/块注释、文档注释 | 词法 |
| `token.string` | `#6A8759` | `#067D17` | 字符串字面量 | 词法 |
| `token.number` | `#6897BB` | `#1750EB` | 整数/浮点字面量 | 词法 |
| `token.char` | `#6A8759` | `#067D17` | 字符字面量 | 词法 |
| `token.keyword` | `#CC7832` | `#0033B3` | 27 关键字（校准日 2026-12-14；语言文档 03/14 章，以 status 为准） | 词法 |
| `token.type` | `#4EC9B0` | `#267F99` | 类型/枚举/结构名 | 词法 |
| `token.function` | `#FFC66D` | `#00627A` | 函数名/调用 | 词法 |
| `token.property` | `#9876AA` | `#871094` | 字段/属性访问 | 词法 |
| `token.macro` | `#BBB529` | `#9E880D` | `asm!` 等宏/内建名 | 词法 |
| `token.attribute` | `#C8A464` | `#7A5E00` | `#[...]` 属性（`#[entry]`/`#[interrupt]`/`#[domain]`…） | 词法 |
| `token.operator` | `#A9B7C6` | `#1F1F1F` | 运算符/标点 | 词法 |
| `token.format` | `#FFC66D` | `#B35C00` | `@` 插值与 `Format` 类型（语言文档 03/13 章） | 词法 |
| `token.asm` | `#A5C261` | `#2E7D32` | `asm!` 内部字符串/操作数 | 词法 |
| `token.escape` | `#CC7832` | `#0033B3` | 转义序列 | 词法 |
| `token.parameter` | `#A9B7C6` | `#1F1F1F` | 参数名 | LSP |
| `token.namespace` | `#A9B7C6` | `#1F1F1F` | `.mans`/包名 | LSP |
| `unused.fg` | `#6E6E6E` | `#A8A8A8` | **未使用灰**（HC-06） | LSP |
| `deprecated.fg` | `#808080`（删除线） | `#8C8C8C`（删除线） | 弃用项 | LSP |
| `inlay.fg` | `#787878` | `#7A7A7A` | inlay hint 文本 | LSP |
| `inlay.bg` | `#2B2B2B` | `#F2F2F2` | inlay hint 背景 | LSP |

### 3.3 诊断与状态

| token | 暗色 | 亮色 | 用途 | 来源层 |
|---|---|---|---|---|
| `diag.error` | `#FF6B68` | `#D50000` | 错误波浪线/图标 | LSP |
| `diag.error.bg` | `#5A1D1D` | `#FDE7E9` | 错误行背景/Problems 高亮 | LSP |
| `diag.warning` | `#E8BF6A` | `#A66A00` | 警告 | LSP |
| `diag.warning.bg` | `#4B3B1F` | `#FFF4D6` | 警告行背景 | LSP |
| `diag.info` | `#6A9FB5` | `#00627A` | 信息（v1 无 info 级，预留） | LSP |
| `diag.success` | `#6A8759` | `#067D17` | 成功状态/构建通过 | 状态 |
| `diag.weak` | `#808080` | `#8C8C8C` | 弱警告（预留） | LSP |
| `debug.breakpoint` | `#E51400` | `#E51400` | 断点（未命中） | 状态 |
| `debug.breakpoint.hit` | `#FFCC00` | `#FFCC00` | **断点命中** | 状态 |
| `debug.breakpoint.disabled` | `#808080` | `#A0A0A0` | 禁用断点 | 状态 |
| `debug.frame.current` | `#2D3B41` | `#E8F1F5` | 当前栈帧 | 状态 |
| `bookmark.fg` | `#4B6EAF` | `#2E5CB8` | **书签**标记 | 状态 |
| `search.result.bg` | `#4B5133` | `#FFF2A8` | **搜索结果**行 | 状态 |
| `search.match.bg` | `#4B5133` | `#FFE082` | 匹配高亮 | 状态 |
| `search.match.current` | `#7A6A1F` | `#FFC107` | 当前匹配 | 状态 |
| `search.inFiles.header` | `#3C3F41` | `#E8E8E8` | 全局搜索分组头 | UI |

### 3.4 与语义 token modifier 的映射（按 07 章命名）

| modifier（LSP） | 07 章 token | 效果 | 现状 |
|---|---|---|---|
| `unused`（自定义） | `syntax.unused.fg` | 前景变灰（**唯一降低对比度的 modifier**，07 章 SR-3） | ⬜ 服务端未提供（GAP-21） |
| `deprecated`（标准） | `syntax.deprecated.fg` | 删除线（不换色，07 章 C-7） | ⬜ |
| `declaration` | 对应 `syntax.*.fg` + 加粗 | 声明处加粗 | ⬜ |
| `readonly` | 继承原色（默认不换色，07 章 §3.5.1） | 可选装饰 | ⬜ |
| `static` | `syntax.constant.fg`（const/static 名） | 常量色 | ⬜ |
| `defaultLibrary` | `syntax.function.lib.fg`（斜体） | 库函数 | ⬜ |
| `mutable`（Man） | `syntax.mutable.fg`（默认继承） | 可选虚线下划线 | ⬜ |
| `internal`（Man） | `ui.opacity.internal` = 0.70 | 前景 alpha，不改色相 | ⬜ |
| `domainKernel`/`domainUser`（Man） | `syntax.domain.kernel.fg` / `syntax.domain.user.fg` | 函数名后徽标色 | ⬜ |
| `format`（Man） | `syntax.literal.string.interp.fg` | 插值片段换色 | ⬜ |

> **规则**：modifier 只允许"换色或装饰"，**不允许改背景**（07 章 SR-2）；`unused` 与 `deprecated` 可叠加 = 灰前景 + 删除线。

---

## 5. 快捷键表

> 默认键位原则：**对齐 AS**（ED-20）；Windows/Linux 同一套 Ctrl 组合，差异见 §5.2；**不用 Meta**（桌面环境抢占）。所有键位可改，用户覆盖存 `keymap.json`。

### 5.1 Windows / Linux 双列对照（编辑器核心键位）

| 动作 | Windows | Linux | AS 参照 | 备注 |
|---|---|---|---|---|
| 命令面板 | `Ctrl+Shift+A` | `Ctrl+Shift+A` | `Ctrl+Shift+A` | 一致 |
| 快速打开文件 | `Ctrl+Shift+N` | `Ctrl+Shift+N` | `Ctrl+Shift+N` | 一致 |
| 全局搜索 | `Ctrl+Shift+F` | `Ctrl+Shift+F` | `Ctrl+Shift+F` | 一致 |
| 跳转定义 | `Ctrl+B` | `Ctrl+B` | `Ctrl+B` | 依赖 LSP ⬜ |
| 查找引用 | `Alt+F7` | `Alt+F7` | `Alt+F7` | 依赖 LSP ⬜ |
| 重命名 | `Shift+F6` | `Shift+F6` | `Shift+F6` | 依赖 LSP ⬜ |
| 格式化 | `Ctrl+Alt+L` | `Ctrl+Alt+L` | `Ctrl+Alt+L` | 走 `lanc fmt` |
| 构建 | `Ctrl+F9` | `Ctrl+F9` | `Ctrl+F9` | — |
| 运行 | `Shift+F10` | `Shift+F10` | `Shift+F10` | — |
| 调试 | `Shift+F9` | `Shift+F9` | `Shift+F9` | 依赖 `lanc dap` 🟡（Windows x64 行断点/单帧） |
| 单步跳过/进入/跳出 | `F8` / `F7` / `Shift+F8` | 同 | 同 | — |
| 切换断点 | `Ctrl+F8` | `Ctrl+F8` | `Ctrl+F8` | — |
| 终端 | `Alt+F12` | `Alt+F12` | `Alt+F12` | — |
| 问题窗口 | `Alt+6` | `Alt+6` | `Alt+6` | — |
| 设置 | `Ctrl+Alt+S` | `Ctrl+Alt+S` | `Ctrl+Alt+S` | 与保存全部冲突，见 §5.3 |
| 保存 | `Ctrl+S` | `Ctrl+S` | `Ctrl+S` | — |
| 撤销/重做 | `Ctrl+Z` / `Ctrl+Y` | `Ctrl+Z` / `Ctrl+Shift+Z` | 同左（Linux 重做 `Ctrl+Shift+Z`） | **平台差异** |
| 关闭标签 | `Ctrl+F4` | `Ctrl+F4` | `Ctrl+F4` | — |
| 扩展选区 | `Ctrl+W` | `Ctrl+W` | `Ctrl+W` | **`Ctrl+W` 不再绑"关闭标签"**（ED-20 修订）；关闭 = `Ctrl+F4` |
| 删除行 | `Ctrl+Shift+K` | `Ctrl+Shift+K` | `Ctrl+Y`（AS） | **差异**：Linux 重做占用 `Ctrl+Shift+Z`，故删除行用 `Ctrl+Shift+K` |
| 复制行 | `Ctrl+D` | `Ctrl+D` | `Ctrl+D` | — |
| 上下移动行 | `Alt+Up` / `Alt+Down` | 同 | 同 | — |
| 跳行 | `Ctrl+G` | `Ctrl+G` | `Ctrl+G` | — |
| 文件内查找 | `Ctrl+F` | `Ctrl+F` | `Ctrl+F` | — |
| 替换 | `Ctrl+H` | `Ctrl+H` | `Ctrl+H` | — |

### 5.2 平台差异（键位层面的显式差异）

| 项 | Windows | Linux | 处理 |
|---|---|---|---|
| `Meta`/`Super` 键 | 无（用 `Ctrl`/`Alt`） | 可被桌面环境占用（如 GNOME 的 Super） | 默认键位**不用 Meta**；`Alt` 组合要先检测窗口管理器是否抢占 |
| 重做 | `Ctrl+Y` | `Ctrl+Shift+Z` | 两套默认值；用户可改（ED-20） |
| 终端快捷键 | `Ctrl+Shift+T` 新标签 | 同 | 与编辑器命令不冲突（终端有独立上下文） |
| IME 组合键 | 输入法可能吃 `Shift`/`Ctrl+Space` | 同 | 输入法激活时不触发单键命令；`Ctrl+Space` 不绑补全（避免与 IME 冲突） |
| 键盘布局（非 US） | `[`/`]`/`/` 位置不同 | 同 | 快捷键按**物理键位**还是**字符**要定（ED-20 建议按物理键 + 可改） |

### 5.3 冲突与自定义规则

| 规则 | 内容 |
|---|---|
| 唯一性 | 同一 `when` 上下文内，一个键位只能绑定一个命令；冲突在设置页高亮 |
| 上下文优先 | 更具体的 `when` 优先（`editorTextFocus` > `editorFocus` > 全局） |
| 冲突处理 | `Ctrl+F2`（build.cancel/run.stop）、`Ctrl+Shift+F8`（断点开关/编辑断点）、`Ctrl+Alt+S`（保存全部/设置）、`Alt+F12`（终端开关/在此打开终端）→ **靠 `when` 区分**，或改默认键（当前保留冲突并在设置页提示） |
| 用户覆盖 | 用户 keymap 存 `keymap.json`（工作区/用户两级，工作区优先）；升级不覆盖用户自定义 |
| 重置 | 提供"恢复默认"和"按 AS 预设"两个入口（ED-20） |
| 不可改 | 无（`⛔` 保留给未来的系统级快捷键） |
| 禁用 | 允许把命令解绑（`null`），例如用户不用 VCS/终端 |
| 校验 | 23 章命令表 vs 命令面板导出 diff（ET-20-41） |

---

## 10. 命名与文件布局速查（man-ide 目标）

### 10.1 目录树（⬜ 目标形态；`src/` 全部待建）

```text
Man编辑器开发/                      # 仓库根（只放编辑器）
├─ AGENTS.md                        # 已有
├─ README.md                        # 已有（仅占位）
├─ src/                             # ⬜ Man 源码（E0 起，全 Man）
│  ├─ main.man                      # 入口：参数/单实例/日志
│  ├─ core/
│  │  ├─ text/{buffer,rope,edit,undo,selection}.man
│  │  ├─ project/{manifest,workspace,watch}.man
│  │  ├─ index/{symbol,search,cache}.man
│  │  ├─ command/{registry,keymap,context}.man
│  │  └─ settings/settings.man
│  ├─ proto/
│  │  ├─ frame/jsonrpc.man
│  │  ├─ lsp/{client,capabilities,diagnostics,semantic}.man
│  │  ├─ cli/{lanc,diag_json,task,probe}.man
│  │  └─ dap/{client,session,variables}.man
│  ├─ ui/                           # 只用 man-ui
│  │  ├─ shell/{window,menu,toolwindow}.man
│  │  ├─ editor/{view,gutter,highlight,inlay}.man
│  │  ├─ problems/{panel,model}.man
│  │  └─ theme/{tokens,loader}.man
│  └─ plugins/{host,sandbox,api}.man
├─ tests/                           # ⬜
│  ├─ unit/
│  ├─ contract/{fixtures,mocks}/
│  ├─ ui/                           # 黄金截图（行为断言优先）
│  └─ perf/
├─ dist/{pack.ps1,pack.sh,inno.iss,debian/}   # ⬜
├─ docs/                            # ⬜ 交付说明/替换计划
└─ bootstrap/                       # ⚠️ 仅 mock/probe/夹具/benchmark（ED-43）；E0 起无产品代码；E5 终态为空
```

### 10.2 命名规则

| 类别 | 规则 | 例 |
|---|---|---|
| Man 源文件 | 小写 + 下划线，`.man` | `diag_json.man` |
| 库文件 | `.mans`，根目录，模块名 = 文件名 | `text.mans` |
| 命令 ID | 点分小写 | `navigate.definition` |
| 主题 token | 点分小写，前缀表类别 | `token.keyword`、`diag.error` |
| 设置键 | 点分小写，与命令区分 | `editor.fontSize` |
| 测试 | `*_test.man` 或目录内 `tests/` | （待 18 章定） |
| 分支/提交 | 05 章约定 | — |
| 临时/实验 | 只在 `bootstrap/` 且仅 mock/probe/夹具/benchmark（ED-43），文件名不承诺 | — |

### 10.3 与语言仓库的边界（速查）

| 编辑器可以 | 编辑器不可以 |
|---|---|
| 调 `lanc`/`lanc lsp`/`lanc dap` | import/链接编译器 crate |
| 读 `mans.toml` 做显示 | 自己解析并推断工具链路径 |
| 存词法高亮 token 表 | 存语义规则/类型规则 |
| 依赖 `man-ui` 发布包 | 写 `Man应用ui库\` |
| 发布形式：Man 二进制 + man-ui 发布包 | 发布包内 Rust/TS/WebView 核心（ED-43） |

---


> 📦 **D508 归档**：本章 「11. 状态与开放问题（本章）」；「12. 交叉引用」；「4. LSP 方法矩阵（编辑器用到的全部方法）」；「6. DAP 请求/事件清单（目标契约；v1 现状如实标注）」；「7. CLI 参数速查（编辑器用到的子集）」；「8. 平台差异速查（Windows / Linux）」；「9. AS 功能对照表」 已移出正文，原文见备份 `C:\Users\20823\Desktop\Man大文件\token-slim-2027-01-01\Man编辑器开发\设计文档\23-附录：快捷键、命令、主题token、协议表.md`；定位见 `设计文档\archive\token-slim-2027-01-01\INDEX.md`。正文规范/验收要求不变。
