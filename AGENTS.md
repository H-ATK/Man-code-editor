# AGENTS.md — Man 编辑器（man-ide）

> **D102（2026-12-22 用户计划校准：1.0 覆盖语言设计清单全部项/全部线路；主线先、其他后）**：**1.0 完整交付 = Gate-L 核心 + 全部设计清单线路/产品线**（含嵌入式、编辑器、Pure/PC、UI/驱动、服务器完整栈 GAP-27、Man-App、N/MR/CC/UX、H4 等原 1.x 规划项）；**不推 1.x、缺一项不算 1.0**；**D96 的“服务器 1.x/不进 1.0”与 D101 的“产品线不纳入 1.0”条款由 D102 覆盖**；**主线核心先、其他线路后**（不抢 P0/资源；D72 阶段不变；修复 AI 支线排在主线后）；不新增 Gate/语法，不改 D90/测试，BOMB-01 既有清单不变；仍排除宏/L10、GPU/W2/原生游戏、P5/W3、完整 U5、认证等后-BOMB/非目标；当前主线暂停 B3-R20、修复 AI 待命；详见 19 §4.25。

> **D101（2026-12-22 用户计划：1.0 完成语言设计清单全部线路；主线先、支线后）**：**1.0 = Gate-L 核心 + 语言设计清单全部主线/支线**；支线不推给 1.x；D93/D94/D97/D98/D99、待修/工具链/文档/测试/CI/打包均属 1.0；缺一项不算 1.0；**先完成主线核心，再做支线**（支线不得提前抢 P0；修复 AI 支线排在主线核心完成之后；恢复并行需用户明确）；不新增 Gate/不改 D90/语法/测试/BOMB must；**D102 校准：产品/平台线（编辑器/Pure/嵌入式/D95/服务器完整栈等）也纳入 1.0**（阶段按 D72/D96；BOMB-01 既有清单不变）；当前主线暂停 B3-R20、修复 AI 待命；详见 19 §4.24。

> **D100（2026-12-22 用户决定：Android native `.so`/JNI/NDK target 彻底取消）**：Android native target/`.so`/`--crate-type cdylib`/`#[jni]`/JNI/NDK/Bionic/Android App 打包验收全部取消；已从设计/规划/清单/当前验收/CI/TODO 移除；**不进 1.0/Gate-L/GL-11/1.x；不新开 Gate/语法；不得恢复/排期/测试/写回 Android `.so`/JNI**；历史记录仅历史；恢复需用户新决定；C ABI/WASM/RZ/VM 不变；D98 `.manpkg` 不是 `.so`；详见语言 19 §4.23。

> **D98/D99（2026-12-22 用户批准：单文件库包 `.manpkg` + 全量验证/模式强制）**：UI/驱动/库发布 = **单文件 `.manpkg`**（源码/IR + 可选目标静态对象 + manifest/签名/SBOM；不是文件夹/通用 `.so`；静态链接；源码仓不提交构建产物；发 Releases/registry）；**安装/编译/链接强制**：签名/哈希/整包内容（所有模块/依赖，不只样例/被调用函数）/预编译符号/ABI/target/模式/禁用 API/宿主 libc/CRT/动态库；编辑器只是前端，包管理器/编译器/链接器/CI 同规则；**“跑一遍库”只作补充、不是主验证**；**不是 Gate-L/Gate-E must、不新开 Gate、不改语言语法**；当前无 `.manpkg`/验证器/registry；详见语言 19 §4.21/§4.22、14 §3.7.6/§3.7.7、24 §5.7、本仓 26.11/26.10。

> **D97（2026-12-22 用户批准：五模式/目标能力/库使用矩阵 + 负例测试）**：模式隔离不靠自觉/目录；项目 mode 锁定 + 库 `kind`/`supported_modes`/`requires` + 目标 profile（`platform`/`modes`/能力）+ 编译器/包管理器/链接器/编辑器/CI 多层强制；嵌入不得误用应用/系统 UI/Pure App SDK/host std/宿主 OS API；目标能力不足/未知/8-16/模式不匹配 fail-closed；负例 D97-N01..N24 见 26.10；**不是新 Gate/Gate-E/Gate-L must、不新增第六模式/语法**；实现按 GL-08/GAP-16/GAP-20/GAP-22 + 五模式；当前未实现、不宣称已保证；详见语言 19 §4.20、24 §5.6、本仓 26.10/26.7.3、compat README。

