# Man 编辑器设计文档（v3.5，2027-01-01 D508 精简版）

> 本文件=规范索引与硬约束；**省 token 入口见根目录 `AI-INDEX.md`**。历史变更日志/旧版 README 全文见备份（D508）；规范以 01–27 正文为准。
> 本文档集是 Man 编辑器（man-ide）的**唯一设计规范**；与语言设计文档分开放，只按版本化契约对接（21 章），不混放、不互相复制。原《编辑器设计路径》已删除，文中"源文档 §x"仅历史脉络。
> 源码边界：编辑器源码只在 `Man编辑器开发`（man-ide）；应用+编辑器 UI 在 `Man应用ui库`（编辑器只依赖发布物）；系统 UI 在 `pure系统ui库`；四驱动库在 `Man-driver-*`。

## 0. 当前口径（D500/D503/D505/D507/D508）

- **阶段**：Gate-L **NOT_PASSED**；Gate-E 未开始（BLOCKED_BY_GATE_L）；1.0 未完成、无发布；编辑器无 `src/` 实现；P0 不 waiver、L2；Gate-L 未过不写编辑器代码。
- **路线（D503/D505）**：语言（1.0+L8+L9+L9.5）→ 编辑器（含应用 UI U0–U2）→ 四驱动库 → **Man 嵌入式通用内核（Man Embedded Kernel；K0–K3 里程碑，非 Gate；K1=QEMU riscv32 virt+STM32F407G-DISC1；K2=ESP32-C6-DevKitC-1+I2C/SPI；K1 后公开源码/示例/移植指南，二进制/Release 不发布）** → **Pure（最后阶段，当前搁置）**。Man-App 暂搁置；BOMB-01 在 Pure 后；不新增 Gate、不改语言清单。
- **编辑器（D497/D500）**：五模式设计全必做；首期 EMB/DRV/LIB+项目中心（ISO/APP 设计保留、首期不展示入口）；各路径页面独立重写（非统一界面）、模式外功能不存在、函数定位条每页必备（27）；**两级验收**：Gate-E=编辑器核心+项目中心+EMB/DRV/LIB 页面级交付；DM-EMB/DM-DRV 完整运行/调试/打包验收 post-Gate-E、不阻塞；D95 可选 post-Gate-E；**无模式文档页**（单文件，26.2.4）；**GE-04 改库项目 dogfood**；定位条默认（右/滚动条与 minimap 左；12px、gap 2px、块高 4–64px、`#D97706`/`#FBBF24` 初值）；A5：GAP-21/22 入口硬条件、GAP-11 仅 E0–E1 限时 waiver（E2 前关闭）；A6/D94 后置。
- **许可（D505）**：除 Pure 外全部 **MITNC-1.0**（可商用+公开源码；反 Anthropic/Claude；source-available，非 OSI）；Pure 恢复时源码公开但禁止商用（计划 PolyForm Noncommercial 1.0.0+反 Anthropic/Claude 附加条款；恢复前定稿；当前不改 LICENSE）；Man-App 暂搁置、MITNC-1.0。
- **仓库公开（D507）**：编辑器、三 UI、四驱动 8 仓已公开；Pure/Man-App 私有。
- **瘦身（D508）**：前版本及历史决策/状态/长决策段已移入备份；归档定位见 `archive/token-slim-2027-01-01/INDEX.md`；不删证据。
- **当前值**：以 `Man语言开发/status/manifest.json` + `HANDOFF.md` 为准（本目录不手写 HEAD/测试数/诊断码/P0 数/关键字数）。**Gate-E 权威清单**：语言侧 `规划清单/Man三环Gate清单.md`（GE-01..GE-04）；可判定版本见本目录 **24 章**。

## 1. 硬约束（不可违背，违反即不合格）

