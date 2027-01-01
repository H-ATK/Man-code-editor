# 24 Gate-E 验收清单（编辑器环出口）
> **2026-12-19 UI 库拆分（用户决定；优先于本目录旧 UI 表述）**：编辑器消费**应用开发 UI 库** `Man-ui-application`（本地 `Man应用ui库`）；**系统 UI 库** `Man-ui-pure-system`（本地 `pure系统ui库`）归 Pure/系统侧，编辑器不消费、不写。旧文 `man-ui`、`Man应用ui库` 在编辑器语境均指应用 UI 库；旧“Pure 系统 UI 复用同一 core”作废（系统 UI 另仓；是否共享底层 core 另定）。
> **2026-12-19 项目中心与五模式（ED-48，必做）**：26 章五模式（ISO/应用/嵌入式/驱动/库）**设计范围**均必做，不是可选；**首期页面按 D326/D497 为 EMB/DRV/LIB+项目中心，ISO/APP 暂缓、设计保留**；**Gate-E 判定仍按本清单 GE-01..04/E0–E5，不把 ISO/嵌入式/驱动/应用原生提前纳入 Gate-E**；模式就绪门 DM-*（含 DM-DRV）按 26 章分阶段；Gate-E 通过 ≠ 五模式完成；不得伪造可用或标可选。
> **2027-01-01 D497/D500（用户）**：各路径编辑器页面**独立设计/重写**（不是统一界面）；**函数定位条（27 章；MU-REQ-23/24）每个编辑器页面必备**；模式外功能必须不存在。**D500 两级验收已定**：**Gate-E = 编辑器核心 + 项目中心 + EMB/DRV/LIB 页面级交付**（独立页面、定位条、功能隔离、基础编辑/导航/诊断；不把依赖未就绪的 BSP/驱动库硬塞进 Gate-E）；**DM-EMB/DM-DRV 的完整运行/调试/打包验收在依赖就绪后（Gate-E 后）进行，不阻塞 Gate-E**；**ISO/APP 首期不在向导/项目中心展示入口**（设计保留、恢复后启用）；**D95 可选 post-Gate-E，不计入首期/DM-EMB 核心验收**。本项已按 D500 定稿，不再列为开放项。
>
> **2027-01-01 D503（用户）**：路线 **语言→编辑器→四驱动库→嵌入式通用内核→Pure（最后阶段，当前搁置）**；**Man-App 暂搁置**（范围保留、不删，许可 MITNC-1.0）；**BOMB-01 在 Pure 完成后**；不新增 Gate；Gate-L/1.0 语言清单不改。**本清单中凡涉及 Pure/Gate-S、系统 UI、ISO 恢复、U3/U4、U5、QEMU/裸机 ISO-revival 的时点，均按 D503 为 Pure 最后阶段且当前搁置；四驱动库+嵌入式通用内核在编辑器之后；不以 Pure/Gate-S 阻塞 Gate-E。** 许可：非 Pure（编辑器/三 UI/四驱动/嵌入式内核）MITNC-1.0 可商用+公开源码（反 Anthropic/Claude；非 OSI，不称 OSI 开源）；Pure 恢复时源码公开但禁止商用；Man-App 许可 MITNC-1.0；当前不改 LICENSE。D500 两级验收/GE-04 库 dogfood 保持。
>
> **2027-01-01 D505（用户，最终许可/内核定稿）**：**除 Pure 外全部 MITNC-1.0**（可商用+公开源码；排除 Anthropic/Claude；source-available，非 OSI）；**本清单/三 UI/四驱动/嵌入式内核/Man-App 均 MITNC-1.0**。**Pure 恢复时**源码公开但禁止商用，计划 **PolyForm Noncommercial 1.0.0 + 反 Anthropic/Claude 附加条款**的单独许可（具体文本恢复前定稿；当前不改 LICENSE；仍非 OSI）。**Man-App** 仍暂搁置、许可 MITNC-1.0；待 Pure 恢复时/后按其定位恢复；与 Pure 结合遵守 Pure 非商用；BOMB-01 在 Pure 后。**Man 嵌入式通用内核（Man Embedded Kernel）**：计划仓库 `Man-embedded-kernel`（**K0 时建仓，不早于四驱动库；当前不建仓/不写实现**）；**K0–K3 为里程碑（非 Gate）**，四驱动库后、Pure 前，作为 1.0/BOMB 嵌入式主产品线；**K1 = QEMU riscv32 virt + STM32F407G-DISC1**；**K2 = ESP32-C6-DevKitC-1 + I2C/SPI**；**K1 后公开源码/示例/移植指南（MITNC）**，二进制/Release 仍不发布（1.0 全流程+用户明确批准）；与 Pure 独立、非克隆，复用驱动库/PlatformSpec/C ABI/可选嵌入式 UI。不写实现/不改 Gate/不改语言清单。

> 状态（校准日 **2026-12-14**）：**Gate-L 未过**（`..\Man语言开发\status\manifest.json` 的 `gates.gate_l` 当前为 `NOT_PASSED`）→ 本清单**全部 ⬜**，任何项不得提前标 ✅。本文件只定义验收，不写代码、不自证。
> 上级：`20-路线图与里程碑E0-E5.md`（E0–E5 里程碑与 ET-20 编号）、`C:\Users\20823\Desktop\Man语言开发\规划清单\Man三环Gate清单.md`（GE-01..GE-04）；语言侧对齐语言 `17` 章 GL-01..GL-11、`22` 章 GAP-01..GAP-27、`23/24` 章（并发/平台契约）。与 `18`（测试）、`19`（安全/信任）、`20`（路线）**同批校准**。
> 判定规则（v2 收口）：每项 = **命令/API + 产物 + CI 证据 + 签核人**；四项缺一 → 该项不得 ✅。不得用模糊措辞（“看起来正常”“应该可以”“差不多”）冒充通过；只认命令输出、CI 运行记录、产物哈希。
> 签核规则：**实现者不得签自己实现的项**；签核字段 = 姓名/角色 + 日期 + 证据引用（CI job 记录或产物 sha256）。**AI 不得自签**；最终 Gate-E 结论由项目负责人（用户）签字。
> Waiver 规则：每项都写“未过时怎么办”；waiver 必须项目负责人签核、写理由/降级行为/到期条件，登记到 §8。**带 waiver 的 Gate-E 不得对外宣称“全绿”**。