> **D96（2026-12-22 用户批准：一套语言核心 + PC/嵌入式/服务器三平台分层）**：PC/桌面 = Pure+Man-App（Gate-S/P1–P5）；嵌入式 = post-Gate-E + BSP/驱动/UI + D94/D95；服务器 = 1.0 公共基础（GL-11c async/线程/TLS、GL-08 host std、C ABI/Cap/UserPtr 等）+ **完整 GAP-27，D102 校准纳入 1.0**（不进 Gate-L；BOMB 既有清单不变）。**不新增语法/关键字/方言；不把三平台提前到 Gate-L；不改 D72/D90/ED-53/ED-55；不新开 Gate；不把服务器/嵌入式塞进 1.0 核心**；性能/安全/简洁/易用硬约束；详见语言 19 §4.19、17 §5.4、22 GAP-27、24 §5.5。
>
> **本仓归属**：本仓按 D96 保持五模式（ISO/应用/嵌入式/驱动/库）不变；D95 烧录助手/D94 目标选择只做规划；不新增模式/方言、不把服务器/嵌入式 UI 塞进编辑器核心；服务器 SDK 1.x；不改 Gate-E。

> **D94（2026-12-22 用户批准：32/64 位多架构兼容）**：目标 = 可移植二进制 + 构建期 AOT 翻译官（MIR→C / LLVM / 胖二进制）；仅 32/64 位；不默认运行时机器码翻译；目标 profile（不只架构）解析 fail-closed、不静默回退宿主/VM；不改语言核心/语法；源码 `compat/portable-aot/`、`compat/fat-binary/`、`compat/portable-vm/`；详见语言 19 §4.17、12 §12.4.4-C、24 §5.4、14 §3.8.6。
>
> **D95（2026-12-22 用户批准：编辑器引导式嵌入式烧录助手）**：嵌入式模式 probe-first（先只读识别/板卡 profile，禁止烧测试镜像猜架构）→ 容量/保护/备份 → 目标确认后自检 → 编译/擦测试区/烧录/校验；未知/容量不足 fail-closed；无硬件可编译；未知架构胖包（裸机需选板卡）；外部二进制高级模式不保证；post-Gate-E/非阻塞轨道，非 Gate-E must；编辑器只调 flash service；源码 `compat/embedded-flash/`；详见语言 19 §4.18、26.4.3、13 §8.1.1、22 ED-61。

> **D93（2026-12-22 用户决定：主线优先 + 1.0 兼容最大化 + 兼容隔离/源码分开放）**：本仓库兼容层源码统一放 `compat/<item>/`（**一个兼容项一个顶层目录**），禁止把厂商/板卡/兼容特判混入核心源码；兼容层必须隔离、可选、非 TCB、可卸载、有支持矩阵与真机证据；主线核心完成后、1.0/BOMB-01 前按 D93 集中做 1.0 兼容批次，不推给 1.x；不改核心语义/不加设备特判；总规则见 `Man语言开发/设计文档/19 §4.16`、`Man语言开发/compat/README.md`。

> **许可证（2026-12-21 用户决定）**：本仓库采用 **MIT + NO CLAUDE License（MITNC-1.0；SPDX `LicenseRef-MITNC-1.0`）**，全文见根目录 `LICENSE`：对除 Anthropic, PBC 及其关联方/代表/爬虫/训练评估管线外的所有人保留 MIT 风格权利，并明确排除 Anthropic。**属 source-available，不是 OSI 开源/FSF 自由软件**；此前文档中“MIT/开源”为历史口径，以 `LICENSE` 为准。

