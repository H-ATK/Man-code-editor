# `compat/embedded-flash/` — 编辑器引导式嵌入式烧录助手（D95；planned，未实现）

- 地位：D95（2026-12-22 用户批准）；**post-Gate-E/嵌入式非阻塞轨道**；非 Gate-L/Gate-E must；不改语言/编辑器核心语义。
- 范围：probe/板卡选择与只读识别、容量/保护/备份、已知目标自检、编译/擦测试区/烧录/校验、无硬件编译、多目标胖包、外部二进制高级模式（警告不保证）。
- **硬规则**：先只读 probe/板卡 profile 识别；**禁止烧测试镜像猜架构**；未知/多候选/不匹配/容量不足 fail-closed；不得默认覆盖 bootloader/未知区域；外部二进制非官方支持；8/16 位不支持、仅 32/64。
- 分层：本目录只放编辑器侧工作流/客户端；板卡 profile、probe 驱动、烧录算法、BSP 在嵌入式驱动/BSP 仓；编辑器/UI core 不写厂商烧录逻辑；通过标准 flash service/CLI 调用。
- 状态：**planned / 未实现**；支持矩阵/真机证据/失败恢复/容量检查/外部二进制警告等验收见 19 §4.18、26.4.3、22 ED-61、13 §8.1.1。

- **D97 元数据（planned）**：`supported_modes` 仅 embedded/编辑器嵌入式；`supported_targets` 仅 32/64；`requires` 板卡 profile/probe/容量/BSP；未声明/不满足不启用；不得绕过模式/目标/容量限制；负例见编辑器 26.10 D97-N01..N24。