---

## 0. 入口（E-01..E-06 全过才允许开 E0/U0）

| # | 判定 | 命令/API | 产物 | CI 证据 | 签核人 | 降级/waiver 规则 | 状态 |
|---|---|---|---|---|---|---|---|
| E-01 | 语言 Gate-L 已过 | C-01：读 `status/manifest.json`，`gates.gate_l` 等于 `passed`；且三环清单 **GL-01..GL-11**（含 GL-08 平台契约、GL-09 地基硬化门、GL-10 稳定性门、GL-11 系统级语言补齐）逐项 ✅ 或 waiver 已登记 | status 快照（路径 + sha256）+ 三环清单核查记录 | 编辑器 CI job `gate-e/entry`（脚本 `scripts\check-gate-l.ps1`，计划）exit 0 | 语言侧契约负责人 + 项目负责人 | **不可 waiver**：Gate-L 未过 → Gate-E 不启动（D72） | ⬜ |
| E-02 | 语言 CLI/LSP/DAP 版本锁定 | C-02：`scripts\gen-editor-contracts.ps1 -Check` 校验 `contracts/lanc.lock.json`（lanc version/commit/sha256、`env --json.schema`、LSP capabilities 哈希、DAP adapterID）；用锁定二进制跑 `lanc --version`、`lanc env --json` | `contracts/lanc.lock.json` + 契约快照 | CI job `gate-e/entry`：锁定 sha256 与 lock 一致 | 契约快照维护人 | 不可 waiver（版本不锁定 = 结果不可复现） | ⬜ |
| E-03 | `bootstrap/` 无产品代码（E0–E4 允许 mock/probe/夹具/benchmark；E5 终态为空） | C-03：列 `bootstrap/` 全部文件；E0–E4 只允许 `bootstrap\tests\`、`bootstrap\scripts\`、`bootstrap\mocks\`、`bootstrap\probes\`、`bootstrap\fixtures\`、`bootstrap\bench\`；**产品路径（UI/文本/索引/协议客户端）一律禁止**；E5 终态输出 0 行（测试夹具迁根 `tests/`） | 目录树快照 + 命令输出 | CI job `gate-e/entry`：越界文件数 = 0 | 编辑器评审 | 不可 waiver（入口定义；`src/` 不得有产品代码） | ⬜ |
| E-04 | 契约快照 CI 绿 | C-04：`gen-editor-contracts.ps1 -Check` 后 `git diff --exit-code -- contracts/` 为 0；无 `lanc`/LSP/DAP 的环境对应段必须 `unavailable` 且 job 失败 | `contracts/editor-contracts.json` + diff 空日志 | CI job `gate-e/contracts` | 契约快照维护人 | 不可 waiver（**手写快照禁止**） | ⬜ |
| E-05 | 语言侧缺口 **GAP-21/GAP-22 已关闭（入口硬条件）；GAP-11 按 D500 限时 waiver** | C-01 附带读语言 `22` 章状态：**GAP-21（LSP 工程上下文/语言智能）、GAP-22（工程模型）必须关闭**，**不可 waiver**；**GAP-11（增量/常驻 LSP）仅允许 E0–E1 限时 waiver**：须证明全量同步路径仍达性能门（诊断 p95 <200ms/相关 EP），登记 `W-##` 且到期条件=**E2 前必须关闭**；E2 起 GAP-11 未关闭即失败；不得把未支持/未达标当通过 | 语言 22 章状态摘录 + §8 waiver 记录（含 GAP-11 到期条件） | CI job `gate-e/entry`：状态摘录存在且与 22 章一致；GAP-21/22 无 waiver；GAP-11 若 waiver 必须到期 ≤ E2 前 | 语言侧契约负责人 | **GAP-21/GAP-22 不可 waiver**；GAP-11 仅 E0–E1 限时 waiver，E2 前必须关闭；无其他 GAP-11 入口豁免 | ⬜ |
| E-06 | 入口总签核 | 复核 E-01..E-05 证据（§7 格式）；并核对三环清单**共同门 COMMON-01**（开源 LICENSE、不圈钱/不锁定、可复现、无遥测、实际使用/诚实状态） | 签核记录 + COMMON-01 证据 | 上述 job 全绿 | 语言侧契约负责人 + 项目负责人 | 不可 waiver | ⬜ |

> **顺序注（2026-12-19 审查；Gate-E 定义/GE-01..04 不变）**：Gate-E 内顺序 **U0→U1→U2→E0**；E0 起跑线 = Gate-L + U0–U2 + **E0 所需 P0 MU-REQ** + GL-08；U2 必须包含编辑器 P0 MU-REQ（`Man应用ui库\docs\editor-ui-requirements.md`）；E1/E3/E5 所需 P1/P2 MU-REQ 在 Gate-E 内补齐；**驱动库/嵌入式 UI/Pure/ISO B0 不属 Gate-E，Gate-E 前不写实现**；**E5 完整无障碍依赖 U5/U3（Gate-S 后），与 Gate-E 仅 U0–U2 冲突：已确认（2026-12-19 用户“按你的建议来”，ED-53）Gate-E E5 只验 U2 最小 a11y（role/name/键盘可达/焦点可见）；完整 U5 按 D103 纳入 1.0、排在 Gate-E 后，不作为 Gate-E 前置；见 06 §4.3/EOQ-06-05**；U5/系统 UI 不在 Gate-E。
>
### 0.1 与语言 Gate-L（GL-01..GL-11）的对齐

