applies-to: v0.25.0

# D-013：取消 ct-lang 内置 std/concurrency 版本 pin

| 项 | 值 |
| --- | --- |
| id | D-013 |
| date | 2026-12-06 |
| anchor | `1694055` |
| status | accepted |
| trigger | 用户指令“根本不应该有所谓的内置官方 STD 版本……之前不是解决了 pin 这个问题吗？” |
| judge | USER |
| signer | USER |
| seats | REQ / ARCH |
| scope | std/concurrency 的发版交接与 ct-lang 包 pin |
| target | `v0-PH-25` 起 |

## 决定

1. ct-lang 不应保存内置官方 `ct/std` / `ct/concurrency` 版本 pin。
2. 包发版只发布 `ct-pkg-index` 元数据（包名、版本、tag、commit、源 sha256）；由索引维护者登记。
3. 消费项目在 `ct.pkg` 中声明 `dep = ct/<pkg>@<version>`，由 lock 解析；方向是
   `consumer → package`，不是 `package → compiler`。
4. `std` 0.25.0 与 `concurrency` 0.1.0 不再要求 ct-lang 修改
   `bootstrap/ct-ast/Pkg.c` / `selfhost/ct-ast/tool/pkg/Pkg.h.ct`。
5. 旧 AGENTS 0.2.1 的“内置官方 pin 交接”作废；保留 tag 与索引发布要求。
6. 与 issue 0012 的 spec pin 区分：0012 解决的是规范生成块/正文 pin，不是包版本 pin。

## 签字

- USER 2026-12-06（会话指令“根本不应该有所谓的内置官方 STD 版本”）
