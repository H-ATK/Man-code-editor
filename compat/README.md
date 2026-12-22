# `compat/` — 兼容层源码隔离区（D93）

> 本目录只放**可选的兼容层**；核心源码：编辑器核心/工作台源码（如 `src/`、`crates/`）。
> 用户 2026-12-22 决定：主线核心完成后，在 1.0 周期内尽量把兼容做到最大；**兼容源码必须分开放**，便于区分“核心”与“兼容”。

## 目录规则

- **一个兼容项 = 一个顶层目录**：`compat/<name>/`（例：编辑器相关兼容层（旧格式/宿主平台/第三方集成等）；硬件目标/BSP 可用 `compat/<vendor>-<chip>/`，第三方 SDK 用 `compat/<sdk>/`，旧格式用 `compat/legacy-<feature>/`）；
- 每个兼容项目录必须有 `README.md`：类型、状态（planned/partial/supported/blocked）、支持矩阵、QEMU/真机证据、构建开关、移除边界、依赖/许可；
- 第三方源码放 `compat/<item>/third_party/`，保留原许可证；
- 禁止把厂商/板卡/平台/兼容特判写进核心源码；核心只允许加**通用扩展点**并配通用测试；
- 默认构建/发布**不编译** `compat/`；通过 target/feature/显式开关 opt-in；
- 移除兼容 = 删除对应 `compat/<item>/` + 关闭开关，不得牵动核心；
- 未实现/未验证的项只能标 `planned`/`partial`，不得标 `supported`。

## 当前状态

**尚无可运行兼容层**（计划阶段）。兼容批次按 D93 排在主线核心之后、1.0/BOMB-01 前；总规则与候选见 `Man语言开发/设计文档/19-风险登记册与决策记录.md` §4.16 D93 与 `Man语言开发/compat/README.md`。


## D94/D95 增补（2026-12-22 用户批准）

- **D94（跨仓）**：32/64 位多架构兼容的可移植 AOT（`portable-aot`/`fat-binary`/`portable-vm`）主体在语言仓 `compat/`；编辑器侧只做目标/板卡 profile 选择、输出目录/胖包展示，不写编译器后端。
- **`embedded-flash/`（D95，本仓）**：编辑器嵌入式模式的引导式烧录助手（probe/板卡选择、只读识别、容量/保护/自检/烧录/校验/外部二进制高级模式）；**只做客户端/工作流**；板卡 profile、probe 驱动、烧录算法、BSP 放嵌入式驱动/BSP 仓；编辑器/UI core 不写厂商烧录逻辑。
- 当前状态：`embedded-flash` = planned/未实现；post-Gate-E；细节见语言 19 §4.18、本仓 26.4.3、22 ED-61、13 §8.1.1。

## D97 增补（2026-12-22 用户批准：五模式/目标能力/库使用矩阵与负例测试）

- `compat/embedded-flash` 等 compat 项必须声明 `supported_modes`/`supported_targets`（仅 32/64）/`requires`；未声明默认不允许任何模式；不得成为绕过模式/目标/库限制的通道。
- 典型负例：compat 项缺失元数据、模式不支持仍导入、嵌入使用 app-only compat、默认运行时翻译/VM 回退、D95 未识别/容量不足仍烧、8/16 → 拒绝；与 26.10 D97-N01..N24 一起验收。
- 当前全部 planned/README 占位；D97 未落地前不得宣称“模式隔离已保证”。