> 决定书 §5 要求 GE-01..GE-04 与语言 GL-01..GL-11 对齐；下表只写**对齐关系与证据落点**，GL 判定本身属语言 17 章/三环清单。**GL-09（地基硬化门）**含地址空间/syscall、调试信息、编译器正确性；**GL-10（稳定性门）**含 edition/ABI/回归/回滚；编辑器 E1/E3/E5 的工程上下文、调试、更新体验依赖它们，不得跳过。

| GE | 对齐的 GL | 对齐点 | 证据在本清单的落点 |
|---|---|---|---|
| 入口 E-01 | GL-01..GL-11（全部门） | Gate-E 不得先于 Gate-L（D72） | §0 E-01 + COMMON-01 |
| GE-01 | **GL-08**（平台契约/host std）+ GL-02（L8 容器） | U1/U2 host backend 消费 host std；core portable/no_std | GE-01-1..6 + C-05/C-06/C-07/C-14 |
| GE-02 | GL-02/GL-03/GL-04（L8/L9/L9.5 可用）、GL-05（手册/工具状态可查） | E0–E5 全 Man 依赖这些语言能力；入口已要求 GL 全过 | GE-02-1..8 + C-08..C-14 |
| GE-03 | **GL-01**（1.0 门与质量）+ **GL-07**（契约生成） | ET-20 证据质量 + 契约快照/发布门 | GE-03-1..6 + C-15..C-19 |
| GE-04 | **GL-06**（dogfood） | **D500：库项目 dogfood**（LIB 模式打开/编辑/诊断/构建/库测试/文档）；R3 内核/QEMU/panic/串口/裸机 DAP 移出 Gate-E，随 ISO 恢复验收 | GE-04-1..5 + C-20/C-21 |

---

## 1. GE-01 应用+编辑器 UI 库 U0–U2（对齐语言 GL-08）

> **2026-12-19 顺序审查（编辑器 UI 合并；D495/D496 收窄）**：U0–U2 = **编辑器所需 `Man应用ui库` 子集**（D495/D496；纯应用 UI/非编辑器能力/U5 后置，设计保留）；**U2 必须含 E0 所需 P0 MU-REQ + 定位条 MU-REQ-23/24**（Dock/Split/TabStrip/Tree/Table/CodeEditor/Menu/Dialog/Toast/Tooltip/Scrollbar/StatusBar/Theme/Icon/Text/IME/Clipboard/DnD/A11y、函数定位条的 P0 项）；P1/P2 MU-REQ 随 E1/E3/E5 在 Gate-E 内补齐；需求单一来源 `Man应用ui库\docs\editor-ui-requirements.md`；E5 完整 a11y 与 U5/U3 的顺序冲突已确认（ED-53）：Gate-E E5 只验 U2 最小 a11y，完整 U5 按 D103 纳入 1.0、排在 Gate-E 后；见 §0.1/06 §4.3；GE-01 不因编辑器 UI 合并而放宽编辑器所需 U0–U2 的验收。

> 前置：E-01 已含 **GL-08（平台契约/host std）**；`man-ui` core 必须 **portable/no_std**，**最终 UI 必须 Man**（Rust/TS 只允许一次性 prototype，不进 UI 核心或发布包）。

| # | 判定 | 命令/API | 产物 | CI 证据 | 签核人 | 降级/waiver 规则 | 状态 |
|---|---|---|---|---|---|---|---|
| GE-01-1 | 应用+编辑器 UI U0 契约 + headless harness | C-05（U0 段）：`Man应用ui库`（应用 UI，`Man-ui-application`）仓库 headless harness 编译并运行，退出码 0；编辑器侧消费测试 C-06 | U0 契约文档（版本化）+ harness 日志 + consumer 退出码 | man-ui CI job `ui/u0` + 编辑器 job `gate-e/ge01-1` | UI 负责人 + 编辑器评审 | 不可 waiver（E5 硬前置） | ⬜ |
| GE-01-2 | U1 几何/颜色/事件/焦点/布局/绘制列表/命中测试 | C-05（U1 段）：headless 用例集逐项断言；绘制列表输出为可 diff 文本/哈希 | 用例报告 + 绘制列表快照 | man-ui CI job `ui/u1` | UI 负责人 + 编辑器评审 | 单个视觉/焦点用例可 waiver（记 §8）；**整层不可 waiver** | ⬜ |
| GE-01-3 | U2 文本/主题/IME/CJK/字体/damage | C-05（U2 段）：文本/主题/IME mock/CJK 宽度/字体回退/damage 契约用例 | 用例报告 + damage 契约 | man-ui CI job `ui/u2` | UI 负责人 + 编辑器评审 | **IME/CJK P0 不可 waiver**；字体回退可 waiver（记 §8） | ⬜ |
| GE-01-4 | host backend（Windows/Linux） | C-07：Windows CI 真机跑 host backend 自检；Linux 同命令在容器跑 | 自检日志 + 平台清单 | CI matrix `gate-e/ge01-4`（Windows + Linux） | UI 负责人 + 编辑器评审 | Windows 不可 waiver；Linux 可按 25 章“Windows 先行”waiver 到 1.0 内（D103；阶段后置）（记 §8） | ⬜ |
| GE-01-5 | 应用+编辑器 UI 发布包 semver + 消费 | C-06：编辑器样例只依赖发布包编译并运行；记录 semver、包哈希 | 样例产物 + `contracts/lanc.lock.json` 中的 man-ui 版本/哈希 | CI job `gate-e/ge01-5` | 契约快照维护人 + 编辑器评审 | 不可 waiver（Gate-E 出口条件） | ⬜ |
| GE-01-6 | GL-08 对齐（host std 使用面） | C-14（GL-08 段）：列出 man-ui host backend 使用的语言 host std API（文件/线程/时间/进程），逐项对应语言 24 章条目；`lanc doctor --json` 0 errors | API 使用清单 + doctor JSON | CI job `gate-e/ge01-6` | 语言侧契约负责人 + UI 负责人 | 不可 waiver；若 Gate-L 对 GL-08 带 waiver，本项同步登记同一 waiver（记 §8） | ⬜ |

