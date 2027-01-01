# 11 LSP 客户端契约

> 本章规定 man-ide 作为 **LSP 客户端**的全部行为：JSON-RPC 框架、生命周期、能力探测、诊断呈现、语义 token、超时取消、版本协商、mock 测试。
> **语言侧是被测方**：本章每一条能力都标注语言侧现状（✅ 已有 / 🟡 部分 / ⬜ 缺失）并给证据；编辑器侧一律 ⬜（目标设计，仓库还没有源码）。
> 本文件 2026-12-14 收口：现状以 `status/manifest.json` + 语言文档 14/18/21 章为准（校准日 2026-12-14）；本章不手写 HEAD/测试数。
> 事实基线（校准日 2026-12-14）：以 `status/manifest.json` + 语言文档 14/18/21 章为准；`lanc lsp` 的 capabilities 为 `textDocumentSync:1`（全量）、`documentFormattingProvider:false`、**`hoverProvider:true`、`inlayHintProvider:true`**；**hover/inlay hint ✅ 已可用**；`publishDiagnostics` 只有 `range/severity/code/message/source`（**无 `tags`/`version`**），`uri` 为 `%TEMP%\man_lsp\<hash>.man` **临时文件**；completion/definition/references/rename/semanticTokens/codeAction/documentSymbol **无** → 语言侧 **GAP-21**（语言文档 22 章）。
> 语言侧 LSP 源码：`crates/lanc/src/lsp.rs`（源码行号类证据是早期快照，以仓库实际为准）；集成测试在 `crates\lanc\tests\checks.rs::lsp_publishes_diagnostics_on_did_open`。

| 项 | 值 |
|---|---|
| 本章编号 | 11 |
| 状态 | 🟡 第 1 轮（2026-12-11）：契约写成，编辑器侧 ⬜ 未实现；语言侧有 `didOpen/didChange` + `publishDiagnostics` + `hover` + `inlayHint` |
| 上游 | 源文档 §4（LSP/DAP/CLI 契约）、§1（架构硬规则）、§7（性能） |
| 硬约束 | HC-01（编译器不绑定）、HC-02（Man 实现）、HC-06（未使用灰由编译器提供）、HC-07（不在编辑器里猜语言）、HC-08（协议版本化） |
| 语言侧依赖 | 14 章 §3.5（能力清单/方法表/帧格式/已知限制）、18 章 §3（诊断码；校准日 84 条，以 `codes::ALL` 为准）、21 章 §2.5（JSON 位置实测）、语言文档 22 章（GAP-21） |
| 编辑器内依赖 | 04 章（子进程 IPC 框架）、08 章（文本/UTF-16 偏移）、09 章（高亮叠加）、10 章（导航/补全/Problems）、23 章（方法速查表） |

---

## 3. 语义分工（谁能下结论）

| 问题 | 谁回答 | 编辑器做什么 |
|---|---|---|
| 这个表达式是什么类型？ | 编译器（`textDocument/hover` ✅） | 只显示 `MarkupContent` 原文 |
| 这个变量没用过？ | 编译器（`W-UNUSED-VARIABLE`，✅） | 按诊断范围变灰 |
| 这里能不能 `as`？ | 编译器（`E-CAST-INVALID`，✅） | 显示诊断 + 跳文档 |
| 这个名字跳到哪？ | 编译器（`textDocument/definition`，⬜） | 目前只能"文件内文本搜索"降级，并标注"降级" |
| 这行该怎么格式化？ | 语言侧 `lanc fmt`（✅，只动空白） | 调 CLI；不自己实现缩进器 |
| 这段是不是死代码？ | 编译器（语义 token `unused` modifier，⬜） | 只按 modifier 上色，不判死代码 |

> 这张表是 HC-06/HC-07 的操作化定义：**编辑器对语言问题的每一次"自己算"，都要在这里先找到授权行**；找不到就是违规。

---

## 4. JSON-RPC 框架

### 4.1 帧格式（与语言侧一致）

```text
Content-Length: <N>\r\n
\r\n
<恰好 N 个 UTF-8 字节的 JSON>
```

**字节级示例**（`{"jsonrpc":"2.0","id":1,"method":"shutdown"}` 共 **44** 字节）：

```text
43 6f 6e 74 65 6e 74 2d 4c 65 6e 67 74 68 3a 20 34 34 0d 0a 0d 0a
C  o  n  t  e  n  t  -  L  e  n  g  t  h  :  ␠  4  4  CR LF CR LF
7b 22 6a 73 6f 6e 72 70 63 22 3a 22 32 2e 30 22 2c ... 7d
{  "  j  s  o  n  r  p  c  "  :  "  2  .  0  "  ,      ...  }
```

> 校验方式：`Content-Length` 是**字节数**（不是字符数、不是 token 数）。上面 44 = ASCII 字符数，因为全是 ASCII；一旦消息里有中文（例如诊断 message），UTF-8 字节数 > 字符数，按字符算就会切坏帧。

| 规则 | 值 | 说明 |
|---|---|---|
| 长度单位 | **字节**（UTF-8 编码后） | 中文消息按字节算；按字符算会切在半个字符上 |
| 头字段 | 只读 `Content-Length`，大小写不敏感 | 语言侧同样只认这一个（14 章 §3.5.4） |
| 其它头 | `Content-Type` 等忽略 | 不能因为多了头就丢帧 |
| 分隔 | 头与体之间必须空行（`\r\n\r\n`） | 缺空行 → 帧不同步 → 必须重启进程 |
| 编码 | UTF-8，**无 BOM** | 写 BOM 会让语言侧 JSON 解析失败 |
| 最大帧 | 编辑器侧上限 64 MiB，超过 → 记 `E-LSP-FRAME-TOO-LARGE` 并重启 | 防内存打爆（17 章预算） |
| 缺 `Content-Length` | 编辑器必须**主动退出并重启**，不能"猜长度" | 语言侧遇到同样情况直接退出（`read_message` 返回 None） |

**读帧伪代码（编辑器侧，目标形态）**：

```text
loop {
    headers = read_line_until_blank()          // 逐字节，遇 \r\n 结束；EOF → 连接关闭
    n = parse_content_length(headers)          // 缺失/非数字 → 致命，重启
    body = read_exactly(n)                     // 读不满 → 致命，重启
    dispatch(parse_json(body))                 // 解析失败 → 记日志 + 回 -32700（见 §4.6）
}
```

### 4.2 三类消息

| 类型 | 有 `id` | 有 `method` | 示例 | 编辑器行为 |
|---|---|---|---|---|
| 请求（client→server） | 是 | 是 | `initialize`、`textDocument/hover` | 登记 id → 等响应或超时 |
| 响应（server→client） | 是 | 否 | `{"id":1,"result":{...}}` | 按 id 找到等待项，投递结果 |
| 通知（双向） | 否 | 是 | `textDocument/didOpen`、`textDocument/publishDiagnostics` | 立即处理，不回包 |
| 服务端请求（server→client） | 是 | 是 | `workspace/configuration`、`client/registerCapability` | 必须回响应（否则语言侧可能阻塞） |

**请求示例**：

```json
{"jsonrpc":"2.0","id":7,"method":"textDocument/hover",
 "params":{"textDocument":{"uri":"file:///C:/proj/src/main.man"},
           "position":{"line":5,"character":17}}}
```

**成功响应**：

```json
{"jsonrpc":"2.0","id":7,"result":{"contents":{"kind":"markdown","value":"```man\ni32\n```"}}}
```

**空结果**（合法，不是错误）：

```json
{"jsonrpc":"2.0","id":7,"result":null}
```

**错误响应**：