> **📢 2026-12-19 设计文档/规划清单已迁入项目仓**：本仓设计文档在 `Man编辑器开发\设计文档\`；应用+编辑器 UI 规划在 `Man应用ui库\docs\Man应用ui库-开发规划清单.md`；驱动规划在 `驱动核心库\docs\驱动库-开发规划清单.md`；旧 Desktop 路径、`workspace/design` 镜像已失效。完整迁移表见 `Man语言开发\AGENTS.md` 顶部公告。

> 你在这个目录里只写**编辑器源码**：`C:\Users\20823\Desktop\Man编辑器开发`。
> 设计依据：`C:\Users\20823\Desktop\Man编辑器开发\设计文档\`（28 个文件：01–26 章 + README + 工程台账；先读 `README.md` 与 `26-项目中心与五种开发模式.md`）。
> **编辑器 UI 库合并（2026-12-19 用户决定，ED-52）**：编辑器 UI 库（控件/工作台组件/编辑器专用控件/MU-REQ-01..22）已合并入**应用开发 UI 库 `Man-ui-application`（本地 `Man应用ui库`）**，需求单一来源 `Man应用ui库/docs/editor-ui-requirements.md`；编辑器仓库只保留编辑器产品/工作台集成，消费该发布包；**不写 UI 库、不另立编辑器 UI 仓、不复制控件**。
>
> **项目中心与五模式（2026-12-19 用户决定，ED-48/ED-49/ED-50/ED-51，必做）**：编辑器必须有主窗口/项目中心（显示/创建项目，AS 风格）；当前五模式 = ISO 开发（ISO/系统镜像，**非 iOS**）、应用开发、嵌入式开发、**驱动开发**、库开发；五者全部必做，不是可选/实验/可删；创建先选模式、一项目一模式、按模式页/库白名单/目标/产物；规则见 26 章（`26-项目中心与五种开发模式.md`），并由编译器/包管理器/打包/CI 强制；实现随 Gate-E/后续，Gate-L 未过不写编辑器代码。**三 UI 仓** app/system/embedded；**四驱动库** core/common/iso/embedded（Pure 专用进 iso；Pure 只留宿主/集成）；driver 模式无 UI；不建 Man-ui-library/Man-driver-pure/空仓（ED-50/ED-51）。

## 🧹 轮末清理测试孤儿进程（强制；2026-12-15 用户要求）

> **每轮结束时必须把测试时启动的孤儿程序关掉**；否则残留进程会持续占用 CPU/GPU/内存。**未清理 = 本轮未完成，不得进入下一轮。**

- **检查**：本轮测试启动的 `lanc`（含 `lanc lsp`/`lanc dap`/`lanc run` 子进程）、编辑器/UI 测试 harness、headless 测试服务、文件监听/调试/串口/日志进程、QEMU（若测试用到）、测试 exe、后台 `powershell`/`cmd`/`sh` 脚本、DSH 后台作业，全部收尾。
- **先查后杀**：
  ```powershell
  Get-CimInstance Win32_Process | Where-Object {
    $_.Name -match '^(lanc|qemu-system)' -or $_.CommandLine -match 'lanc-\d+|man-temp|man-ide|man-editor|target\\debug'
  } | Select-Object ProcessId,ParentProcessId,Name,CreationDate,CommandLine | Format-List
  Get-Process | Sort-Object CPU -Descending | Select-Object -First 10 Id,ProcessName,CPU,StartTime
  ```
  核对命令行/路径/父进程后按 PID 清理：`Stop-Process -Id <pid> -Force`（必要时 `taskkill /PID <pid> /T /F`）；PowerShell 作业 `Get-Job | Stop-Job | Remove-Job`；DSH 后台作业 `job_kill`。
- **禁止**无差别按名杀（`Stop-Process -Name lanc` / `pkill qemu` 等）：会误杀并行 AI、其他项目或用户程序；拿不准先报告 PID/命令行，不杀别人正在跑的测试。
- **测试写法**：不 detach；超时/看门狗；`try/finally` 或 trap 回收子进程树；LSP/DAP 及管道显式关闭；QEMU 超时并回收；临时目录清理；不要用孤儿进程当常驻服务。
- **收尾证据**：轮次汇报写清理前后候选进程数、已杀 PID/名称/原因、确认无本仓库测试孤儿；清不掉就报告并阻塞下一轮。语言仓库 2026-12-15 曾发现 10 个孤儿 `a.out`（`lanc-*` 临时目录）持续占 CPU，已清理。

## 🧭 版本口径与 1.0 范围（2026-12-15，用户明确；D82）

- **当前没有任何已发布版本**；当前开发主线=未来 1.0 本体；1.0 未发布。
- **1.0 语言本体 = Gate-L 全部内容**（1.0 门 + L8 + L9 + L9.5 + GL-08/09/10 + 手册 + dogfood + 契约生成）；**L8/L9/L9.5 是 1.0 必选，不是 1.x 可选**。
- 1.0 **采用承诺**仍只覆盖内核/驱动/裸机；编辑器/Pure/UI 是产品。NLL、宏/L10、完整 std、async 库、服务器、本地 AI、GPU/加速器、认证 = **1.x 可选/非目标**。
- **不可逆核心一次性进 1.0；可选增量不进 1.0**。编辑器 Gate-E 未开始；**Gate-L 未过不写编辑器代码**（D72）。

## 🌐 GitHub 同步（开发期强制，2026-12-12）

- **仓库**：`https://github.com/H-ATK/Man-code-editor.git`（SHA-256 对象格式；不要用 SHA-1 重新 init）。
- **本机网络**：`github.com:443` 被网络阻断，`origin` 已改为 SSH 别名 `gh-man-editor`（`ssh.github.com:443` + deploy key）；**不要改回 HTTPS**。
- 改完源码后运行：`powershell -NoProfile -ExecutionPolicy Bypass -File scripts\github-sync.ps1 -Message "..."`；只推 `main`。
- **只提交**：项目源码（文本）。
- **产物不入库**：用 `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\publish-artifacts.ps1` 发到 GitHub Releases 的滚动 `dev-latest` 预发布（替换附件，不 bump 版本）。
- **不提交**：`dist/out/`、`target/`、`build/`、`node_modules/`、日志/临时文件、密钥、IDE 配置。
- **换行**：`.gitattributes` 统一 LF（`.cmd`/`.bat` 除外）。
- **不打版本 tag、不按每次变动发 Release、不 bump 版本号**（开发期）。
- 推送失败（认证/网络）→ 停下报告；不 force push、不改 remote、不重新 init。

