---
id: 0010
status: superseded
---

# Issue 0010：`CharStr` 补 `print()` / `println()`

> **2026-11-29 状态更新：superseded。** ct 1.2.1 的内建层已提供 `print()` / `println()`
> （`lib/core/CharStr.m.ct`），本包不再新增同名方法，`std::str` 单元随 `0.21.0` 删除。
>
> **版本前提更正（2026-12-02）**：ct 1.2.0 从未发行，版本前提按 1.2.1 记；原始输出不改写。

| 项 | 值 |
| --- | --- |
| 编号 | 0010 |
| 状态 | **superseded**（曾 open；见上方状态更新） |
| 类型 | 功能新增（非破坏） |
| 版本落点 | `0.21.0`（下一个 phase，`MINOR == n` 自 `v0-PH-21` 起，见 D-005） |
| 提出日期 | 2026-11-29 |
| 来源 | 所有者 2026-11-29 指令 |

## 1. 需求

`std::str::CharStr`（宿主 `char *`）增加两个方法：

```ct
pub trait CharStr {
    ...
    int print();     /* 输出接收者的字节，不追加换行；返回底层 fputs 的值 */
    int println();   /* 输出接收者的字节 + 一个 '\n'；返回底层 puts 的值 */
}
```

## 2. 契约

| # | 约定 |
| --- | --- |
| 1 | 返回值为底层 stdio 调用的结果：成功为非负，失败为 `EOF`。`print` / `println` 的具体成功值不保证相同（`fputs` 与 `puts` 各异），调用方只按「非负 = 成功」判断 |
| 2 | 输出到 stdout，走与 `libc` 一致的缓冲语义；不额外 `fflush` |
| 3 | **`NULL` 接收者不由 Ct / std 定义**：方法就是 `fputs(s, stdout)` / `puts(s)` 的映射，传 `NULL` 后发生什么取决于底层 C 库与该 C 标准（ISO C 对空指针未定义），std 不做承诺、不加守卫，文档只如实说明这一点 |
| 4 | 不修改接收者，不分配内存 |
| 5 | 与内建 `Str.println()` 语义一致（普通打印走字符串类型本身），两者按宿主类型区分，不互相替代 |

## 3. 实现约束

- 只改 `std/str/CharStr.m.ct`：在 trait 加两个 `int` 方法，在 `map trait` 里写
  `print(s) -> fputs(s, stdout);` / `println(s) -> puts(s);`，前导补 `#include <stdio.h>`。
- 纯映射，不加 NULL 守卫；`NULL` 的行为归底层 C 库（见 §2 第 3 条），std 不定义、不回退为 shim。
- `.m.ct` 是 C 边界，允许直接调用 libc；`.h.ct` 不动，不新建 shim、不新建单元。
- 不新增模块；不改 `String` / `Str`（内建层）；不复制内建声明。

## 4. 验收

| # | 判据 | 命令 | 阈值 |
| --- | --- | --- | --- |
| 1 | 输出与换行 | 夹具断言 `print()` 无尾换行、`println()` 恰一个 `\n` | 逐字节相等 |
| 2 | 返回值 | 成功时两者均 `>= 0`；向已关闭的 fd 写入失败时返回 `EOF` | 符号判断 |
| 3 | 不回归 | `bash tests/run.sh` | `25 passed, 0 failed` |
| 4 | 门禁 | `ct pkg check .` + `bash tools/check.sh all` | 除 g0/g9（规范仓迁移）外全绿 |
| 5 | 文档 | `std/str/README.md` 方法表补两行，写明返回值语义、`NULL` 行为由底层 C 库决定、与 `Str.println()` 的分工 | 行数/示例一致 |

## 5. 不做

- 不提供格式化（`print("%d")`）；格式化走 `std::num` 的 `to_str` 或 `std::io`。
- 不隐式 flush；不在错误时重试，错误按返回值交给调用方。
- 不为 `char *` 增加其它输出方法（`write` / `flush` 等）。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0010 |
| 状态 | superseded |
| 写者角色 | DEV |
| 落点 | `0.21.0` |