```json
{"jsonrpc":"2.0","id":7,"error":{"code":-32601,"message":"不支持的方法：textDocument/completion"}}
```

> 语言侧当前对任何未实现的请求回 `-32601`（14 章 §3.5.2）。编辑器**必须**把 `-32601` 当成"该能力不可用"，而不是"文档有错"。

### 4.3 id 管理

| 规则 | 值 |
|---|---|
| 类型 | 整数，从 1 单调递增；**不重用**（即使超时也不重用） |
| 溢出 | 到 2^31-1 后不归零，改发字符串 id `"c<hex>"`（语言侧 JSON 数字/字符串都接受） |
| 待响应表 | `Map<Id, PendingCall{method, uri, sentAt, onResult}>`；上限 256，超限先取消最旧 |
| 服务端请求 id | 语言侧发来的 id 可能是数字或字符串；编辑器回包时**原样回显**，不转换类型 |
| 超时后到达的响应 | 丢弃 + 记 `debug` 日志（不能当成新的结果投给已放弃的 UI） |
| 日志 | 每个 id 记录 method + 毫秒耗时；`--trace` 时落盘（18 章） |

### 4.4 错误码

| code | 含义 | 谁发 | 编辑器处理 |
|---|---|---|---|
| `-32700` | Parse error | 双向 | 记日志；若是语言侧发的，重启前先 `shutdown` |
| `-32600` | Invalid Request | 双向 | 记 bug，不重试 |
| `-32601` | Method not found | 语言侧 | **能力降级**（能力矩阵标 ⬜ 的方法不再请求） |
| `-32602` | Invalid params | 语言侧 | 记 bug；关掉该能力的自动请求，避免刷屏 |
| `-32603` | Internal error | 语言侧 | `window/showMessage`（warning）+ 允许重试 1 次 |
| `-32800` | Request cancelled | 语言侧 | 静默丢弃（正常路径） |
| `-32801` | Content modified | 语言侧 | 静默丢弃 + 立即重发最新版 |
| `-32000..-32099` | 服务端自定义 | 目标契约 | 未知码一律按 `-32603` 处理 |

> **现状**：语言侧只会发 `-32601`（14 章 §3.5.2）；`-32700/-32800/-32801` 都是 ⬜ 目标。编辑器按上表**先实现**，语言侧补齐后自然生效。

### 4.5 取消 `$/cancelRequest`

```json
{"jsonrpc":"2.0","method":"$/cancelRequest","params":{"id":7}}
```

| 规则 | 说明 |
|---|---|
| 何时取消 | ① 用户继续输入导致请求过期（hover 位置变了）；② UI 已关闭（Problems 面板切走）；③ 超时前主动放弃 |
| 取消什么 | 只取消**幂等只读**请求（hover/completion/definition/inlayHint）；**不取消** `initialize`/`shutdown` |
| 取消后 | 该 id 仍留在待响应表，但结果到达时丢弃；**不要**从表里立刻删除（否则错投给新 id） |
| 语言侧现状 | ⬜ 未处理该通知（会被当成未知通知忽略），请求仍会跑完；因此编辑器**必须同时**用"结果过期检查"（§9.3）兜底 |
| 节流 | 同一文档同一方法最多 **1 个在飞**；新请求先把旧的 `$/cancelRequest` 掉 |

### 4.6 超时

| 方法 | 超时 | 超时后 |
|---|---|---|
| `initialize` | 10 s | 判启动失败 → 重启（最多 3 次）→ 仍失败则禁用 LSP 并提示（16 章） |
| `shutdown` | 3 s | 直接杀进程（不算崩溃） |
| `textDocument/hover` | 1 s | 丢弃 + UI 不显示（不弹错） |
| `textDocument/completion` | 2 s（LSP-EP-05 目标 500 ms） | 丢弃；用户再触发时重发 |
| `textDocument/definition`/`references` | 2 s | 丢弃 + 状态栏提示"语言服务超时" |
| `textDocument/documentSymbol` | 3 s | 结构视图显示"不可用"（14 章索引降级） |
| `workspace/symbol` | 5 s | 搜索结果只显示本地索引（§9.5） |
| `textDocument/formatting` | 5 s | 回退 `lanc fmt`（13 章）；失败则不改文件 |
| `textDocument/semanticTokens/full` | 3 s | 保留词法高亮（09 章） |
| 其它未知方法 | 2 s | 丢弃 + `debug` 日志 |

**超时不是错误**：不写 Problems、不弹 toast；只在状态栏/日志留痕。超时率进指标（§9.6）。

### 4.7 服务端请求处理

| 方法 | 语言侧现状 | 编辑器响应（目标契约） |
|---|---|---|
| `workspace/configuration` | ⬜ 不发 | 回与 `items[].section` 一一对应的数组：`man.diagnostics.jsonFallback`（bool）、`man.semanticTokens.enabled`（bool）、`man.format.onSave`（bool）。**不认识的 section 回 `null`** |
| `client/registerCapability` | ⬜ 不发 | 记录注册项；只接受 `workspace/didChangeWatchedFiles` 与 `textDocument/didSave` 两类动态注册；其它回 `-32601` 并记日志 |
| `client/unregisterCapability` | ⬜ 不发 | 取消对应注册；找不到注册项时**不报错**（幂等） |
| `window/showMessage` | ⬜ 不发 | 通知（无 id）；按 type 1..4 映射为 error/warn/info/log，进 Notifications 工具窗口 |
| `window/showMessageRequest` | ⬜ 不发 | 弹模态，回用户选中的 `MessageActionItem` 或 `null`；**带外链的动作必须二次确认**（19 章） |
| `window/logMessage` | ⬜ 不发 | 进 Output/LSP 日志通道，不打扰用户 |
| `workspace/applyEdit` | ⬜ 不发 | **目标先拒绝**（回 `{"applied":false,"failureReason":"..."}`）：编辑必须走编辑器自己的 undo 栈。等 12 章/重构能力落地再开 |
| `telemetry/event` | ⬜ | 永不订阅；收到就丢弃并记一次 `warn`（违反 HC-11 的信号） |
| `$/progress` | ⬜ 不发 | 有 `token` 就更新状态栏进度；未知 token 忽略 |

### 4.8 帧层健壮性（写进代码的硬规则）

| 情形 | 处理 |
|---|---|
| 对端 stdout 里混进非帧文本（例如 `println!` 调试输出） | 逐字节找 `Content-Length:`，之前的内容记 `warn` 后丢弃；**不能**整进程判死 |
| JSON 解析失败 | 回 `-32700`（若对端在等）→ 记原始字节（截断 1 KiB）→ 继续读下一帧 |
| 数字变成浮点（`1.0`） | 编辑器自研 JSON 解析器必须把"无小数点的数"读成整数（语言侧有测试 `roundtrip_numbers_stay_integers`，编辑器要对齐） |
| 响应里 `result` 与 `error` 同时出现 | 按 LSP 规范以 `error` 优先，记 bug |
| 未知通知 | 忽略（不报错）；但 `$/` 开头的记 `debug` |
| 进程退出码非 0 且没收到 `exit` | 判崩溃（§5.6） |

---

## 5. 生命周期

### 5.1 状态机

```text
        ┌──────────┐  spawn ok   ┌──────────────┐ initialize 回包 ┌────────┐
        │  Stopped │────────────►│ Initializing │────────────────►│ Ready  │
        └──────────┘             └──────────────┘                 └────────┘
             ▲                          │ 超时/致命                 │ shutdown
             │                          ▼                          ▼
        ┌──────────┐   重启(退避)  ┌──────────┐  exit 回包   ┌─────────────┐
        │  Crashed │◄──────────────│ Restart  │◄─────────────│ ShuttingDown│
        └──────────┘               └──────────┘              └─────────────┘
```

