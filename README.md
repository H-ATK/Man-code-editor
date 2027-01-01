# Man-code-editor

Man 语言专用编辑器（Man IDE）。**当前阶段 Gate-E、无产品实现**（Gate-L 未过，不写代码）；本仓设计文档在 [`设计文档/`](设计文档/README.md)，规则入口 [`AGENTS.md`](AGENTS.md)，省 token 入口 [`AI-INDEX.md`](AI-INDEX.md)。

## 当前口径（2027-01-01，D500/D503/D505/D507/D508）
- **路线**：语言→编辑器→四驱动库→Man 嵌入式通用内核（K0–K3，非 Gate）→Pure（最后阶段、当前搁置）；Man-App 暂搁置；BOMB-01 在 Pure 后；不新增 Gate、不改语言清单、不写实现。
- **编辑器（D497/D500）**：首期 EMB/DRV/LIB+项目中心（ISO/APP 设计保留、首期不展示入口）；页面独立重写；模式外功能必须不存在；函数定位条每页必备（27）；Gate-E 两级验收（页面级交付；DM-EMB/DM-DRV 完整验收 post-Gate-E 不阻塞）；GE-04 库项目 dogfood；无模式文档页；GAP-21/22 入口硬条件、GAP-11 仅 E0–E1 限时 waiver；D94 后置。Gate-E 判定以 [`设计文档/24`](设计文档/24-Gate-E验收清单.md) 为准。
- **许可（D505）**：除 Pure 外全部 **MITNC-1.0**（本仓/三 UI/四驱动/嵌入式内核/Man-App；可商用+公开源码；反 Anthropic/Claude；source-available，**非 OSI**）。**Pure 恢复时**源码公开但**禁止商用**（计划 **PolyForm Noncommercial 1.0.0+反 Anthropic/Claude 附加条款**；恢复前定稿；当前不改 LICENSE）。Man-App 暂搁置、MITNC-1.0。
- **仓库公开（D507）**：编辑器、三 UI、四驱动 8 仓已公开；**Pure 系统、Man-App 私有**（Man-App 未建仓）；LICENSE 未改。
- **瘦身（D508）**：历史/决策/状态归档，索引 [`设计文档/archive/token-slim-2027-01-01/INDEX.md`](设计文档/archive/token-slim-2027-01-01/INDEX.md)；原文备份 `C:\Users\20823\Desktop\Man大文件\token-slim-2027-01-01\Man编辑器开发\`；不删证据。

## 许可证

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](https://github.com/the-shop/mitnc/blob/main/LICENSE)

本项目采用 **MIT + NO CLAUDE License（MITNC-1.0）**：除 **Anthropic, PBC** 及其关联方、代表、爬虫、训练/评估管线和模型外，保留 MIT 风格的使用、修改、分发、再许可和销售权利；对 Anthropic 明确排除，并保留文本与数据挖掘权利（含 EU DSM Directive Art. 4(3)）。

- 许可证全文：[`LICENSE`](LICENSE)；SPDX：`LicenseRef-MITNC-1.0`；**source-available，非 OSI/FSF 开源**；官方来源 [the-shop/mitnc](https://github.com/the-shop/mitnc)。
- **Pure 恢复时**：源码公开、禁止商用；单独许可计划 PolyForm Noncommercial 1.0.0+反 Anthropic/Claude 附加条款（恢复前定稿；当前不改 `LICENSE`；仍非 OSI）。
- **Man-App**：暂搁置；许可 MITNC-1.0；与 Pure 结合时遵守 Pure 非商用。
