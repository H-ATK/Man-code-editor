# AGENTS.md — Man 编辑器（man-ide）

> 你在这个目录里只写**编辑器源码**：`C:\Users\20823\Desktop\Man编辑器开发`。
> 设计依据：`C:\Users\20823\Desktop\编辑器设计路径.md`（先读 §0.1/§0.2）。

## 🌐 GitHub 同步（开发期强制，2026-12-12）

- **仓库**：`https://github.com/H-ATK/Man-code-editor.git`（SHA-256 对象格式；不要用 SHA-1 重新 init）。
- **本机网络**：`github.com:443` 被网络阻断，`origin` 已改为 SSH 别名 `gh-man-editor`（`ssh.github.com:443` + deploy key）；**不要改回 HTTPS**。
- 改完源码后运行：`pwsh scripts/github-sync.ps1 -Message "..."`；只推 `main`。
- 只提交源码 + `dist` 打包产物（zip/exe/msi/deb/rpm/tar.zst）；不提交 `target/`、`build/`、`node_modules/`、日志、临时文件、密钥、IDE 配置。
- **不打 tag、不发布 Release、不 bump 版本号**（开发期）。
- 推送失败（认证/网络）→ 停下报告；不 force push、不改 remote、不重新 init。

## 硬规则

1. **最终实现语言是 Man。** Rust/TypeScript/Tauri 只能放 `bootstrap/`，只做引导壳/协议原型；E5 必须用 Man 重写核心+UI。
2. **源码边界**：只改本目录。不要写 `Man语言开发/`、`Man语言ui库/`、`Pure系统开发/`、`Man-测试`。
3. **跨平台**：Windows/Linux 都要能构建/运行；最后出 EXE/MSI/deb/rpm/tar；macOS 不做。不要写死某个 OS 的路径/快捷键/换行。
4. **编译器进程隔离**：只通过 `lanc`/`lanc lsp`/`lanc dap`；不 import 编译器 crate，不读 AST，不共享内存。
5. **UI 依赖**：`man-ui` 是独立产品仓库 `Man语言ui库/`（U1/U2）；编辑器只依赖发布物，不写该目录、不复制源码。
6. **Android**：只支持调用 `lanc` 构建 `.so` target；不生成 Gradle/CMake/JNI/jniLibs/AAR/Android Studio 工程。
7. **不复制源码**：不用 submodule/junction/`../` 路径依赖另一个产品。
8. **缺能力就停**：L8/L9 未实现时，登记到语言路径，不要换语言绕过。

## 开工前

```powershell
Get-Location
# 必须是 C:\Users\20823\Desktop\Man编辑器开发
```

- 读 `编辑器设计路径.md`。
- 确认 `lanc` 版本和 `man-ui` 版本。
- 只用编辑工具改源码。

## 交付说明

- 哪些文件是 Man；
- 哪些是 `bootstrap/` 临时文件；
- 依赖的 `lanc`/`man-ui` 版本；
- E5 替换计划。
