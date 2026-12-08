applies-to: v0.22.1

# ISO C17 缺口表（v0-PH-9 T1）

状态词：`covered`（已有 Ct 接口）、`direct`（宏/类型，直接调 C）、`partial`（部分覆盖）、
`missing`（待补）、`na`（变参/语言机制，不封装）。

| 头文件 | 现状 | 缺口 / 处置 |
| --- | --- | --- |
| `assert.h` | `direct` | `assert` 是宏；文档写直调 |
| `complex.h` | `blocked` | 探针见 `docs/iso-c-probes.md`；Ct 无复数类型，等语言侧 |
| `ctype.h` | `covered` | 14 个方法；无缺口 |
| `errno.h` | `covered` | `errno` / `strerror` / `perror`（perror 在 T3） |
| `fenv.h` | `missing` | T7：舍入模式、异常标志 |
| `float.h` | `direct` | 宏；不封装 |
| `inttypes.h` | `direct` | 类型与格式宏；不封装 |
| `iso646.h` | `direct` | 宏；不封装 |
| `limits.h` | `direct` | 宏；不封装 |
| `locale.h` | `covered` | `setlocale` / `localeconv` |
| `math.h` | `partial` | 35/39 方法；缺 `erf` / `erfc` / `tgamma` / `lgamma` / `remainder` / `nextafter` / `fdim` / `fma`；T2–T7 后按需补 |
| `setjmp.h` | `na` | 跳转语义无法映射；文档写直调风险 |
| `signal.h` | `covered` | `signal` / `raise` / `alarm` 在 process |
| `stdalign.h` | `direct` | 宏；不封装 |
| `stdarg.h` | `na` | 变参；不封装 |
| `stdatomic.h` | `covered` | `concurrency::atomic`（独立包，`AtomicInt` / `AtomicFlag`，seq_cst）；std 不再持有该模块 |
| `stdbool.h` | `direct` | 宏；不封装 |
| `stddef.h` | `direct` | `size_t` / `NULL` 等；不封装 |
| `stdint.h` | `direct` | 定长整数；不封装 |
| `stdio.h` | `covered` | `tmpfile` / `setvbuf` / `freopen` / `perror` / `temp_name`（`mkstemp`）/ `fgets` / `fputs` 已交付；`putc` / `getc` 用 `write_char` / `read_char` |
| `stdlib.h` | `partial` | 缺 `div` / `ldiv` / `lldiv` / `aligned_alloc` / `at_quick_exit` / `quick_exit` / `rand` / `srand`（T4） |
| `stdnoreturn.h` | `direct` | 宏；不封装 |
| `string.h` | `covered` | T2 已补 `strspn` / `strcspn` / `strpbrk` / `strcoll` / `strxfrm`；`strtok_r` 是 POSIX，归 PH-10 |
| `tgmath.h` | `na` | 泛型宏；只写直调说明 |
| `threads.h` | `blocked` | C11 可选，与 pthread 重叠；等语言侧 |
| `time.h` | `partial` | T5 已补 UTC 字段、`timegm`、`now_timespec`；`asctime` / `ctime` 仍缺 |
| `uchar.h` | `blocked` | Ct 无 `char16_t` / `mbstate_t`，等语言侧 |
| `wchar.h` | `partial` | 有转换；缺宽字符 I/O（T6 视成本） |
| `wctype.h` | `covered` | T6 已补 7 个 `isw_*` 与 `towupper` / `towlower` |

## 优先级

1. `string` / `stdio` / `stdlib` / `time`：日常使用频率最高，先做。
2. `uchar` / `wctype` / `fenv`：平台差异小，可做。
3. `complex` / `threads`：仍为语言侧阻塞；`stdatomic` 的语言阻塞已解除（Ct 1.2.1 的 `atomic T`），
   模块已随 `v0-PH-22` 交付。