| 状态 | 允许做的事 | 不允许做的事 |
|---|---|---|
| `Stopped` | 排队用户动作（显示"语言服务未启动"） | 发任何 LSP 消息 |
| `Initializing` | 只允许 `initialize` | 发 `didOpen`（规范禁止）；编辑器要缓存待开文档 |
| `Ready` | 全部请求/通知 | — |
| `ShuttingDown` | 只允许等 `exit` | 发新请求 |
| `Crashed`/`Restart` | 清理待响应表、清空诊断（可选） | 把崩溃当"文档没错误"（必须显式提示） |
| `Disabled` | 提示"语言服务不可用 + 原因 + 修复入口" | 静默降级成"永远没诊断" |

> **反例（必须避免）**：语言侧 `check_document` 失败时**静默返回空诊断**（14 章 §3.5.6 第 3 条）。编辑器若把"空诊断"当"没错误"，用户会以为代码是对的。因此 §5.6 要求：连续 N 次空诊断 + 子进程非 0 退出 → 判"语言服务异常"。

### 5.2 `initialize` 请求（编辑器发出的内容）

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "initialize",
  "params": {
    "processId": 41232,
    "clientInfo": { "name": "man-ide", "version": "0.1.0-e0" },
    "rootUri": "file:///C:/proj",
    "workspaceFolders": [
      { "uri": "file:///C:/proj", "name": "proj" }
    ],
    "capabilities": {
      "general": { "positionEncodings": ["utf-16"] },
      "workspace": {
        "configuration": true,
        "workspaceFolders": true,
        "didChangeWatchedFiles": { "dynamicRegistration": true }
      },
      "textDocument": {
        "synchronization": { "didSave": true, "dynamicRegistration": false },
        "publishDiagnostics": {
          "relatedInformation": true,
          "versionSupport": true,
          "tagSupport": { "valueSet": [1, 2] }
        },
        "hover": { "contentFormat": ["markdown", "plaintext"] },
        "completion": {
          "completionItem": {
            "snippetSupport": false,
            "documentationFormat": ["markdown", "plaintext"]
          },
          "contextSupport": true
        },
        "definition": { "linkSupport": false },
        "references": {},
        "rename": { "prepareSupport": true },
        "documentSymbol": { "hierarchicalDocumentSymbolSupport": true },
        "semanticTokens": {
          "requests": { "range": false, "full": { "delta": false } },
          "tokenTypes": ["<见 §8.2>"],
          "tokenModifiers": ["<见 §8.3>"],
          "formats": ["relative"],
          "multilineTokenSupport": false,
          "overlappingTokenSupport": false
        },
        "inlayHint": { "dynamicRegistration": false },
        "codeAction": {
          "codeActionLiteralSupport": {
            "codeActionKind": { "valueSet": ["quickfix", "refactor", "source"] }
          }
        },
        "formatting": {},
        "rangeFormatting": {}
      },
      "window": { "workDoneProgress": true, "showMessage": {} },
      "telemetry": {}
    },
    "initializationOptions": {
      "man": {
        "schema": 1,
        "client": "man-ide",
        "clientVersion": "0.1.0-e0",
        "diagnostics": { "format": "json", "includeWarnings": true },
        "semanticTokens": { "enabled": true }
      }
    },
    "trace": "off"
  }
}
```

| 字段 | 规则 |
|---|---|
| `processId` | 传真实 PID；**不要传 null**（null 表示"客户端不需要服务端监视父进程"，而我们需要崩溃后退出） |
| `rootUri` | 单根工作区用 `rootUri`；多根用 `workspaceFolders` 并让 `rootUri` 取第一个（LSP 兼容） |
| `clientInfo` | 必填；用于语言侧日志定位问题 |
| `capabilities.*` | **只声明真正实现的**：声明了却回 `-32601` 属于协议说谎，会让语言侧误判 |
| `general.positionEncodings` | 只列 `utf-16`（语言侧实测就是 UTF-16，21 章 §2.5） |
| `initializationOptions.man.schema` | 编辑器侧 schema 版本（1）；语言侧可据此开关行为（§10） |
| `trace` | 用户开"LSP 跟踪"时发 `"verbose"`，否则 `"off"`（不要把 verbose 当默认，日志会爆） |

### 5.3 `initialized` 与首批文档

```json
{"jsonrpc":"2.0","method":"initialized","params":{}}
```

- 收到 `initialize` 响应后**立即**发 `initialized`，再发缓存的 `didOpen`（顺序不能反）。
- 语言侧 `initialized` 是空实现（`lsp.rs:354`），但规范要求必须发。

### 5.4 文档同步

| 通知 | 编辑器发送时机 | 语言侧现状 | 备注 |
|---|---|---|---|
| `textDocument/didOpen` | 文件在编辑器里第一次变成"打开" | ✅ 处理：写临时文件 → spawn `--check` → publish | 编辑器此时可把版本记 1 |
| `textDocument/didChange` | 编辑后（节流 50 ms，§9.1） | ✅ 处理（全量：取 `contentChanges[0].text`） | 语言侧 `textDocumentSync: 1`（Full）→ 编辑器**必须发全文** |
| `textDocument/didSave` | 保存后 | ⬜ 未处理（未知通知被忽略） | 仍要发（对齐规范 + 未来生效） |
| `textDocument/didClose` | 关闭 tab 后 | ⬜ 未处理 | 编辑器**自己**清该 uri 的诊断（否则关了 tab 还挂着红点） |
| `workspace/didChangeWatchedFiles` | 文件监听触发 | ⬜ 未处理 | 目标：语言侧据此失效缓存（14 章索引） |
| `workspace/didChangeConfiguration` | 设置变更 | ⬜ 未处理 | 与 `workspace/configuration` 二选一，当前都 ⬜ |

**`didChange` 示例**（全量）：

```json
{"jsonrpc":"2.0","method":"textDocument/didChange",
 "params":{
   "textDocument":{"uri":"file:///C:/proj/src/main.man","version":12},
   "contentChanges":[{"text":"fn main() i32 {\n    0\n}\n"}]
 }}
