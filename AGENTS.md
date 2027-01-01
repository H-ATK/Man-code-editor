# AGENTS.md — Man 编辑器（man-ide）

> **2026-12-24 D179/D180（用户）**：当前开发范围 = **语言设计清单 + 编辑器开发清单**；**Pure 最后阶段且当前搁置（D503）**；编辑器已纳入当前范围（设计/清单/安装更新要求可更新；**Gate-L 未过不写编辑器实现**，Gate-E 按门序）。
>
> **2027-01-01 D497/D326（用户）**：语言设计清单全量不变；顺序（D503 更新）**语言→编辑器→四驱动库→嵌入式通用内核→Pure（最后阶段，当前搁置）**；**每个开发路径的编辑器页面独立设计、独立重写**（不是统一界面；仅真正可复用组件/基础设施复用）；**模式外功能必须不存在**（不是隐藏/禁用/灰显）；**函数定位条每个编辑器页面必备（27 章）**；首期页面 EMB/DRV/LIB + 项目中心（ISO/APP 设计保留、暂缓）。Gate-L 未过不写实现。**D180**：编辑器与语言工具链更新统一“先卸载旧版，再安装新版”，禁止覆盖安装（16 章 §3.3.1/§3.3.2/§3.3.5、24 章 GE-02-7/C-13、GAP-35）。Gate-L NOT PASSED、1.0 未完成、无发布、P0 不 waiver、L2。
>
> **2027-01-01 D500（用户批准 D498 建议，编辑器侧落盘）**：**两级验收**——Gate-E = 编辑器核心 + 项目中心 + EMB/DRV/LIB **页面级交付**（独立页面、定位条、功能隔离、基础编辑/导航/诊断；不把依赖未就绪的 BSP/驱动库硬塞进 Gate-E）；DM-EMB/DM-DRV 完整运行/调试/打包验收 post-Gate-E、不阻塞 Gate-E；ISO/APP 首期不在向导/项目中心展示入口（设计保留、恢复后启用）；**D95 可选 post-Gate-E，不计入首期/DM-EMB 核心验收**。**无模式文档页（单文件，26.2.4）**：仅通用编辑/诊断/搜索/定位条，不出现构建/运行/调试/打包/驱动/UI/ISO；不能当项目构建，显式转项目并选模式才进入项目。**GE-04 改库项目 dogfood**（LIB 打开/编辑/诊断/构建/库测试/文档；R3 内核/QEMU/panic/串口/裸机 DAP 移出 Gate-E，随 ISO 恢复验收；旧证据保留历史/ISO-revival）。**定位条默认**：代码区右侧、滚动条/minimap 左侧；竖条 12px、块间隙 2px、块高 4–64px；橙色独立 token `ui.locator.fn.bg`（浅 `#D97706`/深 `#FBBF24` 初值，U2 对比度验收）；切标签关闭独立窗口；嵌套独立词法扫描；Wayland 允许独立窗口但置顶/位置记忆依合成器（Windows/X11 完整验收，不因 Wayland 阻塞 Gate-E）。**A5**：GAP-21/GAP-22 为 Gate-E 入口硬条件；GAP-11 仅 E0–E1 限时 waiver（全量同步仍达性能门），E2 前必须关闭。**A6/D94（D503 更新）**：不阻塞 Gate-L/Gate-E，Gate-E 后与四驱动库/嵌入式内核并行（**不依赖 Pure；Pure 最后阶段且当前搁置**），BOMB-01 前完成（BOMB-01 在 Pure 完成后，D503）。Gate-L 清单不改；Gate-L 未过不写实现、不伪造证据。
>
> **2027-01-01 D503（用户）**：**路线**：语言→编辑器→四驱动库→嵌入式通用内核→**Pure（最后阶段，当前搁置）**；**Man-App 暂搁置**（范围保留、不删，许可 MITNC-1.0）；**BOMB-01 在 Pure 完成后**；不新增 Gate；Gate-L/1.0 语言清单不改；不写实现。**许可**：非 Pure（语言/编辑器/三 UI/四驱动/嵌入式通用内核）**全部可商用+公开源码，继续 MITNC-1.0**（反 Anthropic/Claude；source-available，**非 OSI**，对外不称 OSI 开源）；**Pure 恢复时源码公开但禁止商用**（D505：计划 PolyForm Noncommercial 1.0.0 + 反 Anthropic/Claude 附加条款的单独许可；文本恢复前定稿；当前不改 LICENSE；仍非 OSI）；Man-App 暂搁置、许可 MITNC-1.0。编辑器/三 UI/四驱动均属非 Pure。**D500 的“Pure 并行/BOMB 时序”按本条更新（不与 Pure 并行；BOMB 在 Pure 后）**；D500 两级验收/GE-04 库 dogfood/无模式文档页/定位条保持。
>
> **2027-01-01 D505（用户，最终许可/内核定稿）**：**许可**：**除 Pure 外全部 MITNC-1.0**（可商用+公开源码；排除 Anthropic/Claude；source-available，非 OSI，对外不称 OSI 开源）；**本仓/三 UI/四驱动/嵌入式内核/Man-App 均 MITNC-1.0**。**Pure 恢复时**源码公开但禁止商用，计划 **PolyForm Noncommercial 1.0.0 + 反 Anthropic/Claude 附加条款**的单独许可（具体文本恢复前定稿；当前不改 LICENSE；仍非 OSI）。**Man-App** 仍暂搁置、许可 MITNC-1.0；待 Pure 恢复时/后按其定位恢复；与 Pure 结合遵守 Pure 非商用；BOMB-01 在 Pure 后。**Man 嵌入式通用内核（Man Embedded Kernel）**：计划仓库 `Man-embedded-kernel`（**K0 时建仓，不早于四驱动库；当前不建仓/不写实现**）；**K0–K3 为里程碑（非 Gate）**，四驱动库后、Pure 前，作为 1.0/BOMB 嵌入式主产品线；**K1 = QEMU riscv32 virt + STM32F407G-DISC1**；**K2 = ESP32-C6-DevKitC-1 + I2C/SPI**；**K1 后公开源码/示例/移植指南（MITNC）**，二进制/Release 仍不发布（1.0 全流程+用户明确批准）；与 Pure 独立、非克隆，复用驱动库/PlatformSpec/C ABI/可选嵌入式 UI。不写实现/不改 Gate/不改语言清单。