---

## 2. GE-02 编辑器 E0–E5（全 Man）

> 前置：GE-01 全过（E5 尤其）；E0 起不再有 Tauri/WebView/Rust 壳（25 章/B 期仅历史）。E0–E5 的阶段定义与 ET-20 编号见 20 章 §3.4–§3.9/§6。

| # | 判定 | 命令/API | 产物 | CI 证据 | 签核人 | 降级/waiver 规则 | 状态 |
|---|---|---|---|---|---|---|---|
| GE-02-1 | E0 协议壳/文件树/命令（全 Man） | C-08：`lanc build src\main.man` 成功；headless 下真实 spawn `lanc --check --diag-format json` 与 `lanc lsp`；ET-20-01..06/11/12 有证据 | 可执行文件 + headless 日志 + ET-20 证据索引 | CI job `gate-e/ge02-1`（Windows） | 编辑器评审 + 契约对接人 | ET-20-01/02/03 性能目标可 waiver（按语言 GAP-13 方法学，记 §8）；协议壳不可 waiver | ⬜ |
| GE-02-2 | E1 项目/标签/搜索/LSP 接线（TUI 不是交付） | C-09：外部 harness 驱动编辑、保存、LSP 诊断、崩溃重启；ET-20-11..14 | harness 日志 + 截图（辅助）+ ET-20 证据 | CI job `gate-e/ge02-2` | 编辑器评审 | **GAP-21 已按 E-05 入口硬条件关闭**；运行期能力探测缺失时按允许能力置灰+说明（能力缺口，非入口 waiver）；**不得自造分析器**（21 章 R1–R9） | ⬜ |
| GE-02-3 | E2 诊断/补全/跳转 | C-10：`lanc --check` 一致性、`lanc fmt --check`、构建→运行闭环；ET-20-04/13/21/22/23 | 诊断 diff 报告 + 构建/运行日志 | CI job `gate-e/ge02-3` | 编辑器评审 + 契约对接人 | 补全/跳转按 E-05 已关闭的 GAP-21 验收；运行期缺能力置灰+说明，**不得用入口 waiver 代替**；构建/运行/诊断位置一致不可 waiver | ⬜ |
| GE-02-4 | E3 DAP 客户端（Windows x64 host） | C-11（Windows x64 真 `lanc dap` 会话）；ET-20-31/33 | DAP 会话日志 + 崩溃隔离记录 | CI job `gate-e/ge02-4`（Windows） | 编辑器评审 + 语言契约负责人 | Linux/变量/多帧/运行中 pause 不在 v1 → **明确 waiver/能力缺口**；**裸机 DAP/QEMU/串口/panic 已按 D500 移出 Gate-E，随 ISO 恢复验收（不阻塞 Gate-E）**；不得宣称已支持 | ⬜ |
| GE-02-5 | E4 多文件/搜索/重构 | C-09（E4 段）：多文件打开/搜索/重命名演练；ET-20-35/41 | 演练日志 + 命令表 diff（23 章） | CI job `gate-e/ge02-5` | 编辑器评审 | GAP-21 已按 E-05 入口硬条件关闭；运行期缺能力置灰+说明，不得用入口 waiver 代替 | ⬜ |
| GE-02-6 | E5 Man GUI（Man + man-ui）+ **E5 最小 a11y** | 前置 GE-01 全过；C-07：Man 实现的 GUI 构建并启动，UI 来自 `man-ui` 发布包；**U2 最小 a11y（role/name/键盘可达/焦点可见）用例通过；完整 U5 按 D103 纳入 1.0、排在 Gate-E 后（ED-53）** | GUI 产物 + 启动日志 + 最小 a11y 报告 | CI job `gate-e/ge02-6` | 编辑器评审 + 项目负责人 | **不可 waiver**（E5 是 Gate-E 终点；最小 a11y 不可 waiver；完整 U5 按 D103 纳入 1.0（排在 Gate-E 后） ED-53） | ⬜ |
| GE-02-7 | 安装/卸载/更新（Windows/Linux） | C-13：干净 Windows VM + Linux 容器：安装→打开→LSP 诊断→构建→运行→卸载；**更新：装旧版→装新版（先卸载旧版→安装新版；禁止覆盖安装；无旧文件/旧注册/旧关联残留；用户工程/配置保留；旧卸载失败中止）**；ET-20-40 | 安装/卸载/更新日志 + 卸载/更新前后快照 diff | CI job `gate-e/ge02-7`（含 D180 更新场景） | 编辑器评审 + 项目负责人 | Windows 不可 waiver；Linux 可按 25 章 waiver 到 1.0 内（D103；阶段后置）（记 §8）；**D180 先卸载后安装不可 waiver** | ⬜ |
| GE-02-8 | **Man-only 收口检查**（E0–E5 全程） | C-14：① `src/` 全 `.man`/`.mans`（0 个其他扩展名）；② `bootstrap/` 仅 mock/probe/夹具/benchmark/tests/scripts（非产品路径），E5 终态 0 文件；③ 产品路径无 `Cargo.toml`/`package.json`/tauri/webview/electron；④ 发布包无 Rust/TS/WebView 核心；⑤ UI 只来自 `man-ui` 发布包 | 扫描输出 + 发布包 manifest + 依赖清单 | CI job `gate-e/man-only` | 编辑器评审 + 项目负责人 | **不可 waiver**（Man-only 是 Gate-E 定义；`tests/`/`scripts/` 夹具例外见 E-03） | ⬜ |

