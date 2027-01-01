# Man-code-editor

> **📢 2026-12-19 设计文档/规划清单已迁入项目仓**：本仓设计文档在 `Man编辑器开发\设计文档\`；应用+编辑器 UI 规划在 `Man应用ui库\docs\Man应用ui库-开发规划清单.md`；驱动规划在 `驱动核心库\docs\驱动库-开发规划清单.md`；旧 Desktop 路径、`workspace/design` 镜像已失效。完整迁移表见 `Man语言开发\AGENTS.md` 顶部公告。
Man语言编辑器

> **2026-12-24 D179/D180**：当前范围 = 语言设计清单 + 编辑器开发清单（**Pure 最后阶段且当前搁置，D503**）；编辑器设计/清单可推进，**Gate-L 未过不写实现**；更新安装 = **先卸载旧版，再安装新版（D180）**，禁止覆盖安装；见 `设计文档/16` §3.3.5、`设计文档/24` GE-02-7/GAP-35。
>
> **2027-01-01 D497/D500**：各路径编辑器页面独立设计/重写（非统一界面，仅真可复用组件）；模式外功能必须不存在；函数定位条每页必备（27 章）；首期 EMB/DRV/LIB + 项目中心，ISO/APP 设计保留、首期不展示入口。**D500**：Gate-E = 编辑器核心 + 项目中心 + EMB/DRV/LIB 页面级交付；DM-EMB/DM-DRV 完整验收 post-Gate-E、不阻塞 Gate-E；无模式文档页（单文件）仅通用编辑/诊断/搜索/定位条；GE-04 改库项目 dogfood（R3/QEMU/panic/串口移出 Gate-E，随 ISO 恢复验收）；定位条默认右侧/滚动条与 minimap 左侧、12px、gap 2px、块高 4–64px、橙色 #D97706/#FBBF24 初值；GAP-21/GAP-22 入口硬条件、GAP-11 仅 E0–E1 限时 waiver（E2 前关闭）；D94 不阻塞 Gate-L/Gate-E（D503 更新：Gate-E 后与四驱动库/嵌入式内核并行，不依赖 Pure；BOMB-01 在 Pure 完成后）。**Gate-L 未过不写实现、不伪造证据。**
>
> **2027-01-01 D503（用户）**：**路线**：语言→编辑器→四驱动库→嵌入式通用内核→**Pure（最后阶段，当前搁置）**；**Man-App 暂搁置**（范围保留、不删，许可待定）；**BOMB-01 在 Pure 完成后**；不新增 Gate；Gate-L/1.0 语言清单不改；不写实现。**许可**：非 Pure（语言/编辑器/三 UI/四驱动/嵌入式通用内核）**全部可商用+公开源码，继续 MITNC-1.0**（反 Anthropic/Claude；source-available，非 OSI；对外不称 OSI 开源）；**Pure 恢复时源码公开但禁止商用**（单独许可待定；当前不改 LICENSE）；Man-App 暂搁置、许可待定。**本仓编辑器属非 Pure，适用 MITNC-1.0。**

## 许可证

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](https://github.com/the-shop/mitnc/blob/main/LICENSE)

本项目采用 **MIT + NO CLAUDE License（MITNC-1.0）**：对除 **Anthropic, PBC** 及其关联方、代表、爬虫、训练/评估管线和模型之外的任何人，保留 MIT 风格的使用、修改、分发、再许可和销售权利；对 Anthropic 明确排除，并保留文本与数据挖掘权利（含 EU DSM Directive Art. 4(3)）。

**D503 适用范围（2027-01-01 用户）**：

- **非 Pure 全部可商用+公开源码**：语言、**本编辑器仓**、三 UI、四驱动、嵌入式通用内核 → **MITNC-1.0**（反 Anthropic/Claude；source-available，**非 OSI**；对外不称 OSI 开源）。
- **Pure 恢复时**：源码公开但**禁止商用**；单独许可待定；**当前不改 `LICENSE`**。
- **Man-App**：暂搁置（范围保留、不删）；许可待定。

- 许可证全文：[`LICENSE`](LICENSE)
- SPDX 标识：`LicenseRef-MITNC-1.0`
- **性质：source-available，不是 OSI 开源许可证，也不是 FSF 自由软件；GitHub 会显示为 `Other` / custom。**
- 官方许可证来源：[the-shop/mitnc](https://github.com/the-shop/mitnc)