> 许可证（D503/D505）：本仓/编辑器属**非 Pure**，沿用 **MITNC-1.0（MIT + NO CLAUDE，SPDX `LicenseRef-MITNC-1.0`）**，见根目录 `LICENSE`；**可商用+公开源码；source-available，非 OSI 开源；排除 Anthropic/Claude；对外不称 OSI 开源**。**除 Pure 外全部 MITNC-1.0（含 Man-App/四驱动/嵌入式内核/三 UI）**。**Pure 恢复时源码公开但禁止商用**（计划 PolyForm Noncommercial 1.0.0 + 反 Anthropic/Claude 附加条款；文本恢复前定稿；当前不改 LICENSE；仍非 OSI）；Man-App 仍暂搁置、许可 MITNC-1.0。
> **共享规则看 `Man语言开发/AGENTS.md`；决策看 `Man语言开发/设计文档/19`；当前状态看 `Man语言开发/HANDOFF.md`。本文件只写本仓职责/边界/专属规则，不重复全局 D 通知。**
> **D103（2026-12-22）**：1.0 完整交付 = Gate-L + 全部设计清单项；无排除项；主线先、其他后；BOMB-01 既有清单不变；硬平台边界保留。**Android 相关设计/清单已删除，不得恢复 Android target/JNI/NDK/`.so`/`cdylib`。**
> **通用纪律**：只写本仓；共享文件/提交前抢 `C:\Users\20823\Desktop\Man本地文件\ai-write.lock`；只 add 自己的文件，不 `git add -A`，不提交他人 WIP；不 force/reset/clean；只推 `main`；不打 tag/不 bump 版本；轮末只清自己启动的进程/孤儿（按 PID/命令行，不全局按名杀）；Gate 未过只写设计/契约，不写实现。

## 本仓职责
- 编辑器产品/工作台源码与设计（不写 UI 库、不写编译器/Pure/驱动核心）。
- **阶段**：Gate-E；当前无实现。Gate-L 未过不写编辑器代码。

## 硬规则
1. 五模式 ISO/应用/嵌入式/驱动/库设计全部必做（首期页面按 D326 为 EMB/DRV/LIB + 项目中心；ISO/APP 暂缓、设计保留）；各路径编辑器页面独立重写、不是统一界面；模式外功能必须不存在；函数定位条每个编辑器页面必备（27 章）；E0 起全部 Man；UI 需求单一来源 `Man应用ui库/docs/editor-ui-requirements.md`（编辑器 UI 已并入应用 UI 库，ED-52）；不另立编辑器 UI 仓。
2. 不做 Android target/JNI/NDK/cdylib；Android Studio 风格/主题/快捷键仅 IDE 视觉交互参照。
3. D95 烧录助手：先只读 probe，不烧测试镜像猜架构；post-Gate-E；编辑器只调 flash service。D94 target 选择/D97 模式过滤按规划。
4. D98/D99：编辑器只消费 `.manpkg`，按 mode/target/签名/整包验证结果过滤/阻止；不复制库源码、不加载 `.so`；D99 负例 D99-N01..N12。
5. Gate-E 顺序 U0→U1→U2（含 E0 P0 MU-REQ）→E0；完整 U5 按 D103 纳入 1.0、排在 Gate-E 后；E5 只验最小 a11y。
6. 设计文档 `设计文档/`（先读 README、26/27 章）；GitHub `H-ATK/Man-code-editor`（SSH `gh-man-editor`）；只读/写本仓。

## 开工前
- 读 `Man语言开发/AGENTS.md`、`HANDOFF.md`、本仓 README/规划；确认当前阶段与边界；只写本仓。