## 📦 语言安装边界（D53）

- LLVM/LLD/std/sysroot 属于 **Man 语言 full 包**；编辑器**不安装、不捆绑** LLVM。
- 编辑器只通过 `lanc` CLI/LSP 接入；找不到 `lanc` 时引导安装语言 full 包，不要求用户单独装 LLVM。


## 🧰 开发工作区（D54）

- 本仓库提交全部源码/文档/测试/脚本/配置；`target/`、`build/`、`dist/out/` 等生成物不入库。
- **非项目文件**：临时测试文档、截图、笔记、一次性脚本、下载/解压内容、备份，一律放 `C:\Users\20823\Desktop\Man本地文件\`（大文件放 `Man大文件`）；**不要往项目目录加无关紧要的东西**。
- **不下载 LLVM**：依赖已安装的 Man 语言 full 包（含私有 LLVM/LLD）；运行 `环境准备\检查环境.ps1` 检查 `lanc`。
- 本仓库不需要大文件下载脚本；需要编译器时先装 Man，找不到 `lanc` 就停下报告。
## 🧠 编译器主从（D55）

- **主力/官方编译器 = stage0**：Man 语言 `lanc`（Rust `crates/`）；本项目的构建、编辑器、发布只认它。
- **自编译 = 秀肌肉/验证**：Man 写的 bootstrap 编译器只用于证明 Man 能自编译、固定点一致、暴露语言缺陷；**不得替换 `lanc`、不得作为默认**，产物不入库。
- 新关键字/特性先由 Man 语言 stage0 提供；本项目不自行改编译器。
- **规则同步**：改完本文件立即运行 `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\同步AI规则.ps1`。
## 📚 设计文档位置

- 编辑器设计文档：`C:\Users\20823\Desktop\Man编辑器开发\设计文档\`（28 个文件：01–26 章 + README + 工程台账；先读 `README.md` 与 `26-项目中心与五种开发模式.md`）
- 系统设计文档：`C:\Users\20823\Desktop\Pure系统开发\设计文档\系统设计路径.md`（暂不重构，只有原文件）
- 应用+编辑器 UI 库开发清单：`C:\Users\20823\Desktop\Man应用ui库\docs\Man应用ui库-开发规划清单.md`（编辑器 UI 已合并；编辑器只提 `MU-REQ`/集成，不写 UI 源码/不复制控件）；需求单一来源 `Man应用ui库\docs\editor-ui-requirements.md`；系统 UI 另仓 `Man-ui-pure-system`（`pure系统ui库`）、嵌入式 UI 另仓 `Man-ui-embedded`（`embedded系统ui库`），均不属于编辑器
- 两边文档分别维护，不要混放；编辑器只读系统文档里的四产品边界/U 轨道。

## 硬规则

1. **最终实现语言是 Man。** Rust/TypeScript/Tauri 只能放 `bootstrap/`，只做引导壳/协议原型；E5 必须用 Man 重写核心+UI。
2. **源码边界**：只改本目录。不要写 `Man语言开发/`、`Man应用ui库/`、`Pure系统开发/`、`Man-测试`。
3. **跨平台**：Windows/Linux 都要能构建/运行；最后出 EXE/MSI/deb/rpm/tar；macOS 不做。不要写死某个 OS 的路径/快捷键/换行。
4. **编译器进程隔离**：只通过 `lanc`/`lanc lsp`/`lanc dap`；不 import 编译器 crate，不读 AST，不共享内存。
5. **UI 依赖**：应用+编辑器 UI 库 `Man-ui-application`（本地 `Man应用ui库/`，U1/U2；编辑器 UI 已合并）；编辑器只依赖其发布物，不写该目录、不复制源码；系统 UI 库 `Man-ui-pure-system`、嵌入式 UI 库 `Man-ui-embedded` 均另仓，编辑器不消费。
6. **Android**：只支持调用 `lanc` 构建 `.so` target；不生成 Gradle/CMake/JNI/jniLibs/AAR/Android Studio 工程。
7. **不复制源码**：不用 submodule/junction/`../` 路径依赖另一个产品。
8. **缺能力就停**：L8/L9 未实现时，登记到语言路径，不要换语言绕过。

## 开工前

```powershell
Get-Location
# 必须是 C:\Users\20823\Desktop\Man编辑器开发
```

- 读 `Man编辑器开发\设计文档\README.md` 与 `26-项目中心与五种开发模式.md`。
- 确认 `lanc` 版本和 `man-ui` 版本。
- 只用编辑工具改源码。

## 交付说明

- 哪些文件是 Man；
- 哪些是 `bootstrap/` 临时文件；
- 依赖的 `lanc`/`man-ui` 版本；
- E5 替换计划。