> **2027-01-01 D497/D500 增补（GE-02 编辑器页面验收）**：首期模式编辑页面（EMB/DRV/LIB）与项目中心必须验收：① 页面**独立设计/实现**（非统一界面 + 隐藏/禁用）；② **函数定位条**（27 章；MU-REQ-23/24）每个首期模式页面必备（外加入恢复后的 ISO/APP）；③ 模式外功能**不存在**（无入口/命令/菜单/快捷键/任务模板；不是置灰/隐藏）；④ 模式内允许但未实现能力置灰+原因。**D500 两级验收**：**Gate-E 只验“编辑器核心 + 项目中心 + EMB/DRV/LIB 页面级交付”**（独立页面、定位条、功能隔离、基础编辑/导航/诊断）；不把依赖未就绪的 BSP/驱动库硬塞进 Gate-E；**DM-EMB/DM-DRV 完整运行/调试/打包验收在 Gate-E 后依赖就绪时进行，不阻塞 Gate-E**；ISO/APP 首期不在向导/项目中心展示入口；D95 可选 post-Gate-E，不计入首期/DM-EMB 核心验收。验收证据随 GE-02 提交（页面/版本/命令/截图/日志）；不新增 Gate、不改 GE-01..04 定义与 E0–E5 编号；不伪造证据。

---

## 3. GE-03 ET-20 验收（登记到 18 章 + 19 发布门）

> 决定书要求：ET-20 登记到 **18 章**（含命令/证据/签核列），并覆盖 **19 章发布门**。18/19 章为同批改稿文件，本节只定义判定，不复述其正文。

| # | 判定 | 命令/API | 产物 | CI 证据 | 签核人 | 降级/waiver 规则 | 状态 |
|---|---|---|---|---|---|---|---|
| GE-03-1 | ET-20 登记齐全（18 章） | C-15：从 20 章 §6 抽取全部 `ET-20-##`，与 18 章登记表做集合 diff = 空；18 章每行必须有命令/证据/签核人列 | 18 章更新 diff + 对照表 | CI job `gate-e/ge03-1`（文档检查脚本） | 契约对接人 + 编辑器评审 | 不可 waiver（GE-03 定义） | ⬜ |
| GE-03-2 | ET-20 逐条证据 | C-16：证据包中每条 ET-20-## 有命令输出/CI 日志/必要截图；性能类证据按语言 GAP-13 方法学（真实负载，不用微基准充数） | `dist\out\gate-e\<date>\et20\` 证据包 + 索引 | CI job `gate-e/ge03-2` | 编辑器评审（逐条按实现者回避） | 性能/预览类可 waiver（逐条登记 §8）；功能正确性不可 waiver | ⬜ |
| GE-03-3 | 19 章发布门 | C-17：发布门每条有证据：签名或 **D48 waiver**、SHA256/SBOM、`lanc doctor --json`（D16 自校验）0 errors、插件负例（C-22）、离线/无遥测（0 外连） | 发布门证据表 + SHA256SUMS + SPDX SBOM + 网络日志 | CI job `gate-e/ge03-3`（release） | 安全评审 + 项目负责人 | 签名按 D48 = 明确 waiver（**不得写“已签名/受信任”**）；完整性/SBOM/无遥测不可 waiver | ⬜ |
| GE-03-4 | LSP 能力矩阵与语言 14/22 章一致 | C-18：快照 `lsp.capabilities` 与语言 14 章 §3.5.1 + 22 章 GAP-21 状态逐项对照 | 对照表（支持/未支持逐项） | CI job `gate-e/ge03-4` | 契约对接人 | **GAP-21 未支持项写“未支持”不算违约**；宣称支持 = 失败；不得自造语言智能 | ⬜ |
| GE-03-5 | DAP 边界登记与语言 12/14 章一致 | C-19：12 章必须写“Windows x64 行断点/单帧/寄存器；局部变量/多帧/pause/Linux 无” | 12 章段落 diff + 对照记录 | CI job `gate-e/ge03-5`（文档检查） | 契约对接人 | 不可 waiver（边界必须写） | ⬜ |
| GE-03-6 | 崩溃隔离 / 无遥测 / 默认离线 | C-11（崩溃隔离）+ C-17（网络 0 外连）+ 源码扫描遥测端点 | 崩溃重启日志 + 网络日志 + 扫描结果 | CI job `gate-e/ge03-6` | 安全评审 | 无遥测/离线不可 waiver（HC-11） | ⬜ |

---

## 4. GE-04 库项目 dogfood（D500；Gate-E）

> **2027-01-01 D500（用户批准）**：GE-04 从“R2 编辑 R3 + 裸机调试闭环”改为**库项目 dogfood**：用 Gate-E 专用库工程或 `dogfood/editor-core` 等价库工程，在 **LIB 模式**打开/编辑/诊断/构建/库测试/文档；按现有 harness，不造假（无 `lanc test`，不虚构测试命令）。**R3 内核/QEMU/panic/串口/裸机 DAP 移出 Gate-E，随 ISO 模式恢复时验收（ISO-revival），不阻塞 Gate-E**；原 R3 相关证据保留为历史/ISO-revival（见 §4.1），不删除、不改写历史。**“写最小 Man 服务/应用并在 Pure 上运行”仍属 Gate-S（GS-05），不在 Gate-E 判定。**