| # | 约束 | 说明/检查 |
|---|---|---|
| HC-01 | **编译器不绑定** | 不 import 编译器 crate、不读 AST/内部结构、不共享内存；只 `lanc`/`lanc lsp`/`lanc dap` 子进程。检查：`Cargo.toml`/`mans.toml` 无语言 crate 依赖；无 AST 类型；不 mmap 编译器内存 |
| HC-02 | **E0 起产品路径全部 Man** | 文本/索引/项目/LSP/DAP/CLI/UI/插件宿主都是 Man；`bootstrap/` 只允许 mock server/协议探针/测试夹具/一次性 benchmark；E5 终态 `bootstrap/` 为空、发布包无 Rust/TS/WebView 核心；不允许"只换 UI、核心仍 Rust" |
| HC-03 | **UI 用 man-ui** | 控件/布局/主题/文本渲染来自 `Man-ui-application` 发布包；不写 `Man应用ui库`、不复制 UI 源码 |
| HC-04 | **Windows/Linux 双平台（单平台先行）** | Windows x86_64 先行、Linux 随后；路径/换行/BOM/进程/终端/DPI/IME/快捷键/文件监听/权限显式处理；EXE/MSI/deb/rpm/tar 可装；macOS 不做 |
| HC-05 | **Android Studio 风格** | 布局/工具窗口/Problems/Build/Run/Debug/Keymap 参照 AS（02/07 章）；功能面覆盖项目/编辑器/导航/补全/诊断/检查/构建/调试/重构/设置 |
| HC-06 | **未使用变量灰色、读取后变白** | 由编译器/LSP 提供（`W-UNUSED-VARIABLE`/`DiagnosticTag.Unnecessary`/`unused` token）；编辑器只渲染，不做编辑器侧 DCE/推断；重新分析后恢复（09/21 章） |
| HC-07 | **文本能力不在编辑器里猜语言** | 类型推断/hover/inlay hint 全由编译器/LSP 提供；编辑器不自建类型检查器 |
| HC-08 | **协议版本化** | CLI/LSP/DAP 版本协商；IDE 可落后/超前编译器一个版本；不依赖未文档化输出 |
| HC-09 | **源码边界** | 只写 `Man编辑器开发/`；不写语言/系统/UI 仓库；不用 submodule/junction/`../` 跨产品依赖 |
| HC-10 | **缺能力就停** | 语言缺口只登记 21 章并映射语言 GAP：host std/allocator/`PlatformSpec`→GAP-20；线程/Send/Sync/内存模型→GAP-03；用户泛型 GAP-05、Drop GAP-06、增量 GAP-11、LSP 语言智能 GAP-21；不换语言绕过、不在 `bootstrap/` 补产品功能 |
| HC-11 | **无遥测/无强制账号/默认离线** | 不强制联网；AI/远程开发显式开启、默认关闭 |
| HC-12 | **不做 Electron/WebView 产品** | Tauri/WebView/Rust 壳不是产品路径（B 期已由 D72 取消，仅历史）；`bootstrap/` 只做 mock/probe/夹具；发布包内不得有 Rust/TS/WebView 核心 |
| HC-13 | **开发期 GitHub 自动同步** | 改完源码运行 `scripts/github-sync.ps1`；只提交源码；产物不入库，用 `scripts/publish-artifacts.ps1` 发到滚动 `dev-latest` 预发布；不提交缓存/日志/密钥；不打 tag、不 bump 版本号；仓库 SHA-256，不重新 init |

## 2. 文档地图（01–27 + README + 非规范台账）

| 章 | 文件/内容 |
|---|---|
| 01 | 定位、目标与产品原则（S-13 Man-only 收口、S-14 护城河/最小堡垒、PD 原则、三方边界） |
| 02 | Android Studio 风格与交互总纲（功能地图/布局/工具窗口/键位/编辑体验/不照搬清单） |
| 03 | 总体架构与进程模型（5 层/进程树/生命周期/崩溃隔离/线程与背压/数据流/模块） |
| 04 | 协议隔离与 IPC（HC-01 可执行化/通道/JSON-RPC 帧/探测协商/超时/进程管理/注入防护） |
| 05 | Man 实现策略与 bootstrap 迁移（语言契约/依赖矩阵/编码规范/Msg 事件循环/platform 抽象） |
| 06 | UI 框架与 man-ui 集成（布局/多窗口/dock、MU-REQ、输入/IME/DPI/a11y、帧预算） |
| 07 | 视觉规范：AS 主题体系（区域尺寸/token/未使用灰视觉/图标/字体/间距/AS 对照） |
| 08 | 文本编辑核心（piece tree/增量编辑/四坐标/undo/多光标/搜索替换/大文件降级） |
| 09 | 语法高亮与语义着色（L0–L3/未使用灰 A–D/增量高亮/token 契约） |
| 10 | 导航、补全、检查与重构（导航/符号/补全/片段/Problems/灰显数据流/重构/折叠/键位） |
| 11 | LSP 客户端契约（JSON-RPC/能力矩阵/诊断/语义 token/节流取消降级） |
| 12 | DAP 调试客户端（目标契约/六面板/断点/QEMU/gdb 边界/DWARF 降级；现状仅 Windows x64） |
| 13 | CLI、构建运行与任务系统（能力探测/参数退出码/Build/Run/JSON 解析/Terminal/任务模板） |
| 14 | 项目模型、文件系统与索引（workspace/mans.toml/路径/原子写/监听/索引缓存/.mans 规则） |
| 15 | 跨平台 Windows/Linux（Host 矩阵/XP/PAL/验收矩阵） |
| 16 | 安装、发布与升级（产物矩阵/不捆绑编译器/per-user 安装/doctor/CI/签名/SBOM） |
| 17 | 性能、资源与质量门（EP/测量协议/基准/回归门/资源预算/DoD） |
| 18 | 测试策略与验收（四层测试/mock LSP/DAP/fake lanc/fixture/黄金基线/fuzz） |
| 19 | 安全、隐私与信任（信任状态机/编译器隔离/路径攻击/插件沙箱/隐私供应链/威胁 S-01..20） |
| 20 | 路线图与里程碑 E0–E5（E0–E5 细化、M-E 里程碑、功能对等矩阵） |
| 21 | 与语言设计文档的契约对接（CLI/LSP/DAP 现状/版本协商/GAP 映射/契约快照） |
| 22 | 风险、决策与开放问题（当前决策 ED-62..ED-66；历史 ED/EOQ/ER 全文归档） |
| 23 | 附录：快捷键、命令、主题 token、协议表（按需查；重复速查与状态已归档） |
| 24 | Gate-E 验收清单（GE-01..GE-04 可判定化；Gate-E 判定以此为准） |
| 25 | 护城河、最小堡垒与退出策略（只做 Man 要塞/M1–M3/减法/退出/治理） |
| 26 | 项目中心与五种开发模式（五模式页面/库边界/DM-* 验收；ISO=ISO/镜像，非 iOS） |
| 27 | 函数定位条（每页必备；外观/顺序/高亮/悬停/左键/右键独立窗口/验收） |
| — | `README.md`（本文件）、`AI-INDEX.md`（根目录）、`工程台账/00-当前状态与重核.md`（非规范）、`archive/`（D508 归档索引） |