```

| 规则 | 说明 |
|---|---|
| `version` | 单调递增整数，从 1 开始；**每次 didChange 必须 +1**（同一版本不能发两次） |
| 增量 | 语言侧只支持全量（`textDocumentSync: 1`）。编辑器**不要**发带 `range` 的增量（会被忽略或错解析） |
| 编码 | 发 UTF-8 文本；文档里若有 `\r\n`，编辑器按 08 章统一成 `\n` 再发（语言侧 fmt 也统一 `\n`） |
| 大小 | 单文件 > 8 MiB 时停发 didChange，改为"保存时才检查"（17 章大文件降级） |
| 失败重试 | 不发第二次（通知无响应）；靠下一次编辑自然重发 |

### 5.5 `shutdown` / `exit`

```json
{"jsonrpc":"2.0","id":99,"method":"shutdown"}
{"jsonrpc":"2.0","method":"exit"}
```

| 步骤 | 超时 | 失败处理 |
|---|---|---|
| 发 `shutdown` 请求 | 3 s | 超时 → 直接 kill（记 `warn`，不算崩溃） |
| 收到 `null` 结果 | — | 发 `exit` 通知 |
| 等进程退出 | 2 s | 超时 → kill |
| 退出码 | 期望 0 | 非 0 只记日志（此时已 shutdown，不触发重启） |

> 语言侧：未 `shutdown` 就 `exit` → 退出码 1（14 章 §3.5.2），符合规范。编辑器**不得**用 `exit` 代替 `shutdown` 走正常关闭路径。

### 5.6 崩溃与重启

| 场景 | 判定 | 动作 |
|---|---|---|
| `initialize` 失败/超时 | 3 次都失败 | 状态 `Disabled`；提示"语言服务启动失败：<stderr 末 20 行>"+ 指向 16 章的修复建议（重装 `lanc`/`lanc doctor`） |
| 运行中进程退出（非 `exit` 后） | `waitpid` 拿到非预期退出 | 清空待响应表（每个 pending 回"失败"给 UI）→ 清诊断（或标"过期"）→ 退避重启 |
| 连续崩溃 | 60 s 内 ≥ 3 次 | 停止自动重启 → `Disabled` + 提示 |
| 帧不同步 | 解析出非法帧 | 主动 kill 并重启（日志记录"帧不同步"） |
| kill 后 | — | 重发 `didOpen`（**全部**已打开文档）+ 重新请求一次诊断 |

**退避**：1 s → 2 s → 4 s（上限 4 s），最多 3 次。UI 上显示"语言服务重启中（第 N 次）"。

**重启后必须恢复的状态**：

| 状态 | 怎么恢复 |
|---|---|
| 已打开文档 | 逐个 `didOpen`（带当前 version） |
| 断点/语义高亮 | 高亮等首次 publish/首次 token 请求；断点不属 LSP |
| 待响应请求 | **不重放**（用户会重新触发）；只有 `documentSymbol` 可以在结构视图可见时重放一次 |
| 语义 token | 重新 `semanticTokens/full` 请求整文件（⬜ 语言侧无此能力，GAP-21） |

### 5.7 workspace 切换

| 步骤 | 动作 |
|---|---|
| 1 | 对所有打开文档发 `didClose`（不要先杀进程） |
| 2 | 发 `shutdown` → `exit`，等退出 |
| 3 | 用新 `rootUri`/`workspaceFolders` 重启并 `initialize` |
| 4 | 重发新 workspace 里已打开文档的 `didOpen` |
| 5 | 清空旧 workspace 的诊断/符号缓存/Problems（05 章项目模型） |

**不做**：不在同一个 LSP 进程上"切换根"（语言侧临时文件按 uri 哈希，切根不会重算依赖）。

---

## 6. 能力矩阵（编辑器需要 × 语言侧现状）

> 图例：✅ 已有并可用 / 🟡 部分（能力在但口径受限）/ ⬜ 缺失（请求会得到 `-32601` 或根本没实现）。
> **证据列**以语言侧源码为准；文档列给对应章号，便于评审对表。

### 6.2 现状总结（一句话版）

- **能用的两条链**：① `didOpen`/`didChange` → `lanc --check --diag-format json` → `publishDiagnostics`；② `textDocument/hover` / `textDocument/inlayHint`。
- **导航/补全/语义 token/重命名/code action 全部 ⬜**（语言侧 GAP-21），编辑器必须按"本地近似 + 明确标注"的方式降级，不许假装有。
- 语言侧 `serverInfo.version` 硬编码 `"0.1.0"`，**与** `lanc --version`（✅ 已实现，三行）**不对齐** → 版本协商只能靠自定义 `man` 字段（§10，目标）。

### 6.3 能力探测规则

| 规则 | 说明 |
|---|---|
| 以 `initialize` 响应的 `capabilities` 为准 | 不硬编码"语言侧应该有什么" |
| 字段缺失 = 不支持 | LSP 用"缺失/`false`"表示不支持；不要读成 `undefined` 后崩溃 |
| `-32601` = 运行时否决 | 即使声明了支持，收到 `-32601` 也要把该能力标记为"不可用"（本次会话） |
| 能力状态缓存 | 会话内缓存；重启后重算 |
| UI 呈现 | 不可用能力**置灰并给 tooltip 原因**（"语言侧尚未实现 completion"），不留空白让人以为程序坏了 |

---

## 7. 诊断呈现

### 7.1 语言侧发出来的到底是什么（实测结构）

`lanc lsp` 的 `publishDiagnostics` 参数**只有两个字段**（`lsp.rs:424-438`）：

```json
{
  "jsonrpc": "2.0",
  "method": "textDocument/publishDiagnostics",
  "params": {
    "uri": "file:///C:/Users/u/AppData/Local/Temp/man_lsp/9f2c1a.man",
    "diagnostics": [
      {
        "range": {
          "start": { "line": 5, "character": 17 },
          "end":   { "line": 5, "character": 23 }
        },
        "severity": 1,
        "code": "E-TYPE-MISMATCH",
        "message": "`x` 的初始值需要 `i64`，却得到 `str`\n\n帮助：Man 不做隐式转换；需要时用 `as` 显式转换",
        "source": "lanc"
      }
    ]
  }
}
```

| 已有字段 | 值/口径 | 说明 |
|---|---|---|
| `uri` | **临时文件路径**（`%TEMP%\man_lsp\<16 位十六进制>.man`，名 = uri 的 FNV-1a 哈希；`lsp.rs:321,454`） | ⚠️ **不是**编辑器里的真实路径。编辑器必须按"上次 didOpen 的 uri"反查，不能直接用这个 uri 当 key |
| `range.start/end` | 0 基行；`character` = **UTF-16 码元** | 与 JSON 诊断一致（21 章 §2.5），**零换算**（`lsp.rs:7-8`） |
| `severity` | `1`=error、`2`=warning（语言侧映射 `lsp.rs:479-483`，未知值兜底 1） | LSP 还有 3=Information、4=Hint，语言侧不发 |
| `code` | 诊断码字符串（可能缺失：JSON 里没 `code` 就不 push，`lsp.rs:512`） | 编辑器**要能处理缺失 code** |
| `message` | 人读消息 + 可选 `\n\n帮助：<help>` | help 被拼进 message（LSP 无 help 字段）；编辑器按 `\n\n帮助：` 切分还原结构化 help |
| `source` | 固定 `"lanc"` | 只放工具名，不夹带信息 |
| `tags` | **没有** | ⚠️ 语言侧不发 `DiagnosticTag.Unnecessary`（1）→ HC-06 的"标准做法"当前不可用 |
| `relatedInformation` | **没有** | — |
| `data` | **没有** | 未来放机器可读附加信息（⬜） |
| `params.version` | **没有** | ⚠️ 无法把一次 publish 归属到文档版本（§7.6） |

**关于 warning（HC-06 的关键事实）**：

- `W-UNUSED-VARIABLE` 会以 `severity: 2` 出现在同一个 `diagnostics` 数组里（语言侧 `lsp.rs:479-483` 把 `"warning"` 映射成 2）。
- 语言侧**只在全部语义检查通过后**才打警告（`main.rs:748-754`：出错时提前 `return`，警告那段跑不到），因此：
  - 有错 → 只有 error，没有 warning；
  - 只有警告 → 退出码 **0**、stdout 有**一个**对象（所以"成功 = 零输出"只对"无诊断且无警告"成立）；
  - `W-UNUSED-VARIABLE` 不影响退出码（14 章 §3.4.2 / 08 章）。
- 编辑器**不要**把"exit 0"直接翻译成"没问题"：要同时看诊断数组。

### 7.2 编辑器内部模型

```text
Diagnostic {
    uri: DocumentUri          // 编辑器自己的 uri（不是临时文件路径）
    range: Range              // 0 基 line + UTF-16 character（原样保存）
    byteRange: Option<(u64,u64)>  // 由 08 章的 rope 换算，用于做替换/高亮
    severity: Error|Warning|Info|Hint
    code: Option<String>
    message: String           // 已剥离 help
    help: Option<String>
    source: String
    tags: BitSet              // Unnecessary(1) / Deprecated(2)
    docLink: Option<Url>      // 由 code 拼出（§7.5）
    version: Option<i32>      // 语言侧暂不提供 → None
}
```

**分层**：`DiagnosticStore` 按 uri 保存**全量快照**（不是增量拼）：每次 publish 用新集合**整体替换**该 uri 的诊断。这是 LSP 的语义（"publish 是该文档当前完整诊断集"）。

| 操作 | 存储动作 |
|---|---|
| publish 到达 | `store.replace(uri, diags)` |
| didClose | `store.remove(uri)` |
| 重启/切换 workspace | `store.clear()` |
| 文档版本变化 | 保留旧诊断但标 `stale=true`（UI 用半透明/降低对比），下一次 publish 清 stale |

### 7.3 severity / code / message / help 的呈现规则

| 部分 | UI | 规则 |
|---|---|---|
| severity=1 | 红色波浪线 + Problems 红点 + gutter 红标 | 同时进状态栏"N errors" |
| severity=2 | 黄色波浪线 + 黄点 | **不阻断**运行/构建 |
| severity=3/4 | 蓝色/灰色下划线 | 语言侧当前不发 |
| code | 行尾 `[E-TYPE-MISMATCH]`；Problems 列；可点击 | 缺 code 时显示 `[E-?]`（不能空） |
| message | 主体文本 | 保留原文，不做改写/翻译（语言侧中文消息即最终文案） |
| help | 独立"帮助"行 + 灯泡图标 | 从 `\n\n帮助：` 切分；只有一段 help |
| source | tooltip | 恒 `lanc` |

**切分 help 的规则（必须按这个来，不要按最后一个换行切）**：

```text
if message contains "\n\n帮助：" {
    (main, help) = split_once("\n\n帮助：")
    // main 保留原样（其内部换行属于消息正文）
} else { help = None }
```

> 语言侧拼接是 `format!("{m}\n\n帮助：{h}")`（`lsp.rs:519`）——固定分隔符，因此可以无损切回。若语言侧未来改格式，必须升 `man.schema`（§10）。

### 7.4 `DiagnosticTag.Unnecessary` 与未使用灰（HC-06）

**现状**：语言侧 `W-UNUSED-VARIABLE` 是✅（18 章，08 章），但它发到 LSP 时**没有 `tags`**（`lsp.rs` 只 push `range/severity/code/message/source`），所以按 LSP 标准做法（`tags:[1]`）**当前走不通** → 属语言侧 **GAP-21**（诊断无 `tags`/`version`）。

**降级链（按优先级，编辑器依次尝试）**：

| 优先级 | 依据 | 条件 | 效果 |
|---:|---|---|---|
| 1 | `diagnostic.tags` 含 `Unnecessary(1)` | 语言侧未来补（⬜，GAP-21） | 按 09 章"未使用灰"渲染 |
| 2 | `code == "W-UNUSED-VARIABLE"` + `severity == 2` | **当前可用**（诊断带 range） | 同上渲染（依据仍是编译器结论，合规 HC-06） |
| 3 | semantic token modifier `unused` | 语义 token ⬜（GAP-21） | 同上 |
| 4 | 都没有 | — | **不灰**；状态栏可提示"未使用诊断不可用" |

**硬规则**：

- 灰色**只能**由上面 1–3 触发；编辑器**不得**自己扫"变量是否被读过"（HC-06）。
- **读取后变白**的机制 = 下一次 `publishDiagnostics` 里没有这条诊断（编译器重新分析的结果），编辑器只是重绘。**不允许**编辑器在本地"用户一读就抹掉灰色"（那就是自己分析）。
- 灰色不改变编译结果、不影响运行（源文档 §4）。
- 具体色值见 07 章"未使用灰"token（`editorGutter`/`unnecessaryForeground` 类）。

### 7.5 错误码 → 文档链接

| 规则 | 值 |
|---|---|
| URL 模板 | `https://man-lang.dev/docs/diagnostics/{code}`（域名/路径是编辑器侧常量，可配置；离线时打开本地安装文档） |
| 本地优先 | 若 `%MAN_HOME%\share\man\docs\`（14 章 §4.4）存在 `diagnostics.json` 索引，优先本地 |
| 触发 | Problems 双击、诊断 tooltip 的"查看文档"、`Alt+Enter` 快速修复菜单 |
| 未知码 | 不显示链接（不要拼一个 404 链接） |
| 语言侧契约 | 码表见语言文档 18 章 §3.0（全量清单；校准日 **84 条**，`E-*` 81 + `W-*` 3），工具级码见 18 章 §4.2（`E-PKG-*`、`E-UNSAFE-REASON`，**未注册进 `codes::ALL`**） |
| 注意 | 18 章 §3.0 是当前全量清单（84 条）；§3.1–§3.8 的 58 条旧表仅历史；**编辑器不硬编码总数**，以 `diag.rs::codes::ALL`/18 章 §3 为准 |

### 7.6 增量 / 批量 / "publish 一次"对象语义

| 规则 | 说明 |
|---|---|
| 一次 publish = 该 uri 的**完整**诊断集 | 不是增量；编辑器整体替换 |
| 空数组 = 无诊断 | **必须**处理成"清除"（语言侧成功时 `publish` 空数组；`check_document` 解析失败时返回 `Vec::new()` 也会推空——两者 UI 上不可区分，见 §5.1 反例） |
| 批量 | 多文件保存时语言侧会逐个 publish；编辑器按 uri 合并，不要求顺序 |
| "published once 对象" | 一次编译只产出一个 `{"diagnostics":[...]}` 顶层对象（14 章 §3.4.5 不变量）→ 编辑器解析 `lanc --check` 输出时**只读第一个完整 JSON 对象**，多余字节记 `warn` |
| `version` 缺失 | 编辑器用"最后发送的 didChange version"与"收到 publish 的墙上时间"近似判断陈旧：若 `receivedAt < lastDidChangeSentAt` 则标记 stale（不直接丢，避免抖动） |
| 乱序 | LSP 不保证通知顺序？实际上同一条 stdio 管道是顺序的；仍建议按到达顺序应用（后到覆盖先到） |
| 去抖 | 编辑器在 50 ms 窗口内多次 publish 只重绘一次（§9.1） |

### 7.7 Problems 联动（10 章接口）

| 字段 | 来源 | 说明 |
|---|---|---|
| 文件 | 编辑器 uri（反查，§7.1） | 绝不用临时文件路径展示给用户 |
| 行/列 | `range.start`（0 基）→ 显示时 +1 | UI 人读按 1 基（语言侧文本诊断目标也是 1 基，14 章 §3.4.4） |
| 描述 | `message` | 长消息在详情面板展开 |
| 类别 | severity | Error/Warning 两组 |
| 位置 | `code` + `docLink` | — |
| 双击 | 打开文档 → `setCaret(line, character)` | 字符偏移按 UTF-16 换算（08 章） |
| 过滤 | 按文件/严重度/码 | — |
| 排序 | 文件 → 行 → 列 | 稳定排序（同位置按 code 字典序），避免抖动 |

---

## 8. 语义 token 契约（目标契约，语言侧 ⬜）

> **状态声明**：语言侧**没有** `semanticTokensProvider`（`lsp.rs` 的 capabilities 为 `textDocumentSync`、`documentFormattingProvider:false`、`hoverProvider`、`inlayHintProvider`，**没有** semanticTokens）。本节是**编辑器侧要实现的消费契约 + 对语言侧的目标要求**，全部 ⬜，属语言侧 **GAP-21**（语言文档 22 章）。
> 在语言侧实现之前，编辑器**只用词法高亮**（09 章），不得用正则"模拟语义高亮"。

### 8.1 为什么需要（而不是只靠词法）

| 词法高亮做不到 | 语义 token 能做到 |
|---|---|
| 区分"类型名 vs 变量名"（同为标识符） | `type` vs `variable` |
| 区分"局部变量 vs 参数 vs 字段" | `variable` / `parameter` / `property` |
| 标注"可变绑定" | modifier `mutable` |
| 标注"unsafe 上下文" | modifier `unsafe` |
| 标注"域 kernel" | modifier `domainKernel` |
| 标注"域 user" | modifier `domainUser` |
| 标注"未使用" | modifier `unused`（与 §7.4 联动） |
| 标注"`@` 插值格式串" | modifier `format`（语言 13 章 `Format`） |
| 标注"`#[internal]` 项" | modifier `internal` |
| 标注"库被本地覆写" | 语言侧 `#[override]`（⬜ 见 10 章） |