| # | 判定 | 命令/API | 产物 | CI 证据 | 签核人 | 降级/waiver 规则 | 状态 |
|---|---|---|---|---|---|---|---|
| GE-04-1 | LIB 模式打开/编辑/诊断库项目 dogfood | C-20：Man 编辑器（E2 起可用版本）以 LIB 模式打开 Gate-E 专用库工程或 `dogfood/editor-core` 等价库工程；编辑并保存；`lanc build` 成功；Problems 对库代码给出诊断并可跳转；库页面含定位条且无运行应用/ISO/驱动入口 | 操作录屏/截图（辅助）+ 构建日志 + 诊断/文件 diff + 页面/命令清单 | CI job `gate-e/ge04-1`（E2E） | 编辑器评审 + 语言契约负责人 | 专用库工程不可用 → 用 `dogfood/editor-core` 等价库工程并记录；**不得降级为“能打开文件”**；不得用宿主应用工程/内核工程冒充库 dogfood | ⬜ |
| GE-04-2 | LIB 库测试 + 文档 | C-21：按现有外部 harness 运行库测试（无 `lanc test`，不得虚构）；`lanc doc` 生成库文档；记录实际命令/退出码/输出 | harness 日志 + 库测试结果 + 文档产物 + 命令清单 | CI job `gate-e/ge04-2` | 编辑器评审 + 语言契约负责人 | 若库测试 harness 暂不可用 → 以现有可运行测试路径替代并登记缺口/waiver；**不得把“跑通样例/文档生成”当库测试通过** | ⬜ |
| GE-04-3 | LIB 页面级验收（独立页面/定位条/功能隔离） | 按 GE-02 页面级验收（D497/D500）：LIB 页面含函数定位条（27 章；MU-REQ-23/24）；不出现可执行/运行应用/应用调试/ISO 打包/固件/驱动库生成；页面/命令/菜单/任务模板负例 0 命中 | 页面截图（辅助）+ 页面树/命令/任务/快捷键 diff + 定位条证据 | CI job `gate-e/ge04-3` | 编辑器评审 | 定位条/功能隔离按 D497/D500 为 Gate-E 页面级硬要求；不得用统一页面/隐藏禁用冒充；未满足即不通过 | ⬜ |
| GE-04-4 | 库 dogfood 闭环与诊断一致性 | C-20/C-21：编辑→诊断→构建→库测试/文档闭环；诊断与 `lanc --check --diag-format json` 位置一致；定位条/多标签/实时刷新按 27 章验收 | 闭环日志 + 诊断 diff + 定位条验收记录 | CI job `gate-e/ge04-4` | 编辑器评审 + 语言契约负责人 | 诊断位置不一致不可 waiver；库测试/文档按 GE-04-2 的实际能力记录，不伪造 | ⬜ |
| GE-04-5 | 记录库 dogfood 暴露的缺口 | 逐条记录本次闭环暴露的语言/驱动/调试/UI/定位条缺口（含复现命令），回写 22 章/本章 §8 | `docs/gate-e/gap-report-<date>.md` + 22 章 diff | CI job `gate-e/ge04-5`（文档检查） | 编辑器评审 + 项目负责人 | 不可 waiver | ⬜ |

### 4.1 历史/ISO-revival：原 R3 内核/QEMU/panic/串口/裸机 DAP（**不属 Gate-E 判定；保留证据**）

> 以下为旧 GE-04 的 R3 条款原文摘录，2027-01-01 D500 后**移出 Gate-E**，保留为历史与 **ISO-revival（ISO 模式恢复时）**验收依据；原证据/命令/CI 记录不删除。Gate-E 不以本节任何一项判定；不得把本节旧 R3 结果当 Gate-E 通过证据。

| 原编号 | 原判定（历史/ISO-revival） | 原命令/证据 | 原阶段/备注 |
|---|---|---|---|
| 原 GE-04-1 | R2 编辑器打开 R3 内核工程；编辑并保存；`lanc build --target x86_64-unknown-none` 成功 | C-20（旧）；CI `gate-e/ge04-1`（旧） | **移出 Gate-E**；随 ISO 模式恢复验收；旧 R3 证据保留 |
| 原 GE-04-2 | 编辑→构建→QEMU 启动；串口出现预期标记 | C-12（旧 QEMU）；CI `gate-e/ge04-2`（旧） | **移出 Gate-E**；ISO-revival；原 QEMU/串口证据保留 |
| 原 GE-04-3 | DAP 行断点/单步/寄存器（对 R3 工程）；freestanding 用机器级证据 | C-21（旧）；CI `gate-e/ge04-3`（旧） | **移出 Gate-E**；裸机 DAP/ISO-revival；保留旧 waiver 说明（不宣称源码级） |
| 原 GE-04-4 | 串口/panic 帧面板 | C-12（旧）；CI `gate-e/ge04-4`（旧） | **移出 Gate-E**；ISO-revival；原证据保留 |
| 原 GE-04-5 | 记录语言/驱动/调试缺口（原 R3 闭环） | 旧 gap-report/CI `gate-e/ge04-5`（旧） | **历史/ISO-revival 保留**；新 GE-04-5 改记库 dogfood 缺口，旧记录不删除 |

> 历史口径：GE-04 原对齐 GL-06“R2 编辑 R3”，旧证据与 waiver 记录保留在历史台账/CI；D500 后 Gate-E 的 GL-06 对齐改为“库项目 dogfood”。本节只作 ISO-revival 输入，不改变 D500 的两级验收。

---

## 5. 信任门（TG，与 GE-01..GE-04 并列，不替代其编号）

