applies-to: v0.28.0

# ISO C17 缺口表（v0-PH-9 T1）

状态词：`covered`（已有 Ct 接口）、`direct`（宏/类型，直接调 C）、`partial`（部分覆盖）、
`missing`（待补）、`na`（变参/语言机制，不封装）。

| 头文件 | 现状 | 缺口 / 处置 |
| --- | --- | --- |
| `assert.h` | `direct` | `assert` 是宏；文档写直调 |
| `complex.h` | `blocked` | 探针见 `docs/iso-c-probes.md`；Ct 无复数类型，等语言侧 |
| `ctype.h` | `covered` | 14 个方法；无缺口 |
| `errno.h` | `covered` | `errno` / `strerror` / `perror`（perror 在 T3） |
| `fenv.h` | `covered` | `Fenv` 已交付舍入模式与异常标志 |
| `float.h` | `direct` | 宏；不封装 |
| `inttypes.h` | `direct` | 类型与格式宏；不封装 |
| `iso646.h` | `direct` | 宏；不封装 |
| `limits.h` | `direct` | 宏；不封装 |
| `locale.h` | `covered` | `setlocale` / `localeconv` |
| `math.h` | `partial` | `erf` / `erfc` / `tgamma` / `lgamma` / `nextafter` 已补；`is_finite` / `is_normal` 等分类宏仍不单独包装 |
| `setjmp.h` | `na` | 跳转语义无法映射；文档写直调风险 |
| `signal.h` | `covered` | `signal` / `raise` / `alarm` 在 process |
| `stdalign.h` | `direct` | 宏；不封装 |
| `stdarg.h` | `na` | 变参；不封装 |
| `stdatomic.h` | `covered` | `concurrency::atomic`（独立包，`AtomicInt` / `AtomicFlag`，seq_cst）；std 不再持有该模块 |
| `stdbool.h` | `direct` | 宏；不封装 |
| `stddef.h` | `direct` | `size_t` / `NULL` 等；不封装 |
| `stdint.h` | `direct` | 定长整数；不封装 |
| `stdio.h` | `covered` | `tmpfile` / `setvbuf` / `freopen` / `perror` / `temp_name`（`mkstemp`）/ `fgets` / `fputs` 已交付；`putc` / `getc` 用 `write_char` / `read_char` |
| `stdlib.h` | `covered` | `div` / `ldiv` / `lldiv`（Ct 值类型）、`aligned_alloc`、`at_quick_exit` / `quick_exit`、`rand` / `srand` 已交付 |
| `stdnoreturn.h` | `direct` | 宏；不封装 |
| `string.h` | `partial` | `strspn` / `strcspn` / `strpbrk` / `strcoll` / `strxfrm` 已补；`strtok` / `strtok_r` 归 core deferred（issue 0028） |
| `tgmath.h` | `na` | 泛型宏；只写直调说明 |
| `threads.h` | `blocked` | C11 可选，与 pthread 重叠；等语言侧 |
| `time.h` | `covered` | UTC 字段、`timegm`、`now_timespec`、`asctime` / `ctime` 已交付；ISO `timespec_get` 以 `now_timespec` 等价提供 |
| `uchar.h` | `blocked` | Ct 无 `char16_t` / `mbstate_t`，等语言侧 |
| `wchar.h` | `covered` | 转换、分类与 `File` 宽字符流 I/O（`fwide` / `fgetwc` / `fputwc` / `fgetws` / `fputws`）已交付 |
| `wctype.h` | `covered` | T6 已补 7 个 `isw_*` 与 `towupper` / `towlower` |

## 优先级

1. `string` / `stdio` / `stdlib` / `time`：日常使用频率最高，先做。
2. `uchar` / `wctype` / `fenv`：平台差异小，可做。
3. `complex` / `threads`：仍为语言侧阻塞；`stdatomic` 的语言阻塞已解除（Ct 1.2.1 的 `atomic T`），
   模块已随 `v0-PH-22` 交付。