### 8.4 legend 协商

**语言侧响应（目标）**：

```json
{"jsonrpc":"2.0","id":1,"result":{
  "capabilities":{
    "textDocumentSync":1,
    "semanticTokensProvider":{
      "legend":{
        "tokenTypes":["keyword","function","parameter","type","variable","property",
                      "operator","number","string","comment","namespace","enumMember",
                      "struct","enum","boolean","macro"],
        "tokenModifiers":["declaration","definition","readonly","static","deprecated",
                           "abstract","async","modification","documentation","defaultLibrary",
                           "unused","mutable","unsafe","domainKernel","domainUser","format","internal"]
      },
      "full":true,
      "range":false
    }
  },
  "serverInfo":{"name":"lanc-lsp","version":"0.1.0"}
}}
```

| 规则 | 说明 |
|---|---|
| legend 以**语言侧响应**为准 | 编辑器用 `tokenTypes.indexOf(name)` 建索引表 |
| 未知 type/modifier | 忽略该 token 的未知位（不清空整条 token） |
| legend 变化 | 每次 `initialize` 重新建表（重启后） |
| `multilineTokenSupport` | `false`（token 不跨行），简化编辑器 |
| `overlappingTokenSupport` | `false`（同一位置只有一个 token） |

### 8.5 编码规则（LSP 标准 delta 编码）