| # | 判定 | 命令/API | 产物 | CI 证据 | 签核人 | 降级/waiver 规则 | 状态 |
|---|---|---|---|---|---|---|---|
| TG-01 | 签名或明确 waiver | D48：1.0 **不签名** → 必须有项目负责人签核的 waiver + 发布说明写明；同时 C-17 的 SHA256/SBOM 校验通过 | 发布说明（含 waiver 原文）+ SHA256SUMS + SPDX SBOM | CI job `gate-e/tg01` | 项目负责人 | 本项以 waiver 为机制；**无签名不得写“已签名/受信任”** | ⬜ |
| TG-02 | `lanc` 完整性校验 | C-17：`lanc doctor --json`（D16 按 manifest sha256 自校验）0 errors + 篡改负例（改 1 字节 → 必须失败） | doctor JSON + 负例日志 | CI job `gate-e/tg02` | 语言侧契约负责人 | 不可 waiver（D16 已实现） | ⬜ |
| TG-03 | 插件权限 | C-22：v1 不加载第三方插件/不做市场；侧载必须显示来源路径 + 权限 + 未签名警告；越权/崩溃/死循环三负例全拒；OS 强制沙箱或**明确不承诺**（19 章） | 负例日志 + 权限/警告截图 + 19 章条款引用 | CI job `gate-e/tg03` | 安全评审 | 若 v1 关闭插件系统（不加载）→ 以“不承诺 + 负例全拒”为降级证据，登记 §8；**不得假装有沙箱** | ⬜ |

---

## 6. Gate-E 结论与状态

```text
Gate-E = 入口 E-01..E-06 + GE-01..GE-04 + 信任门 TG-01..TG-03
```

- **任一 ⬜ → Gate-E 不得标过**；不得用“编辑器能打开文件”“语言侧能用一半”“带 waiver 所以全绿”替代。
- 当前（2026-12-14）：Gate-L `NOT_PASSED` → **E-01 ⬜ → 其余全部阻塞/⬜**；未进入 Gate-E。
- 通过定义：所有项 ✅，或未过项**全部**登记 §8 waiver 且 waiver 签核齐全；结论写“**Gate-E 通过（含 N 项 waiver，见 §8）**”。
- 结论只能写进**编辑器仓库**状态源 + 本清单 §6；语言仓库 `status/manifest.json` 的 `gate_e` 字段由语言侧维护，编辑器**不得自改**。
- 签核：语言侧契约负责人（入口/契约项）+ 编辑器评审（实现项）+ 安全评审（信任门）+ 项目负责人（最终结论）；**实现者/被验项本人不得签该项**。

---

## 7. 证据与签核格式（可执行）

### 7.1 证据包结构

```text
dist/out/gate-e/<date>/
  commands.txt        # 本节 C-xx 命令的逐条实际执行命令 + 时间 + 执行人
  ci-urls.txt         # 每个 CI job 的运行记录标识/URL
  artifacts/          # 可执行文件/镜像/日志/截图（截图只作辅助）
  hashes.txt          # 产物 sha256（与 sha256 文件对应）
  signoff.md          # §7.3 签核表
```

### 7.2 命令清单（C-xx）