## 3. 文档分层与编号

- **规范层**：01–27 章（需求、架构、契约、UI、验收、护城河/退出、项目中心与五模式、定位条）；**索引层**：README、AI-INDEX；**工程台账（非规范）**：`工程台账/00-当前状态与重核.md`；**归档**：`archive/token-slim-2027-01-01/INDEX.md`（原文在备份）。
- **编号**：`E#` 阶段、`M-E#` 里程碑、`DM-*` 五模式就绪门、`ED-##` 决策、`EOQ-##` 开放问题、`ER-##` 风险、`EP-##` 性能、`ET-##` 测试、`HC-##` 硬约束、`S-##` 成功标准、`MU-REQ-##` UI 需求、`G-##` 编辑器缺口（映射语言 GAP）、`GAP-##` 语言侧规范缺口、`GL-##`/`GE-##` Gate 项、`A-##` 时序锚点。
- **ID 权威**：`ED/ER` 全局→22 章；`EOQ` 章内 `EOQ-<章>-##`；`ET` 章内→18 章汇总；`EP` 全局→17 章（章内子预算须映射）；`G`→21 章；`GAP` 语言 22 章（编辑器只引用/映射）；`GL/GE`→语言 `规划清单/Man三环Gate清单.md`，编辑器汇总 24 章；`MU-REQ`→06 章；`M-E`→20 章；`HC`→本文件；`A`→20 章。
- **契约引用格式**：`语言文档 14 章 §x` / LSP 方法名；不复制语言文档正文。发现语言缺口→21 章 G 表→语言侧排期；编辑器不得自建分析器绕过（HC-01/HC-07）。

## 4. 契约边界（与语言/UI/驱动的对接）

- 编辑器需要：诊断/错误码/JSON（语言 14/18 章，`lanc --check --diag-format json` + LSP）；未使用灰（`W-UNUSED-VARIABLE`，GAP-21 的 `tags` 未落地前按 code 兜底）；补全/跳转/重命名（GAP-21）；构建/运行/格式化（14 子命令，无 `test`）；调试（`lanc dap` v1 仅 Windows x64）；L8/L9 语言前置；host std/`PlatformSpec`（GAP-20→GL-08）与并发（GAP-03）；UI 库 `Man-ui-application`（U1/U2 未开工）；驱动库 core/common/iso/embedded。
- 边界：本目录不写语言语义；语言文档不写编辑器 UI；交叉点只登记 21 章。文件监听/索引/项目规则以 14 章为准；未使用灰由 LSP 驱动，编辑器不做 DCE/推断（HC-06/HC-07）。

## 5. 省 token 与维护

- **默认最小读集**：`AI-INDEX.md` → `AGENTS.md` → 当前任务章（+24 验收；查决策 grep 22）。大章按标题/ID 取节，不整读；历史状态/OQ/交叉引用/实现落点已归档，不默认读；**当前值只认 manifest+HANDOFF**。
- **更新文档**：改规范 → 同步相关章 + 22 决策台账（新增 ED）；重大变化更新 AI-INDEX/台账；历史/状态写 archive/备份，不堆入口；不手写当前数字。
- **归档/备份（D508）**：`archive/token-slim-2027-01-01/INDEX.md`；原文 `C:\Users\20823\Desktop\Man大文件\token-slim-2027-01-01\Man编辑器开发\`。**不删证据、不降质量、不改 LICENSE/不写实现/不改 Gate-* 验收定义**。
- **阅读路径**：实现 01→02→03→04→05→08→11；UI 02→06→07→09→23；契约 21→11→13→语言 14/18/22/23/24；评审 01→02→17→18→20→22→25；范围/退出 01→25→24→22；发布 15→16→19→23。
- **变更**：v3.5（2027-01-01，D507/D508）：仓库公开口径、token 瘦身（入口精简、历史/状态归档、索引+备份）；功能口径见 22 章 ED-62..ED-66。旧版 v3.4 及此前 changelog 全文在备份原 README §8。