一条 token = **5 个整数**：`deltaLine`, `deltaStart`, `length`, `tokenType`, `tokenModifiers`。

| 字段 | 编码 |
|---|---|
| `deltaLine` | 相对**上一个 token** 的行差（第一个 token 相对行 0） |
| `deltaStart` | 若 `deltaLine == 0`：相对上一 token 起始字符的差；否则：**绝对**起始字符 |
| `length` | token 长度（UTF-16 码元数） |
| `tokenType` | legend 索引 |
| `tokenModifiers` | **位集**：`sum(1 << modifierIndex)` |

**源码示例**（4 行，行号 0 基）：

```man
fn add(a: i32, b: i32) i32 {
    let mut s = a + b
    s
}
```

**语义 token 表（解出来的样子）**：

| 行 | 起 | 长 | 文本 | type | modifiers |
|---:|---:|---:|---|---|---|
| 0 | 0 | 2 | `fn` | keyword | — |
| 0 | 3 | 3 | `add` | function | declaration\|definition = `1+2 = 3` |
| 0 | 7 | 1 | `a` | parameter | declaration = `1` |
| 0 | 10 | 3 | `i32` | type | — |
| 0 | 16 | 1 | `b` | parameter | declaration = `1` |
| 0 | 19 | 3 | `i32` | type | — |
| 0 | 24 | 3 | `i32` | type | — |
| 1 | 4 | 3 | `let` | keyword | — |
| 1 | 8 | 3 | `mut` | keyword | — |
| 1 | 12 | 1 | `s` | variable | declaration\|mutable = `1+2048 = 2049` |
| 1 | 16 | 1 | `a` | variable | — |
| 1 | 20 | 1 | `b` | variable | — |
| 2 | 4 | 1 | `s` | variable | unused = `1024` |

**线上数据（`data` 数组）**：

```json
{"jsonrpc":"2.0","id":31,"result":{"data":[
  0,0,2,0,0,
  0,3,3,1,3,
  0,4,1,2,1,
  0,3,3,3,0,
  0,6,1,2,1,
  0,3,3,3,0,
  0,5,3,3,0,
  1,4,3,0,0,
  0,4,3,0,0,
  0,4,1,4,2049,
  0,4,1,4,0,
  0,4,1,4,0,
  1,4,1,4,1024
]}}
```

**逐条手工验算（评审/单测期望值的来源）**：

| # | 元组 | 解出 | 验算 |
|---:|---|---|---|
| 1 | `0,0,2,0,0` | 行 0 起 0 长 2 `fn` | 首个 token，相对"行 0 起 0" |
| 2 | `0,3,3,1,3` | 行 0 起 3 `add` | 3 − 0 = 3 |
| 3 | `0,4,1,2,1` | 行 0 起 7 `a` | 7 − 3 = **4（差值）** |
| 4 | `0,3,3,3,0` | 行 0 起 10 `i32` | 10 − 7 = 3 |
| 5 | `0,6,1,2,1` | 行 0 起 16 `b` | 16 − 10 = 6 |
| 6 | `0,3,3,3,0` | 行 0 起 19 `i32` | 19 − 16 = 3 |
| 7 | `0,5,3,3,0` | 行 0 起 24 `i32` | 24 − 19 = 5 |
| 8 | `1,4,3,0,0` | 行 1 起 4 `let` | 换行 → `deltaStart` 是**绝对**值 4 |
| 9 | `0,4,3,0,0` | 行 1 起 8 `mut` | 8 − 4 = 4 |
| 10 | `0,4,1,4,2049` | 行 1 起 12 `s` | 12 − 8 = 4；`declaration`+`mutable` |
| 11 | `0,4,1,4,0` | 行 1 起 16 `a` | — |
| 12 | `0,4,1,4,0` | 行 1 起 20 `b` | — |
| 13 | `1,4,1,4,1024` | 行 2 起 4 `s` | 换行 → 绝对值 4；`unused` |

> **最容易写错的一点（单测必须锁住）**：`deltaLine == 0` 时 `deltaStart` 是**差值**，`deltaLine > 0` 时 `deltaStart` 是**绝对值**。第 3 条误写成 `0,7,...` 就会把所有 token 右移 4 列——这类错误在 UI 上表现为"高亮整体偏移"，很容易被当成主题问题查半天。

**解码伪代码**：

```text
line = 0; start = 0
for i in (0..data.len()).step_by(5) {
    dl = data[i]; ds = data[i+1]
    line += dl
    start = if dl == 0 { start + ds } else { ds }
    push Token {
        line, start,
        end = start + data[i+2],
        type = legend.types[data[i+3]],
        mods = bits(data[i+4]),
    }
}
```

**校验（必须做，防脏数据）**：

| 校验 | 失败处理 |
|---|---|
| `data.len() % 5 == 0` | 丢弃整份 + `warn` |
| `deltaLine >= 0`、`deltaStart >= 0`、`length > 0` | 丢弃**该条**token，继续 |
| `tokenType < legend.types.len()` | 按 0（keyword）渲染 + 记 `debug` |
| 行号超出文档行数 | 丢弃该 token（文档刚变了） |
| token 区间超出该行长度 | 截断到行尾 |

### 8.6 优先级与主题 token 映射

**渲染优先级（同一字符被多个来源覆盖时）**：

