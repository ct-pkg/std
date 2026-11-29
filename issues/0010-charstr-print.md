---
id: 0010
status: open
---

# Issue 0010：`CharStr` 补 `print()` / `println()`

| 项 | 值 |
| --- | --- |
| 编号 | 0010 |
| 状态 | **open**（待 DEV；新增公开 API，落 MINOR `v0-PH-21` / `0.21.0`） |
| 类型 | 功能新增（非破坏） |
| 版本落点 | `0.21.0`（下一个 phase，`MINOR == n` 自 `v0-PH-21` 起，见 D-005） |
| 提出日期 | 2026-11-29 |
| 来源 | 所有者 2026-11-29 指令 |

## 1. 需求

`std::str::CharStr`（宿主 `char *`）增加两个方法：

```ct
pub trait CharStr {
    ...
    void print();     /* 输出接收者的字节，不追加换行 */
    void println();   /* 输出接收者的字节，随后追加一个 '\n' */
}
```

## 2. 契约

| # | 约定 |
| --- | --- |
| 1 | 输出到 stdout，走与 `libc` 一致的缓冲语义；不额外 `fflush` |
| 2 | 接收者为 `NULL` 时为空操作（与模块其余方法「NULL 即 0」一致） |
| 3 | 错误不回报（签名由所有者定为 `void`）；调用方需要错误处理时改用 `std::io::Stdout` 的 `write` |
| 4 | 不修改接收者，不分配内存 |
| 5 | 与内建 `Str.println()` 语义一致（普通打印走字符串类型本身），两者按宿主类型区分，不互相替代 |

## 3. 实现约束

- 只改 `std/str/CharStr.m.ct`：在 trait 加两个 `void` 方法，在 `map trait` 里映射到 `fputs(s, stdout)` / `puts(s)`；前导补 `#include <stdio.h>`。
- `.m.ct` 是 C 边界，允许直接调用 libc；`.h.ct` 不动，不新建 shim、不新建单元。
- 不新增模块；不改 `String` / `Str`（内建层）；不复制内建声明。

## 4. 验收

| # | 判据 | 命令 | 阈值 |
| --- | --- | --- | --- |
| 1 | 输出与换行 | 夹具断言 `print()` 无尾换行、`println()` 恰一个 `\n` | 逐字节相等 |
| 2 | NULL 接收者 | `char *p = 0; p.print(); p.println();` | 不崩溃、无输出 |
| 3 | 不回归 | `bash tests/run.sh` | `25 passed, 0 failed` |
| 4 | 门禁 | `ct pkg check .` + `bash tools/check.sh all` | 除 g0/g9（规范仓迁移）外全绿 |
| 5 | 文档 | `std/str/README.md` 方法表补两行，并说明与 `Str.println()` 的分工 | 行数/示例一致 |

## 5. 不做

- 不提供格式化（`print("%d")`）；格式化走 `std::num` 的 `to_str` 或 `std::io`。
- 不隐式 flush；不在错误时静默重试。
- 不为 `char *` 增加其它输出方法（`write` / `flush` 等）。