```powershell
# C-01 Gate-L（当前输出 NOT_PASSED → exit 1）
$m = Get-Content '..\Man语言开发\status\manifest.json' -Raw | ConvertFrom-Json
if ($m.gates.gate_l -ieq 'passed') { exit 0 } else { exit 1 }

# C-02 契约锁定（计划脚本）
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\gen-editor-contracts.ps1 -Check
lanc --version
lanc env --json

# C-03 bootstrap 边界（E0–E4 只允许 bootstrap\tests\ / scripts\ / mocks\ / probes\ / fixtures\ / bench\；E5 终态 0 行）
Get-ChildItem bootstrap -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }

# C-04 契约快照 CI diff
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\gen-editor-contracts.ps1 -Check
git diff --exit-code -- contracts/

# C-05 man-ui headless（U0/U1/U2；计划命令，U1/U2 开工后落地）
cd ..\Man应用ui库
lanc build tests\headless\core.man -o dist\out\ui-core.exe; .\dist\out\ui-core.exe
lanc build tests\headless\text.man -o dist\out\ui-text.exe; .\dist\out\ui-text.exe

# C-06 man-ui 发布包消费样例
cd ..\Man编辑器开发
lanc build tests\gate-e\ge01_consumer.man -o dist\out\gate-e\ge01_consumer.exe
.\dist\out\gate-e\ge01_consumer.exe   # 退出码 0 = 能消费 man-ui 发布包

# C-07 host backend / E5 GUI 启动自检（Windows；Linux 同命令在 CI runner 跑）
lanc build src\main.man -o dist\out\e0\manide.exe
.\dist\out\e0\manide.exe --selftest

# C-08 E0 headless 协议壳（真实 spawn CLI/LSP）
lanc build src\main.man -o dist\out\e0\manide.exe
.\dist\out\e0\manide.exe --headless --fixtures tests\gate-e\fixtures\e0

# C-09 E1/E4 外部 harness（无 lanc test，测试走仓库脚本）
powershell -NoProfile -ExecutionPolicy Bypass -File tests\gate-e\run-e1.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tests\gate-e\run-e4.ps1

# C-10 E2 闭环
lanc build examples\ret42.man -o dist\out\e2\ret42.exe
lanc run examples\ret42.man                    # 退出码 42
lanc fmt --check src\main.man                  # 0=已格式化
powershell -NoProfile -ExecutionPolicy Bypass -File tests\gate-e\run-e2.ps1

# C-11 E3 DAP（仅 Windows x64）
powershell -NoProfile -ExecutionPolicy Bypass -File tests\gate-e\run-e3.ps1

# C-12 QEMU 启动/串口（ISO-revival/历史；D500 起不属 Gate-E）
lanc build --target x86_64-unknown-none --boot-image examples\kernel.man -o dist\out\e3\boot.elf
qemu-system-x86_64 -kernel dist\out\e3\boot.elf -serial file:dist\out\e3\serial.log -display none -no-reboot

# C-13 安装/卸载（干净 Windows VM + Linux 容器）
powershell -NoProfile -ExecutionPolicy Bypass -File dist\windows\install.ps1
sh dist/linux/install.sh
# 安装→打开→LSP 诊断→构建→运行→卸载；卸载后快照与安装前逐项一致
# D180 更新：安装旧版→安装新版（先卸载旧版→安装新版；禁止覆盖安装；旧文件/旧注册/旧关联清空；用户工程/配置保留）

# C-14 Man-only 扫描（GE-01-6 / GE-02-8）
Get-ChildItem src -Recurse -File | Where-Object { $_.Extension -notin '.man','.mans' }
Get-ChildItem bootstrap -Recurse -File -ErrorAction SilentlyContinue
Select-String -Path (Get-ChildItem src,tests,scripts -Recurse -File) -Pattern 'Cargo\.toml|package\.json|tauri|webview|electron'
Get-ChildItem dist\out -Recurse -File | Where-Object { $_.Extension -in '.rs','.ts','.tsx','.js' }
Get-ChildItem dist\out -Recurse -File | Select-String -Pattern 'WebView2|WebKitGTK'

# C-15 ET-20 登记对照（18 章 vs 20 章 §6）
$src = Select-String -Path '20-路线图与里程碑E0-E5.md' -Pattern 'ET-20-\d{2}' -AllMatches | ForEach-Object { $_.Matches.Value } | Sort-Object -Unique
$dst = Select-String -Path '18-测试策略与验收.md' -Pattern 'ET-20-\d{2}' -AllMatches | ForEach-Object { $_.Matches.Value } | Sort-Object -Unique
Compare-Object $src $dst   # 必须为空

# C-16 证据包检查（计划脚本）
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\check-gate-e-evidence.ps1 -Bundle dist\out\gate-e\<date>

# C-17 发布门 / 完整性
lanc doctor --json
Get-FileHash dist\out\man-lang-*.zip -Algorithm SHA256
sha256sum -c SHA256SUMS
Get-ChildItem dist\out\*.spdx.json
# 离线/无遥测：CI 防火墙/代理日志跑一次启动+编辑+构建，断言 0 外连

# C-18 LSP 能力对照
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\gen-editor-contracts.ps1 -Check
# 对照 contracts/editor-contracts.json 的 lsp.capabilities 与语言 14 章 §3.5.1 + 22 章 GAP-21

# C-19 DAP 边界文档对照
Select-String -Path '12-DAP调试客户端.md' -Pattern 'Windows x64|单帧|局部变量|多帧|pause|Linux'

# C-20 库项目 dogfood（D500；LIB 模式）：打开 + 编辑 + 诊断 + 构建
# 工程：Gate-E 专用库工程或 dogfood/editor-core 等价库工程（不伪造；记录实际路径/版本）
lanc build        # 库项目构建；编辑器 E2E：打开工程→改一行→保存→诊断→构建
# 旧 R3 命令（历史/ISO-revival；不属 Gate-E，保留不删）：
# lanc build --target x86_64-unknown-none

# C-21 库测试 + 文档（D500；按现有外部 harness；无 lanc test，不虚构）
powershell -NoProfile -ExecutionPolicy Bypass -File tests\gate-e\run-lib-dogfood.ps1   # 若尚无此脚本，按现有 harness 等价执行并登记实际命令
lanc doc --out dist\out\gate-e\libdoc <库工程入口文件>
# 旧 R3 调试命令（历史/ISO-revival；不属 Gate-E，保留不删）：
# powershell -NoProfile -ExecutionPolicy Bypass -File tests\gate-e\run-e3-r3.ps1

# C-22 插件负例（越权/崩溃/死循环 + 侧载警告）
powershell -NoProfile -ExecutionPolicy Bypass -File tests\gate-e\run-plugins.ps1
```

### 7.3 签核表模板

| 项号 | 判定 | 签核人/角色 | 日期 | 证据引用（CI job / 产物 sha256） | 结论 |
|---|---|---|---|---|---|
| （示例行仅说明格式） | E-01 | 语言侧契约负责人 | — | — | ⬜ |

### 7.4 禁止事项

1. **不得自证**：实现者不得签自己实现的项；AI 不得自签；不得用本轮改稿的“文档一致性”当功能证据。
2. **不得用主观措辞**：“看起来正常”“应该可以”“差不多”等一律改为“命令 C-xx exit 0 + 产物 sha256 + CI job 绿”。
3. **不得用截图替代命令输出**：截图只作辅助，证据主体是命令日志/CI 记录/哈希。
4. **不得缺 CI 证据**：本地手跑不算；必须能在 CI 复现（QEMU/干净 VM 类除外，需记录环境与哈希）。
5. **不得把 mock 当真实**：mock 只允许在 `tests/`/`scripts/`，报告标 `mode: mock|real`；产品路径只调真 `lanc`。

---

## 8. Waiver 登记表（Gate-E 通过时必须为空或全部签核）

| W-# | 适用项 | 理由 | 降级行为（用户可见） | 到期/解除条件 | 签核人 | 状态 |
|---|---|---|---|---|---|---|
| （当前无） | — | Gate-L 未过，未进入 Gate-E，尚无 waiver | — | — | — | — |

> 追加 waiver 时必须同时更新：本表 + §6 结论的 waiver 计数 + 对应项状态说明；未登记的降级 = 未通过。
>
> **D500 GAP-11 限时 waiver 规则（E-05）**：仅允许 E0–E1 阶段登记；须证明全量同步路径仍达性能门（诊断 p95 <200ms/相关 EP）；到期条件固定为 **E2 前必须关闭**；登记必须写 `W-GAP11-##`、到期条件、降级行为与签核；**GAP-21/GAP-22 为 Gate-E 入口硬条件，不可 waiver**。E2 起 GAP-11 未关闭即 Gate-E 失败。Gate-L 清单不改。