```text
诊断/未使用灰（HC-06，最高，只影响前景/透明度）
  > 语义 token（本章）
    > 词法高亮（09 章）
      > 纯文本默认色
```

| 语义 token | 07 章主题 token（目标名） | 备注 |
|---|---|---|
| `keyword` | `syntax.keyword` | 词法已有，语义覆盖同色 |
| `function` | `syntax.function` | — |
| `parameter` | `syntax.parameter` | 词法区分不了 |
| `type` | `syntax.type` | — |
| `struct`/`enum` | `syntax.type.class` | 可细分 |
| `variable` | `syntax.variable` | — |
| `property` | `syntax.property` | — |
| `enumMember` | `syntax.enumMember` | — |
| `namespace` | `syntax.namespace` | `.mans` 库名 |
| `number`/`string`/`boolean` | `syntax.number`/`syntax.string`/`syntax.boolean` | — |
| `comment` | `syntax.comment` | — |
| `macro` | `syntax.macro` | `asm!` 等 |
| modifier `unused` | `syntax.unused`（灰） | 唯一允许**降低对比度**的 modifier |
| modifier `mutable` | `syntax.mutable` | 建议只改下划线/字重，不改色相 |
| modifier `unsafe` | `syntax.unsafe` | 背景 tint |
| modifier `domainKernel` | `syntax.domain.kernel` | — |
| modifier `domainUser` | `syntax.domain.user` | — |
| modifier `format` | `syntax.format.placeholder` | `@name` 占位符 |
| modifier `internal` | `syntax.internal` | 透明度 0.7 |
| modifier `deprecated` | `syntax.deprecated` | 删除线 |

> 主题 token 的**最终名单**由 07 章定；本章只要求"每个语义 token/modifier 都能映射到一个主题 token"，不许出现"渲染器里硬编码颜色"。

### 8.7 与词法高亮的叠加（09 章）

| 情形 | 行为 |
|---|---|
| 语义 token 覆盖词法 token | 语义赢（例如参数名从 `identifier` 变 `parameter`） |
| 语义 token 缺失（语言侧 ⬜ 或该行未请求） | 回退词法色（09 章） |
| 语义 token 数据到达 | 只重绘**受影响行范围**（不能全文件重排，17 章） |
| 文档变更 | 立刻把该文档的语义 token 标 `stale`；词法立即更新（不等 LSP）；语义到达后替换 |
| 大文件 | > 2 MiB 或 > 5 万行：**不请求** semantic tokens（LSP-EP-07），只用词法 |
| 折叠/隐藏行 | 语义 token 照常计算（不做可见性优化，避免滚动时闪烁） |

### 8.8 full / range / delta 的取舍

| 模式 | 语言侧 | 编辑器策略 |
|---|---|---|
| `full` | ⬜ | **唯一要实现的模式**：整文件一次拿全 |
| `full/delta` | ⬜ | 不请求（`delta:false`）；等语言侧有稳定实现再开 |
| `range` | ⬜ | 不请求（`range:false`）；滚动时不做按需请求（会抖） |

> 理由：Man 单文件通常 < 5k 行，full 的成本远小于维护 delta 的复杂度；delta 的价值在超大文件，而超大文件我们直接不请求（§8.7）。

---

## 9. 性能

### 9.1 `didChange` 节流（50 ms + 尾随）

| 规则 | 值 |
|---|---|
| 节流窗口 | 50 ms（可配置 `man.lsp.debounceMs`，范围 20–200） |
| 尾随发送 | 窗口结束后**必发**最后一次内容，不能只发第一次（否则最后几个字符永远不同步） |
| 立即发送的例外 | 保存（`didSave` 前先把当前内容 flush 掉）、粘贴大段（> 64 KiB，单独一帧） |
| 合并 | 窗口内多次编辑只发一帧**全量**（语言侧 full sync） |
| 上限 | 连续编辑时最迟 **200 ms** 必须发一次（防止长按按键永不发） |
| 取消 | 发送前若发现"文档已回退到上次已发内容"（撤销到原点）→ 仍要发（保证一致性） |

### 9.2 增量与全量

| 项 | 现状 | 编辑器对策 |
|---|---|---|
| 语言侧同步模式 | `textDocumentSync: 1`（Full，`lsp.rs:338-340`） | 每帧发全文；编辑器内部仍用 rope 增量编辑（08 章），只在**发帧时**序列化 |
| 序列化成本 | 10 万行 ≈ 3–5 MiB，序列化 + 传输 ≈ 5–15 ms | 只在节流窗口末尾序列化一次；不要每次按键都 `toString()` |
| 目标 | 语言侧支持增量（`textDocumentSync: 2` + `TextDocumentSyncKind.Incremental`）⬜ | **GAP-21**（同步模式）+ **GAP-11**（常驻/缓存） |
| 大文件 | > 8 MiB 停发 didChange（§5.4） | 提示"大文件：诊断只在保存时更新" |

### 9.3 取消过期请求

```text
用户在第 5 行触发 hover → 发请求 id=31
用户移到第 9 行     → 取消 id=31（$/cancelRequest）→ 发 id=32
id=31 的响应到达   → 查表发现已取消/已被替代 → 丢弃（不渲染）
```

| 规则 | 说明 |
|---|---|
| 过期判定 | 请求携带 `(uri, version, caret)`；响应回来时比对当前 `caret`/`version`，不同则丢弃 |
| 不取消的请求 | `documentSymbol`（结构视图与光标无关）、`semanticTokens/full`（整文件） |
| 语言侧未实现取消 | ⬜ → 只能靠上面的"过期判定"；`$/cancelRequest` 仍要发（未来生效、且表明客户端意图） |

### 9.4 单文件串行

| 规则 | 为什么 |
|---|---|
| 同一文档同一方法最多 1 个在飞 | 语言侧每次检查都 spawn 子进程，并发会排队且浪费 |
| 同一文档不同方法可并行 | hover 与 semanticTokens 互不依赖 |
| 不同文档可并行（上限 2） | 大项目多文件诊断需要；上限防 CPU 打满（17 章） |
| 队列顺序 | 按发送时间 FIFO；被取消的不占队列 |

### 9.5 大项目与 workspace 索引降级

| 规模 | 策略 |
|---|---|
| ≤ 200 文件 / ≤ 2 万行 | 常态：LSP + 本地索引都开 |
| 200–1000 文件 | 只对"已打开 + 最近可见"的文件发 didOpen；其余等用户打开 |
| > 1000 文件 / > 10 万行 | 关 `workspace/symbol`（⬜ 语言侧本来也没有）→ 用本地索引（14 章）；语义 token 关；诊断只在保存时 |
| 内存压力 | 丢弃"非活动 tab 的语义 token 缓存"（LRU，上限 32 MiB） |
| 索引失败 | 降级到 LSP workspace symbols（⬜ 语言侧无）→ 最终降级到"文件名搜索" |

### 9.6 指标（LSP-EP-*）

> **编号说明**：17 章的 `EP-01..EP-12` 是**产品级**指标（`EP-06` 增量诊断、`EP-07` 补全）；本节是 **LSP 客户端内部**的细分打点，编号用 `LSP-EP-*` 以免与 17 章重号。关系：`LSP-EP-01/02` 是 `EP-06` 的组成段，`LSP-EP-05` 是 `EP-07` 的组成段，`LSP-EP-03` 直接影响 `EP-05`（输入延迟）。

| 编号 | 指标 | 目标 | 测量点 |
|---|---|---|---|
| LSP-EP-01 | 首次诊断延迟（didOpen → publish） | **< 200 ms** | 计时打点（源文档 §7） |
| LSP-EP-02 | 编辑后诊断延迟（最后一击键 → publish） | < 200 ms（含 50 ms 节流） | — |
| LSP-EP-03 | publish → 屏幕渲染 | < 16 ms | 09 章/17 章 |
| LSP-EP-04 | 语义 token 全量解码 | < 10 ms / 万行 | 单元基准 |
| LSP-EP-05 | 补全响应（端到端） | < 500 ms（⬜ 语言侧无补全，先留位） | — |
| LSP-EP-06 | LSP 进程内存 | < 200 MiB（含 2 万行项目） | 17 章预算 |
| LSP-EP-07 | 大文件阈值 | > 2 MiB 或 > 5 万行不请求 semanticTokens | §8.7 |
| LSP-EP-08 | 崩溃恢复时间 | < 3 s（含重启 + 重新 didOpen） | §5.6 |
| LSP-EP-09 | 帧往返（空请求 ping 类） | < 5 ms（本地 stdio） | 排除"每次 spawn 编译器"的检查请求 |

> ⚠️ LSP-EP-01 的**现实约束**：语言侧每次 `didChange` 都 spawn `lanc --check`（`lsp.rs` 的 `check_document`），进程启动 + 前端全流程在冷缓存下可能 > 200 ms。这是**语言侧性能缺口**（**GAP-11** 增量/常驻），编辑器侧只能靠节流与"保存时全量"缓解。不许把它写成"编辑器已达标"。

---

## 10. 版本协商（HC-08）

### 10.1 目标契约：`serverInfo.man`

**语言侧目标响应（⬜，需语言侧配合）**：

```json
{"jsonrpc":"2.0","id":1,"result":{
  "capabilities":{ "...": "..." },
  "serverInfo":{
    "name":"lanc-lsp",
    "version":"1.0.0",
    "man":{
      "schema":2,
      "protocol":"lsp",
      "compiler":"1.0.0",
      "commit":"<构建期注入的 commit>",
      "diagFormat":1,
      "positionEncoding":"utf-16",
      "features":{
        "diagnostics":true,
        "hover":true,
        "completion":true,
        "definition":true,
        "references":true,
        "rename":true,
        "documentSymbol":true,
        "semanticTokens":true,
        "inlayHint":true,
        "codeAction":true,
        "formatting":false
      }
    }
  }
}}
```

| 字段 | 用途 | 现状 |
|---|---|---|
| `man.schema` | 编辑器↔语言侧的**自定义契约版本**（整数，只增） | ⬜（当前只有 `name`/`version`，`version` 硬编码 `"0.1.0"`，不等 `lanc` 版本） |
| `man.compiler` | `lanc` 自身版本（与 `lanc --version` 一致；`--version` ✅ 已实现三行，`man` 字段仍 ⬜） | ⬜ |
| `man.commit` | 便于报 bug 定位 | ⬜ |
| `man.diagFormat` | 诊断 JSON schema 版本（当前=1，14 章 §4.5） | ✅ 结构已冻结，但没在协议里声明 |
| `man.positionEncoding` | 显式声明 UTF-16（避免客户端猜） | ⬜ |
| `man.features` | 能力细粒度开关（比 LSP capabilities 更适合"半实现"） | ⬜ |

### 10.2 不匹配时的降级矩阵

| 情形 | 编辑器行为 |
|---|---|
| `man` 字段**缺失**（=当前语言侧） | 进入 **Legacy 模式**：只信任 LSP 标准 `capabilities`；不请求任何 ⬜ 方法；诊断照常；semanticTokens 关闭；版本比较只做"字符串相同/不同"，不做语义比较 |
| `man.schema` < 编辑器要求的最小值（1） | 提示"语言服务过旧，功能受限"+ 打开 16 章安装引导；Legacy 模式运行 |
| `man.schema` > 编辑器已知最大值（例如 3） | **不拒绝**：按已知字段解析，未知字段忽略；状态栏提示"语言服务较新，建议升级编辑器" |
| `man.compiler` 主版本不匹配 | 允许运行（CLI 契约只承诺"落后/超前一个版本"，源文档 §1）；构建失败时优先怀疑版本 |
| `man.positionEncoding != utf-16` | **必须**改用声明的编码做换算（08 章已抽象 `PositionEncoding`）；不能假设 |
| `man.features.x == false` | 即使 LSP capabilities 有，也当不可用（语言侧更了解自己） |
| 响应里 `capabilities` 与 `man.features` 冲突 | **以 `features` 为准**（更细粒度），记一次 `warn` |

### 10.3 LSP 协议版本本身

| 项 | 值 |
|---|---|
| LSP 版本 | 3.17+（用到的字段都在 3.17 稳定集） |
| 3.17→3.18 兼容 | 只用向后兼容字段；`positionEncoding` 未声明时按 UTF-16（3.17 默认） |
| `$/setTrace` | 支持（用户开跟踪时发） |
| 未来协议破坏性变更 | 通过 `man.schema` 兜底；LSP 侧的破坏性变更不追（不升级 LSP 大版本） |

---

## 14. 验收 / 测试

| 编号 | 验收项 | 方式 | 现状 |
|---|---|---|---|
| AC-11-01 | 编辑器能启动 `lanc lsp` 并完成握手 | ET-11-01 + 真实 `lanc` | ⬜ |
| AC-11-02 | 打开 `.man` 后在 Problems 看到带行列的诊断 | E0 验收（源文档 §6） | ⬜ |
| AC-11-03 | 中文/emoji 源码的诊断位置不偏移 | 单测（UTF-16 列） | ⬜ |
| AC-11-04 | `-O0` 与保存时诊断一致（`--check` 口径） | 对比 `lanc --check --diag-format json` | ⬜ |
| AC-11-05 | 不可用能力（如 completion）UI 明确提示而非空白 | ET-11-10 | ⬜ |
| AC-11-06 | 语言侧崩溃不影响编辑器；恢复后诊断回来 | ET-11-17 | ⬜ |
| AC-11-07 | ET-11-* 全部 30 条全绿（含坏帧/超时/大帧） | CI | ⬜ |
| AC-11-08 | LSP-EP-01/02 达标（或记录语言侧限制） | 基准 | ⬜ |
| AC-11-09 | 语义 token 解码与 §8.5 golden 完全一致 | 单测 | ⬜（待语言侧 GAP-21） |
| AC-11-10 | 未使用灰→白由 publish 驱动（编辑器零分析） | 代码评审 + ET-11-06/07 | ⬜ |
| AC-11-11 | hover/inlay hint 消费（数据 ✅） | mock + 真实 `lanc lsp` | ⬜（编辑器侧） |

---


> 📦 **D508 归档**：本章 「13. 实现落点（Man 目标模块，全部 ⬜）」；「15. 状态」；「16. 开放问题」；「17. 交叉引用」；「11. Mock server 设计」；「12. 语言侧缺口登记（→ 21 章重挂）」 已移出正文，原文见备份 `C:\Users\20823\Desktop\Man大文件\token-slim-2027-01-01\Man编辑器开发\设计文档\11-LSP客户端契约.md`；定位见 `设计文档\archive\token-slim-2027-01-01\INDEX.md`。正文规范/验收要求不变。


> 📦 **D508 归档**：本章 「1. 本章范围」；「2. 硬约束映射」；「6.1 总表」；「8.2 token types（编辑器提议的 legend，顺序即索引）」；「8.3 token modifiers（标准 + 自定义）」 已移出正文，原文见备份 `C:\Users\20823\Desktop\Man大文件\token-slim-2027-01-01\Man编辑器开发\设计文档\11-LSP客户端契约.md`；定位见 `设计文档\archive\token-slim-2027-01-01\INDEX.md`。正文规范/验收要求不变。
