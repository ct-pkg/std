# `std` — Ct 标准库（ct-pkg 包）

`std` 是**源码库**，不是 `ct` 二进制的一部分：`import std::io::File` 只在显式 `-I` 下解析，
编译器没有默认搜索路径。仓库根就是包根，`std/` 子目录是命名空间根。

## 1. 定位与边界

- 十九个模块：`io` / `fs` / `utf8` / `num` / `math` / `search` / `arena` / `test` /
  `env` / `process` / `errno` / `locale` / `wchar` / `time` / `net` / `mmap` / `poll` /
  `posix` / `thread`。
- 两种实现形态，机制不同，不要互相套用：
  - **C 宿主映射**（`.m.ct` + 同名 `.shim.h`）：`io` / `fs` / `utf8` / `num` / `math` /
    `search` / `env` / `process` / `errno` / `wchar` / `time` 的方法层。接收者是 C 已有类型
    （`char *`、`int`、`double` …），调用点直接展开成 C 调用。
  - **Ct 自有类型**（`.h.ct`）：`arena` / `test` 的值类型，以及资源句柄 `io::File` /
    `io::FileDesc`、`fs::Dir`、`locale::LocaleHandle`、`time::Timer`；`net::Socket` 是
    `FileDesc` 的别名。`Arena` / `Test` 走 trait + vptr，资源句柄用固有 `impl` + `use Drop`
    （无 vptr）。
- 容器不在本包：`core::Vec<T>` / `core::Map<K,V>` / `core::MapEntry<K,V>` 等属编译器内置层（`lib/core/`），
  随编译器预解析，不需要 import、也不需要 `-I`。std 不重复定义这些类型，也不在 `core::Str` 上加方法层。
- 两条分工：`core::String` / `core::Str` / `core::U16String` / `core::U16Str` 归内建层 `lib/core`，`std::utf8` 只做
  `char *` 的 UTF-8 解码/编码、不定义类型；普通打印用 `core::Str.println()`，`std::io::Stdout`
  只用于流与文件句柄。
- 范围已扩到 **ISO C17 + POSIX.1-2017**（变参除外）；新 phase 与逐项清单见
  [`docs/planning/roadmap.md`](docs/planning/roadmap.md)。正则只做不透明句柄，不做 Ct 语法糖。
- 不提供：堆字符串类型、Unicode 规范化 / 字素簇、变参 `scanf`/`printf` 族。
- 不分配内存的模块（`fs` / `utf8` / `num` / `math` 的文本化）一律写调用方缓冲区，
  容量不足返回 `-1`。

## 2. 依赖与安装

`ct.pkg`：

```
name = std
publisher = ct
ns-root = .
version = 0.29.0
licence = MIT
requires = ct >= 1.5.0
c-boundary = allow
leaks = warn
ldflags = -lm
```

平台验证记录见 [platform-validation.md](docs/design/platform-validation.md)（2026-11-19 的快照，ct v0.67.0）；
0.23.1 的下限是 ct 1.3.0，macOS arm64 / ct 1.3.0 实测 `bash tests/run.sh` 25/25（2026-12-04）。

`requires` 不做强制校验：实测 ct 1.3.0 上把 `requires` 写成 `ct >= 99.0.0`，`ct build` 仍以 0 退出。
能否编译取决于所装编译器是否带对应能力——0.23.x 需要 ct 1.3.0 的生成符号与 `lib/core/CharStr.m.ct`。
`ldflags` 里的 `-lm` 给 `std::math` 用，在 libm 已并入 libc 的平台上
是空操作。

`publisher` 与 `ns-root` 属于替换旧 `-I vendor/<包名>` 的新包机制（需求 SP-002 / SP-003）：
发布方是 `ct`（规范名 `ct/std`），命名空间根就是包根自身（`import std::<mod>::<Unit>` 里的 `std/` 段来自目录树，
不由这个键提供）。**ct 0.67.0 时代（历史）**这两个键会被静默忽略——`read_manifest` 只认
`name` / `version` / `dep` / `requires` / `ldflags`，未知键直接跳过；ct 0.73 起 `publisher`
参与 store 路径（`ct/std`）与 lock 行。

### 安装

```sh
ct get ct/std@0.29.0   # 解析并写入 ct.lock
ct verify              # 核对 store 与 lock 的摘要
ct install             # 打印建议的构建命令
```

`ct install` 会打印构建命令；include 根由 `ct.lock` 自动补，示例里不再手写 `-I`
或 `vendor/` 路径：

```sh
ct build src/main.ct -o main --std=c11 --cflags "-Wall -Wextra"
```

store 布局是 `$CT_HOME/pkg/ct/std/0.29.0`，包的命名空间根仍是其中的 `std/` 子目录；
两层合起来正好还原 `import std::io::File`。

### 在包根内开发

本仓库根就是包根，直接指 `-I .`：

```sh
ct build -I . src/main.ct -o /tmp/main --std=c11 --cflags "-Wall -Wextra -D_DEFAULT_SOURCE"
```

`-D_DEFAULT_SOURCE` 是 glibc 的要求：`-std=c11` 是严格 ANSI 模式，会把
`setenv` / `fileno` / `readlink` / `truncate` 等 POSIX 声明藏起来。macOS 的 clang
默认暴露它们，Linux/GCC 不会；`tests/run.sh` 已带这个宏。

### 离线 / 钉版本

把 `ct.lock` 提交；CI 里用 `ct verify` 核对 store 与 lock，即可离线构建。
需要某个具体版本时，在 `ct.pkg` 里写 `dep = ct/std@0.29.0` 并提交 `ct.lock`。

### 当前发布状态

`0.29.0`（`v0-PH-29`）是当前包版本：迁移到 Ct 1.5.0，shim 导出改为 `stdpkg_*`；`0.28.0`（`v0-PH-28`）是上一版本：`File` 宽字符流 I/O、`Fs.write_atomic`、`Utf8Ops.count_columns`；`0.27.0`（`v0-PH-27`）是上一版本：补齐 stdlib `div` 族、`quick_exit`、`time asctime/ctime`、math `erf` / `tgamma` / `nextafter`；`0.26.1`（PATCH）是上一版本：编译器下限抬到 Ct 1.4.2，启用 `Str.from_char_str` / `from_bytes` / `CharStr.to_str` 与修复后的 `CharStr` codegen；`0.26.0`（`v0-PH-26`）是上一版本：stdio 收尾（`fgets` / `fputs` / `temp_name`）与 Ct 术语统一；`0.25.0`（`v0-PH-25`）是上一版本：将 `std::atomic` 移入独立的 `ct/concurrency` 0.1.0，std 回到 C99/POSIX 基线，模块数 20 → 19；`0.24.0`（`v0-PH-24`）是上一版本：门禁完整性二期（六个 g8 子检查、版本状态文件、g1/g4/g8 等价比对、issue 0005 口径）；API 不变。`0.23.1`（PATCH，issues 0017/0018）是上一修复：修复 ct 1.3.0 的 `ct_std_*` 生成符号、把 `tests/str` 移出 std 门禁、`std::fs` 的 errno 快照；`0.23.0`（`v0-PH-23`）是上一发布：把 `g2` / `g3` / `g5` 切到 `tools/spec.py`、`check.sh all` 纳入 `spec.py selftest`、16 个 issue 补齐台账字段、删除 1.17 旧规范副本、固化发布纪律；API 与 `0.22.1` 相同。`0.22.1`（PATCH，issue 0016）是上一修复：修复 glibc 严格 C11 下 POSIX shim 缺 `-D_DEFAULT_SOURCE` 与 `<sys/types.h>` 导致的 Linux/GCC 构建失败；API 与 `0.22.0` 相同。`0.22.0`（`v0-PH-22`）是上一 phase 收口：新增第 20 个模块 `std::atomic`（C11 基线，`AtomicInt` / `AtomicFlag`，seq_cst 首版），测试 26/26。`0.21.1`（PATCH，issue 0011）是此前修复：`tests/run.sh` 每次 `ct build` 使用独立 `--outdir`，消除共享 `.ctbuild` 造成的假红；API 与 `0.21.0` 相同。`0.21.0`（`v0-PH-21`）是上一次 phase 收口：移除 `std::str` 模块，`char *` 的方法由编译器内建层 `lib/core` 提供，需 ct 1.2.1。`0.20.2` 是上一次修复（ct 1.2 strict 边界兼容，按 V-7 不打 tag）；`0.20.0` 是最近发布 tag（`v0-PH-16`：`String` → `CharStr` 的改名，历史）。`0.19.0`（官方包身份 `ct/std`）与 `0.18.0` 及更早的 `v0.18.0` 仍保留。`0.11.0` 及更早的 `0.6.0`–`0.10.0` 是开发里程碑（只有 `v0.11.0` 打了 tag）。
`0.13.0`（`v0-PH-9`）补 ISO C17 的 string/stdio/stdlib/time/wctype/fenv 缺口；`0.12.0`（`v0-PH-8`）只做工程规范纳管；`0.11.0`（P7）补全 `std::net`：TCP/UDP 工厂、`bind_to` /
`listen_backlog` / `accept`、`send_to` / `receive_from`、`send_message` / `receive_message`、
`resolve_host` / `parse_ip`、超时与 `set_option`；`Socket` 仍是 `FileDesc` 别名。同时补齐 P1 漏项
`std::str`（历史）的 `parse_long` / `parse_long_long` / `parse_unsigned_long` / `parse_real`、
`reverse_find_char` / `compare_ignore_case`，以及 `Float` / `Real` 的 `exp2`。至此
`docs/roadmap.md` 的 P0–P7 全部完成。`0.10.0`（P6）收口四个资源对象的 `Drop` 模板（统一经幂等
`close()`），新增 `Timer.close()`，并把 `std::net::Socket` 声明为 `std::io::FileDesc` 的同义
别名。`0.9.0`（P5）新增 `std::time`：`Time` namespace 的时钟、日历、
格式化与 `from_parts`，以及 `Timer`（周期/一次性、`SIGEV_SIGNAL` 或 `setitimer` 回退、
`defer { delete }` 释放）。`0.8.0`（P4）补全 `std::fs`：`access` / `read_link` / `resize` /
`set_mode` / `size` / `mode` / `modification_time` / `is_readable` / `is_writable` / `resolve_path`、
`scan_directory` 流式回调、`Dir` 目录流与 `Stat` 元数据镜像；`read_file` / `write_file` 改名
`read` / `write`。`0.7.0`（P3）把 `std::io` 的资源句柄改成 Ct struct：`File`（`FILE *`）
与 `FileDesc`（fd）都带 `use Drop` 与幂等 `close()`；新增 `seek` / `tell` / `rewind_start` /
`at_end_of_file` / `has_error` / `clear_error` / `read_char` / `write_char` / `unread_char` /
`read_line` / `write_line` / `flush`、`adopt_file` / `adopt_file_desc` 与 FileDesc flag 常量；
`own` 只能由自由工厂初始化（方法调用不行，1.2.1 实测仍如此）；只作语句调用时优先 `own`，
捕获方法返回值、转存或传参时用 `defer { delete }` 或 `delete`（1.2.1 上 F-5 仍会丢掉 Drop）。
`0.6.0`（P2）新增五个模块：`std::env`（环境变量复制式读写）、
`std::process`（身份、`fork` / `execute*` / `system` / `wait*`、信号、`pipe_open`）、
`std::errno`（`errno` 与 `strerror`）、`std::locale`（`LocaleHandle` + `apply` / `conventions`）、
`std::wchar`（多字节↔宽字符）。`0.5.0`（P1）补全 `char` 的 7 个 ctype 谓词、`char *` 的
`copy_from` / `move_from` / `fill` / `compare_with` / `find_byte` / `compare_prefix` /
`split_into`，以及 `Float` / `Real` 的完整方法族；数学改为只提供方法形态，
`is_inf` 改名 `is_infinite`，新增 `std::search`（`qsort` / `bsearch`）。
`0.4.0`（P0）是破坏性改名与删除批：`String` trait 改为 `CStrOps`（`0.20.0` 起统一为 `CharStr`），`len` 改为 `length`，
`open` 改为 `open_file`，大小写转换改为 `uppercase` / `lowercase`，删除 `to_string` 与
`std::io` 的变参 `printf`。`0.3.2` 只统一了包身份与许可，`publisher` 改为 `std`，API 无变化。
`v0.1.0` 仍指向旧接口（大小写转换方法原地改写、
`copyFrom` 仍在、`requires` 为 0.20.0），不要拿它配本 README。
索引只收录每个仓库最高的 `v*` tag，不保留历史版本，所以老编译器无法从索引取到与它兼容的旧版 std；
需要旧版时只能用 `file://` 路径安装，或手工 checkout 对应 tag。

## 3. 快速开始

跨四个模块的完整程序：写文件、读回来、转大写、打印字节数。

```ct
import std::fs::Fs;
import std::num::Num;
import std::io::Stdout;

int main(void)
{
    char buf[64];
    char word[16];
    char count[16];
    char line[128];
    char tmp[128];
    char *path = "/tmp/std-overview.txt";
    char *s = "ct-pkg";
    int n;

    path.write(s);
    n = path.read(buf, 64);
    buf.uppercase(word, 16);
    n.to_str(count, 16);

    "file=".concat(buf, line, 128);
    line.concat(" bytes=", tmp, 128);
    tmp.concat(count, line, 128);
    line.concat(" upper=", tmp, 128);
    tmp.concat(word, line, 128);
    std::io::Stdout.puts(line);
    return 0;
}
```

`ct build` 实际执行的 `cc` 行（本机实测，路径随检出位置变化）：

```
'cc' -std=c99 -Wall -Wextra -I '/Users/samxx/vscspace/ct-pkg/std/std/str' -I '/Users/samxx/vscspace/ct-pkg/std/std/fs' -I '/Users/samxx/vscspace/ct-pkg/std/std/num' -I '/Users/samxx/vscspace/ct-pkg/std/std/io' '.ctbuild/main.c' '-o' '/tmp/std-doc-verify/bin/overview'
```

输出：

```text
file=ct-pkg bytes=6 upper=CT-PKG
```

接收者必须写成变量（`path`、`buf`、`n`、`word`）。本包下限是 **ct 1.5.0**（`char *` 的方法来自
内置层 `lib/core/CharStr.m.ct`；实测 1.5.0 上 `tests/run.sh` 24/24，2026-12-09）；字面量接收者
`"abc".length()` 从 0.20.0 起可用。

## 4. API 全表（按宿主分组）

### 4.1 模块索引

| 模块 | 入口 import | 宿主 | 方法数 | 文档 |
| --- | --- | --- | --- | --- |
| `std::io` | `std::io::File` / `FileDesc` / `Stdout` | namespace、`char *`、`File *`、`FileDesc *` | 6 + 1 + 15 + 8 | [io/README.md](std/io/README.md) |
| `std::fs` | `std::fs::Fs` / `Dir` / `Stat` | `char *`、`Dir *`、`Stat *` | 17 + 7 + 4 | [fs/README.md](std/fs/README.md) |
| `std::utf8` | `std::utf8::Utf8Ops` | `char *` | 3 | [utf8/README.md](std/utf8/README.md) |
| `std::num` | `std::num::Num` | `int` / `long` / `long long` / `char` | 6 × 3 + 14 | [num/README.md](std/num/README.md) |
| `std::math` | `std::math::Real`（`Float` / `Real`） | `float` / `double` | 35 + 39 | [math/README.md](std/math/README.md) |
| `std::search` | `std::search::Search` | `char *` + 元素大小 | 2 | — |
| `std::arena` | `std::arena::Arena` | `Arena *` | 4 | [arena/README.md](std/arena/README.md) |
| `std::test` | `std::test::Test` | `Test *` | 5 | [test/README.md](std/test/README.md) |
| `std::time` | `std::time::Time` / `Timer` | namespace、`int`、`Timer *` | 14 + 2 + 4 | [time/README.md](std/time/README.md) |
| `std::net` | `std::net::Socket` | `FileDesc *`（别名）、`char *` | 17 + 2 + 1 | [net/README.md](std/net/README.md) |
| `std::env` | `std::env::Env` | namespace | — | [env/README.md](std/env/README.md) |
| `std::process` | `std::process::Process` | namespace | — | [process/README.md](std/process/README.md) |
| `std::errno` | `std::errno::Errno` | namespace | — | [errno/README.md](std/errno/README.md) |
| `std::locale` | `std::locale::LocaleHandle` | `LocaleHandle *`、namespace | — | [locale/README.md](std/locale/README.md) |
| `std::wchar` | `std::wchar::Wchar` | namespace、`char *`、`wchar_t *` | — | [wchar/README.md](std/wchar/README.md) |
| `std::mmap` | `std::mmap::Mmap` | namespace | — | 内部模块，不承诺 API |
| `std::poll` | `std::poll::Poll` | namespace | — | 内部模块，不承诺 API |
| `std::posix` | `std::posix::Posix` | namespace | — | 内部模块，不承诺 API |
| `std::thread` | `std::thread::Thread` | namespace | — | 内部模块，不承诺 API |

十九个模块中，`mmap` / `poll` / `posix` / `thread` 为**内部模块**：随包交付且有夹具，但不承诺
API 稳定性、不提供 README；公开它们需要单独的 phase（补 README 与 API 表）。

`core::Vec<T>` / `core::Map<K,V>` 不在表里，因为它们是编译器内置层，不属于本包（见 §1、§5.4）。

### 4.2 `char *` 宿主（59 个方法，名字全局共享）

同一接收者类型上，**方法名不能重复**：任意两个可见 trait 声明同名方法，调用点就报
`ambiguous type-host map for method 'x' on type 'char *'`。按名字判定，不看参数个数。
给 `char *` 新增 trait 前先查这张表。

| 模块 | 方法 |
| --- | --- |
| `core::CharStr`（内建层 `lib/core`） | `length` `len` `find` `find_char` `reverse_find_char` `starts_with` `ends_with` `copy` `slice` `concat` `lowercase` `uppercase` `compare` `span_of` `span_not_of` `find_any` `compare_locale` `transform_locale` `compare_ignore_case` `copy_from` `move_from` `fill` `compare_with` `find_byte` `compare_prefix` `split_into` `to_int` `to_double` `parse_long` `parse_long_long` `parse_unsigned_long` `parse_real` `print` `println` |
| `FsOps` | `exists` `read` `write` `list` `mkdir` `remove` `rename` `access` `read_link` `resize` `set_mode` `size` `mode` `modification_time` `is_readable` `is_writable` `resolve_path` |
| `PathDir`（`std::fs`） | `open_dir` |
| `ConnectText`（`std::net`） | `connect` |
| `IpText`（`std::net`） | `parse_ip` |
| `Utf8Ops` | `decode` `count_codepoints` `encode` |
| `Path`（`std::io`） | `open_file` |
| `PathFileDesc`（`std::io`） | `open_as_file_desc` |

合计 34 + 17 + 1 + 1 + 1 + 3 + 1 + 1 = **59**（`split_into` 是便利层，不是 libc 映射）。`errno` 访问器不在 `char *` 上：它是每翻译单元一份的全局值，
挂在 namespace 宿主（`std::fs::FsEnv.get_last_error()`，见 §4.3）。`const char *` 也匹配同一宿主：
类型键丢掉顶层 `const`，但 `core::CharStr` 里已没有任何写接收者的方法，字面量接收者不会踩到只读内存。

### 4.3 其它宿主

| 宿主 | trait / 入口 | 方法 |
| --- | --- | --- |
| namespace `std::time` | `Time` | `now_seconds` `now_nanoseconds` `diff_seconds` `sleep_milliseconds` `get_cpu_ticks` `year` `month` `day` `hour` `minute` `second` `day_of_week` `format` `from_parts` |
| `int` | `IntTimer` | `make_timer` `make_timer_once`（`std::time`） |
| namespace `std::io` | `Stdout` | `puts` `putchar` `getchar` `fflush` `write` `write_line` `fputs` |
| namespace `std::fs` | `FsEnv` | `get_last_error`（最近一次 `std::fs` 调用的 `errno` 快照，成功为 0） |
| `File *` | `impl File`（Ct struct + `Drop`） | `read` `write` `close` `seek` `tell` `rewind_start` `at_end_of_file` `has_error` `clear_error` `read_char` `write_char` `unread_char` `read_line` `fgets` `fputs` `write_line` `flush`；`temp_name` 是 namespace 工厂 |
| `FileDesc *` | `impl FileDesc`（Ct struct + `Drop`） | `read` `write` `seek` `tell` `close` `raw_file_desc` `send` `receive` |
| `Dir *` | `impl Dir`（Ct struct + `Drop`） | `next` `rewind` `close` `tell` `seek` `path` `enter` |
| `Stat *` | `impl Stat`（纯值） | `is_regular` `is_directory` `is_symlink` `is_other` |
| `Timer *` | `impl Timer`（Ct struct + `Drop`） | `start` `stop` `remaining` `close` |
| `Socket *` | `pub type Socket = FileDesc;` | 与 `FileDesc *` 同一套方法，另加 `bind_to` `bind_to_address` `listen_backlog` `accept` `local_address` `local_port` `shutdown_*` `set_option` `set_reuse_address` `set_*_timeout` `send_to` `receive_from` `send_message` `receive_message` |
| namespace `std::net` | `Net` | `resolve_host` |
| `int` | `Int` | `abs` `clamp` `max` `min` `to_str` `to_base` |
| `long` | `Long` | 同上 6 个 |
| `long long` | `LLong` | 同上 6 个 |
| `char` | `Char` | `is_digit` `is_alpha` `is_space` `is_upper` `is_lower` `is_alnum` `is_punct` `is_print` `is_graph` `is_cntrl` `is_blank` `is_xdigit` `uppercase` `lowercase` |
| namespace `std::search` | `Search` | `sort` `binary_search`（接收 `char *` + 元素大小；比较器是函子 `(const void *, const void *) => int`） |
| `float` | `Float` | 35 个（`abs` … `is_nan` `is_infinite`，全表见 [math/README.md](std/math/README.md#4-api-全表)） |
| `double` | `Real` | 与 `Float` 相同的 35 个，另有 `scale_by_power_of_two` `split_exponent` `split_fraction` `to_str`（共 39 个） |

`int` / `long` / `long long` 与 `char` 是四个独立宿主，同名方法跨宿主允许（`n.to_str(buf, cap)` 与
`c.is_digit()` 互不冲突）；`char` 不会提升成 `int`。

### 4.4 失败返回

- 缓冲区不够：`-1`，**不截断**（`num.to_str` 是唯一的例外，它按带容量的格式化语义静默截断；
  `num.to_base` 不截断，放不下返回 `NULL`）。
- 查询未命中：`-1`（`fs.exists` 是 `0` / `1`）。
- 路径是目录：`fs.read` 返回 `-1`，不会把目录当空文件给出 0 字节的「成功」。
- 打开失败：`NULL`（`path.open_file`）。
- 出错不 abort，不设 `errno`。

## 5. 教程正文（跨模块）

### 5.1 四种调用形态

| 形态 | 例子 | 说明 |
| --- | --- | --- |
| `char *` 上的值方法 | `s.length()`、`path.exists()`、`buf.encode(cp, cap)` | 最常用；`encode` 的接收者是输出缓冲区 |
| 命名空间函数 | `std::io::Stdout.puts(s)`、`std::search::Search.sort(base, n, size, cmp_int)` | 必须带全命名空间 |
| 资源句柄（Ct struct + `Drop`） | `File *f = path.open_file("w")`，再 `f->write(...)` / `f->close()`；或 `own File *f = std::io::open_file(...)` | 指针 + `use Drop`；`close()` 幂等，`Drop` 释放，方法用 `->` |
| Ct 自有类型 | `ap->alloc(8)`、`tp->report()` | 先声明值再取地址；裸 `malloc` 的 vptr 是垃圾 |

### 5.2 两种实现，两个代价

**映射式**（`.m.ct` + `.shim.h`）：shim 里全是 `static inline`，实现按消费方复制一份
（断点要下在消费者里），`std_*` 不再是外部符号，跨语言 FFI 需要自己再导出一层。
好处是零开销：`s.length()` 在调用点就是 `std_str_len(s)`，没有 wrapper、没有 vtable、布局不变。

**原生 OO**（`.h.ct`）：`use Trait` 会给结构体尾部追加 vptr（`use Drop` 是例外，只置位、不加
vptr），本机实测 `sizeof(Arena) == 32`、`sizeof(Test) == 16`、`sizeof(File) == 8`；vptr 出现在导出头里。方法永远不能被内联，
这是机制属性。堆对象不能裸 `malloc` 后直接调方法（vptr 是垃圾，实测段错误），先声明值或赋复合字面量。

### 5.3 字节与码点

`core::CharStr.length()` 数字节，`Utf8Ops.count_codepoints()` 数码点。同一段 `"é"` 是 `length() == 2`、
`count_codepoints() == 1`。两个名字不能互换。
需要按字符遍历时用 `decode` 拿到步长，累加字节偏移。

### 5.4 容器与测试

容器是**编译器内置**的，不在本包、不需要 import：`core::Vec<T>`、`core::Map<K,V>`、`core::MapEntry<K,V>` 由
`lib/core/Vec.h.ct` 提供（编译模式预解析，`ct build` 自动加载）。用法：

```ct
import std::num::Num;
import std::io::Stdout;

int main(void)
{
    Vec<int> v;
    Map<char *, int> m;
    int *vslot;
    int *slot;
    int value;
    char buf[16];

    v.h = 0;                       /* 局部结构体不自动清零 */
    v.push(4);
    v.set(0, 5);
    vslot = v.at(0);
    value = *vslot;
    value.to_str(buf, 16);
    std::io::Stdout.puts(buf);
    v.release();

    m.h = 0;
    m.put("one", 1);
    slot = m.get("one");
    if (slot) {
        value = *slot;
        value.to_str(buf, 16);
        std::io::Stdout.puts(buf);
    }
    m.release();
    return 0;
}
```

注意两点：内置层要求编译器能找到 `lib/core/Vec.h.ct`（`CT_CORE_DIR`、当前目录下的 `lib/core/`，
或输入文件旁的 `../lib/core/`），找不到时报的是 `use of an undeclared variable` 而不是
「内置层缺失」（ct-lang SH-76）；局部声明的 `core::Vec`/`core::Map` 不自动清零，先写 `v.h = 0`。

`arena` / `test` 仍是本包的原生 OO：先声明值、取地址，再调方法，`Arena` 用 `reset()` /
`free_all()`，`Test` 无资源。资源句柄 `File` / `FileDesc` / `Dir` / `Timer` 是 Ct struct +
`use Drop` + 幂等 `close()`。句柄只作语句调用时优先写 `own File *f = std::io::open_file(...)`；
捕获方法返回值、转存或传参时写 `defer { delete h; }`（1.2.1 上 F-5 仍会丢掉 Drop；见
[资源裁定](docs/design/decision-resource-ownership.md) 与
[特性复核](docs/design/ct-1.2-feature-review.md)）。
有界实现溢出返回 `-1`。详见各自 README。

## 6. 常见配方

| 任务 | 写法 | 模块 |
| --- | --- | --- |
| 字符串长度 | `s.length()` | 内建 `core::CharStr` |
| 子串 | `s.slice(start, end, buf, cap)`（半开区间） | 内建 `core::CharStr` |
| 大小写转换 | `s.lowercase(out, cap)` / `s.uppercase(out, cap)`，返回 0 / -1 | 内建 `core::CharStr` |
| 字符串转数字 | `s.to_int()` / `s.to_double()` | 内建 `core::CharStr` |
| 数字转文本 | `n.to_str(buf, cap)` | `std::num` |
| 进制转换 | `n.to_base(16, buf, cap)` | `std::num` |
| 读整个文件 | `path.read(buf, cap)` | `std::fs` |
| 流式读写 | `path.open_file("r")` → `f.read(...)` → `f.close()` | `std::io` |
| 遍历码点 | `p.decode(&cp)` 返回步长 | `std::utf8` |
| 编码码点 | `buf.encode(cp, cap)`，自己补 NUL | `std::utf8` |
| 取整 | `x.floor()` / `x.ceil()` / `x.round()` | `std::math` |
| 可往返浮点文本 | `x.to_str(buf, cap)` | `std::math` |

## 7. 排错

### 7.1 字面量接收者

```ct

int main(void)
{
    int n = "abc".length();
    return n;
}
```

```text
main.ct:5:1: error: method receiver must be a variable, an element, a call or a field chain
```

这个错误来自低于 0.20.0 的编译器（v0.19.1 只接受变量、元素、调用、字段链作接收者）；本包下限
是 **ct 1.5.0**。先写 `char *s = "abc";` 再 `s.length()`。调用结果可以直接继续当接收者：
`s.length().to_str(buf, cap)` 合法（`s.length()` 是调用）。

### 7.2 忘了 import

```ct
int main(void)
{
    char *s = "abc";
    return s.length();
}
```

```text
main.ct:4:1: error: no method 'length' for type 'char *'
```

`char *` 的方法由编译器内建层提供（ct 1.2.1 起），不需要 import；旧写法 `import std::str::CharStr;` 会得到一条「已移入内置层」的警告，0.21.0 起该单元已从本包删除。

### 7.3 同名方法冲突

两个可见 trait 在同一宿主上声明同名方法时，调用点报
`ambiguous type-host map for method 'x' on type 'char *'`，并列出两个 `.m.ct`。
只 import 不调用不报错。按 4.2 节的表查名字，改掉新方法的名字。

### 7.4 链接失败

`std::math` 调用 `sqrt` / `fabs` / `isnan` / `isinf`。libm 单独提供的平台上需要 `-lm`：
`ct build ... --ldflags "-lm"`，或用 `ct install` 打印的命令（`ct.pkg` 的 `ldflags` 已带）。

## 8. 术语表（Glossary）

按本包的实际用法收录，不追求通用编程词典。术语列保留源码里的原名；「本包中的所指」只写
本包能对上的类型、方法或文件。

| 术语 | 含义 | 本包中的所指 |
| --- | --- | --- |
| `std` | 包名，也是 `import` 的命名空间前缀 | 仓库根是包根，`std/` 子目录是命名空间根；`import std::io::File` 对应 `std/io/File.h.ct` |
| `.m.ct` | 映射式单元：只接受 `#include` / `#define` 作前导，没有函数体，方法经 `map trait` 转发 | `fs/Fs.m.ct`、`utf8/Utf8Ops.m.ct`、`io/Stdout.m.ct`、`io/Path.m.ct`、`io/FileDescFactory.m.ct`、`math/Real.m.ct`、`num/Num.m.ct`、`env/Env.m.ct` |
| `.h.ct` | 可写 `pub struct` / `impl` / 自由函数与函数体的单元；资源句柄用它 | `arena/Arena.h.ct`、`test/Test.h.ct`、`io/File.h.ct`、`io/FileDesc.h.ct`、`locale/LocaleHandle.h.ct` |
| `host`（宿主） | 方法挂载的接收者类型；同一宿主上方法名必须唯一 | `char *`、`int` / `long` / `long long` / `char`、`float` / `double`、`File *`、`FileDesc *`、`Arena *`、`Test *`，以及 namespace `std::io` / `std::search` / `std::process` |
| `map trait` | `.m.ct` 专有声明，把 trait 方法逐条映射成 C 调用，调用点展开，没有 vtable | `CharStr.m.ct` 的 `map trait CharStr for type char *`、`Path.m.ct` 的 `map trait Path for type char *`、`Stdout.m.ct` 的 `map trait Stdout for namespace std::io` |
| `pub trait` | 方法集声明；映射式里配 `map trait`，原生 OO 里配 `impl` 或固有 `impl X` | `core::CharStr`、`FsOps`、`Utf8Ops`、`Path`、`PathFileDesc`、`Stdout`、`Int` / `Long` / `LLong` / `Char`、`Float` / `Real`、`Search`、`ArenaOps`、`TestOps` |
| `impl` | 为已声明的 `pub trait` 写方法体的块；`impl X { ... }` 是固有方法（无 vptr） | `Arena.h.ct` 的 `impl ArenaOps for Arena`、`Test.h.ct` 的 `impl TestOps for Test`、`File.h.ct` 的 `impl File` |
| `use` | `struct ... use Trait` 把 vtable 指针追加到结构体尾部；`use Drop` 只置位、不加 vptr | `struct Arena { ... } use ArenaOps`、`struct File { ... } use Drop` |
| `vptr` | 由 `use` 追加的 vtable 指针，方法调用经它间接分派 | 生成代码里的 `__vptr`，以及导出头里的 `__arenaops_vptr`；`sizeof(Arena) == 32`（24 字节字段 + 8 字节 vptr） |
| `shim` | 与 `.m.ct` / `.h.ct` 同名的 `.shim.h`，C 实现在里面且是 `static inline`，每个消费单元各复制一份 | `CharStr.shim.h`、`Fs.shim.h`、`File.shim.h`、`FileDesc.shim.h`、`LocaleHandle.shim.h`、`Process.shim.h` |
| `pub type` | Ct 侧的类型别名，只改 Ct 名字，不改任何 C 符号 | `FileDescFactory.m.ct` 的 `pub type FileDescHandle = struct std_io_FileDesc;`：映射单元用它命名 `.h.ct` 生成的 C tag |
| `File` / `FileDesc` | 包内两个资源句柄：`File` 包 `FILE *`，`FileDesc` 包 fd；都是 Ct struct + `use Drop` | `File *` 用 `->read` / `->write` / `->close`；`FileDesc *` 用 `->read` / `->send` / `->raw_file_desc` |
| `handle`（句柄）与裸指针 | 句柄是包装私有 C 状态的 Ct 指针，只能经方法使用；裸指针没有附加语义 | `File *` / `FileDesc *` 是句柄，`->close()` 关闭内部资源；`char *` / `void *` 是裸指针，`f->close()` 不是 `free(f)` |
| `char *` | 全仓共享的映射宿主，任何模块都能往上挂 trait，代价是方法名全局唯一 | `core::CharStr`、`FsOps`、`Utf8Ops` 和 `Path` 都映射到它上面；新增方法前先查 §4.2 |
| `type key`（类型键） | 编译器给宿主去重的键，丢弃顶层 `const` | `const char *` 与 `char *` 是同一宿主；字面量能直接作接收者，因为 `core::CharStr` 没有写接收者的方法 |
| `borrow`（借用） | 只保存指针，不复制，也不负责释放 | 本包的 `fs` / `utf8` / `num` / `math` 只写调用方缓冲区、不保存指针；内建 `core::Vec` / `core::Map`（不属于本包）的元素与键是借用，`release` 不回收它们 |
| `ownership`（所有权） | 资源由谁负责释放 | 资源句柄只作语句调用时优先 `own`；捕获方法返回值、转存或传参时写 `defer { delete h; }`（覆盖落出 / return / break / continue；1.2.1 实测 F-5 仍在）。`own` 只认自由工厂（方法调用不行）；`Arena.free_all()` 与内建容器的 `release` 仍由调用方负责 |
| `cap` | 容量；单位随宿主而变 | `core::CharStr` / `FsOps` 与 `num` / `math` 的文本化方法是缓冲区字节数（含结尾 NUL 的位置）；`Utf8Ops.encode` 的 `cap` 只是可用字节数，不写 NUL；`Arena` 的 `init` 参数是首块字节数 |
| `length()` | 当前长度；单位随宿主而变 | `core::CharStr.length()` 数字节（不含 NUL）；内建 `core::Vec` / `core::Map` 的长度查询数元素 / 条目 |
| `n` | 结构体字段或方法参数里的计数值 | `read` / `write` / `copy_to` / `alloc` 的 `n` 参数是字节数 |
| `arena` | bump 分配器及其生命周期 | `std::arena` 的 `Arena`：`init(block)` 拿第一块（`block < 16` 按 16），`alloc(n)` 返回 8 字节对齐且不初始化的内存，`reset()` 释放副块并保留首块，`free_all()` 全部释放 |
| `slice` | 取子串；结果是写进调用方缓冲区的状态码，不是视图 | `core::CharStr.slice(start, end, out, cap)` 按字节取半开区间 `[start, end)`，结果写入 `out` 并补 NUL；越界或放不下返回 `-1` |
| `codepoint`（码点） | UTF-8 里一个字符的编号；一个码点占 1..4 字节，码点数不等于字节数 | `Utf8Ops.count_codepoints()` 数码点，`decode()` 返回本次消耗的 1..4 字节，`encode()` 写 1..4 字节且不补 NUL；解码拒绝代理区（U+D800..U+DFFF）和超过 U+10FFFF 的值 |
| `NUL` | 值为 0x00 的字节，C 字符串的终止符，不是 `NULL` 指针 | `length()` 不计 NUL，`cap` 必须给它留位置；`read` / `write` / `encode` 都不自动补 NUL |
| `iterator`（迭代器） | 遍历容器的游标；本包没有实现 | 本包不提供容器；内建 `core::Vec` / `core::Map` 用 `foreach (v)` 的 `item` / `i` 绑定遍历，没有迭代器对象。最接近的失效规则是 `Arena.alloc()` 的指针在 `reset()` / `free_all()` 后作废 |
| `literal receiver`（字面量接收者） | 直接拿字面量作方法接收者 | `"abc".length()`；0.20.0 起可用，本包下限 1.5.0。v0.19.1 报 `method receiver must be a variable, an element, a call or a field chain` |
| `chaining`（链式调用） | 把一个方法调用的结果继续当接收者 | `s.length().to_str(buf, cap)` 合法，因为 `s.length()` 是调用而不是字面量 |
| `Drop` | 语言内建的析构钩子 | 资源句柄 `File` / `FileDesc` / `Dir` / `Timer` 用 `use Drop` + 显式 `impl Drop`（调幂等 `close()`）；`Arena` 仍用显式 `reset()` / `free_all()` |

## 9. 限制与未支持

- **索引只收录最新 tag**：没有历史版本，老编译器取不到匹配的旧版 std。
- **`requires` 只告警**：装得上不代表文档示例能编译。
- **编译器下限 1.5.0**：0.29.x 的 `char *` 方法由内置层 `lib/core/CharStr.m.ct` 提供，实测 1.4.2 上
  `tests/run.sh` 24/24（2026-12-09）；`core::Str.println()` 同样是 1.2 的内建出口。历史下限（0.21.0 之前）：
  `.h.ct` 单元自己的 `<base>.shim.h` 从 0.64.0 起（ct-lang PH-65），跨单元 `Drop` 0.48.0，
  `own` 工厂 0.49.0，`pub type IoFile` 别名 0.20.3，字面量接收者 0.20.0，内置容器 0.30.0。
- **`char *` 方法名全局共享**：新增 trait 必须避开 59 个已有名字（§4.2）。
- **`const` 不参与类型键**：字面量能直接当 `core::CharStr` 接收者，因为该 trait 没有写接收者的方法。
- **`num.to_str` 静默截断**：容量不够得到短文本，不报错。
- **容器不在这里**：本包的自有类型是 `Arena` / `Test` 与资源句柄 `File` / `FileDesc` / `Dir` / `LocaleHandle` / `Timer`（`Socket` 为别名）；泛型容器是编译器的内置层，
  需要编译器能找到 `lib/core/Vec.h.ct`（见 §5.4），找不到时报 `use of an undeclared variable`。

## 10. 版本与变更记录

| 版本 | 状态 | 变更 |
| --- | --- | --- |
| `0.29.0` | 已打 `v0.29.0` | **`v0-PH-29`**：Ct 1.5.0、`stdpkg_*` shim 前缀；测试 24/24。 |
| `0.28.0` | 已打 `v0.28.0` | **`v0-PH-28`**：宽字符 I/O、原子写、UTF-8 列宽；测试 24/24。 |
| `0.27.0` | 已打 `v0.27.0` | **`v0-PH-27`**：stdlib/time/math ISO C 缺口；测试 24/24。 |
| `0.26.1` | 无 tag（PATCH，V-7） | **Ct 1.4.2 下限**：`Str.from_char_str` / `from_bytes` / `CharStr.to_str`、修复 slice/compare codegen；issue 0019/0021；测试 24/24。 |
| `0.26.0` | 已打 `v0.26.0` | **`v0-PH-26`**：`File.fgets` / `File.fputs` / `Stdout.fputs`、`temp_name` 改 `mkstemp`、Ct 术语；测试 24/24。 |
| `0.25.0` | 已打 `v0.25.0` | **`v0-PH-25`**：`std::atomic` 拆分到 `ct/concurrency` 0.1.0；std 19 模块、24/24；不再有包级 C11。 |
| `0.24.0` | 已打 `v0.24.0` | **`v0-PH-24`**：六个 `g8` 子检查、版本状态文件、g1/g4/g8 等价比对、issue 0005 口径；测试 25/25，gates 10/10。 |
| `0.23.1` | 已打 `v0.23.1` | **ct 1.3.0 兼容**：shim 改用 `ct_std_*`、`tests/str` 归还 core、`fs` errno 快照；`requires` 抬到 1.3.0；测试 25/25。 |
| `0.23.0` | 已打 `v0.23.0` | **`v0-PH-23`**：`g2/g3/g5` 接 `spec.py`、`check.sh all` 纳入 `spec.py selftest`、16 个 issue 补台账字段、删除 1.17 旧副本、固化发布纪律；测试 26/26，gates 10/10，spec selftest 71/71；API 不变。 |
| `0.22.1` | 已打 `v0.22.1`（V-7 破例 fix tag） | **Linux/GCC C11 POSIX 修复**：`std/fs/Fs.shim.h` 补 `<sys/types.h>`；`tests/run.sh` 与 bootstrap seed 补 `-D_DEFAULT_SOURCE`；消费方构建示例同步。issue 0016；API 不变。 |
| `0.22.0` | 已打 `v0.22.0` | **`v0-PH-22`**：新增第 20 个模块 `std::atomic`（C11 基线，`AtomicInt` / `AtomicFlag`，seq_cst 首版）；`AtomicFlag` 为 4 字节 Ct 自有类型；消费方需 `--std=c11`（D-007，issue 0014）；测试 26/26。 |
| `0.21.1` | 无 tag（fix，V-7） | **测试门禁修复**：`tests/run.sh` 每次 `ct build` 使用 `--outdir` 按夹具隔离生成物，修复共享 `.ctbuild` 导致的 `thread` 假红；issue 0011。 |
| `0.21.0` | 已打 `v0.21.0` | **`v0-PH-21`**：移除 `std::str`；ct 1.2 对齐（search 函子、`c-boundary` / `leaks`、`core::` 拼写、`own` 夹具、特性复核）。 |
| `0.20.2` | 无 tag（fix，V-7） | **ct 1.2.1 兼容**：`Test` / `Arena` 去掉 `.h.ct` 的 libc include，`FileDesc` 的 `self` 返回加显式转换；`requires` 保持 `0.67.0`。issue 0009。 |
| `0.20.1` | 无 tag（fix，V-7） | **门禁 PATCH 修复**：`g8` 接受未打 tag 的 PATCH，`g6` 去掉 `0.19.x` 硬编码；见 issue 0006 / D-004。 |
| `0.20.0` | 已打 `v0.20.0` | **`v0-PH-16` 改名（BREAKING，历史）**：`std::str::String` → `std::str::CharStr`，单元改为 `CharStr.m.ct` / `CharStr.shim.h`；方法名与 C 符号不变，不留兼容别名。0.21.0 起该单元已移入内建层并删除。 |
| `0.19.0` | 已打 `v0.19.0` | **官方包身份归一**：`publisher = ct`，规范名 `ct/std`；版本 0.19.0，API 无变化。 |
| `0.18.0` | 已打 `v0.18.0` | **`v0-PH-14` POSIX mqueue**：Linux 真实 mqueue，macOS stub + `mq_supported()`。 |
| `0.17.0` | 已打 `v0.17.0` | **`v0-PH-13` POSIX 异步**：aio 句柄、posix_spawn；mq 归 `v0-PH-14`。 |
| `0.16.0` | 已打 `v0.16.0` | **`v0-PH-12` POSIX 服务续**：pwd/grp、sched、shm、termios、glob；aio/mq/posix_spawn 归 `v0-PH-13`。 |
| `0.15.0` | 已打 `v0.15.0` | **`v0-PH-11` POSIX 服务**：uname / rlimit / statvfs / fnmatch / dlfcn；aio/mq/shm/sched/spawn/termios/pwd/grp/glob 归 `v0-PH-12`。 |
| `0.14.0` | 已打 `v0.14.0` | **`v0-PH-10` POSIX 核心**：`mmap`/`munmap`/`mprotect`/`msync`、`poll` 句柄、`select`、pthread thread/mutex/cond、匿名 semaphore；句柄全 `void *` + 显式 free。 |
| `0.13.0` | 已打 `v0.13.0` | **`v0-PH-9` ISO C17**：`strspn`/`strcspn`/`strpbrk`/`strcoll`/`strxfrm`、`tmpfile`/`tmpnam`/`setvbuf`/`freopen`/`perror`、`rand`/`srand`/`div`/`aligned_alloc`、UTC/`timegm`/`timespec`、宽字符分类、`fenv`；complex/atomic/threads/uchar 按探针 deferred 到 PH-10。 |
| `0.12.0` | 已打 `v0.12.0` | **`v0-PH-8` 工程规范纳管**：G0–G9 门禁脚本、phase/验收/决策/台账、D-001 存量豁免与版本偏移、ISO C + POSIX 范围与 PH-9…PH-11 路线图。API 无变化。 |
| `0.11.0` | 已打 `v0.11.0` | **P7 net**：TCP/UDP 工厂与 `bind_to` / `listen_backlog` / `accept` / `local_address` / `local_port`；`send_to` / `receive_from` / `send_message` / `receive_message`；`shutdown_*`、`set_option` / `set_reuse_address` / `set_*_timeout`；`resolve_host` / `parse_ip`。`Socket` 保持 `FileDesc` 别名。同时补齐 `std::str`（历史）的 `parse_long` / `parse_long_long` / `parse_unsigned_long` / `parse_real`、`reverse_find_char` 与 `compare_ignore_case`（P1 漏项），以及 `Float` / `Real` 的 `exp2`。 |
| `0.10.0` | 未发布（开发里程碑，未打 tag） | **P6 资源模板收口**：`File` / `FileDesc` / `Dir` / `Timer` 的 `Drop` 统一调用幂等 `close()`；`Timer` 新增 `close`；`std::net::Socket` 声明为 `FileDesc` 别名（无新类型）。 |
| `0.9.0` | 未发布（开发里程碑，未打 tag） | **P5 time**：`Time` namespace（`now_*` / `diff_seconds` / `sleep_milliseconds` / `get_cpu_ticks` / 日历字段 / `format` / `from_parts`）与 `Timer`（`make_timer` / `make_timer_once` + `start` / `stop` / `remaining`；无回调，到期走信号）。 |
| `0.8.0` | 未发布（开发里程碑，未打 tag） | **P4 fs 补全**：路径方法补 10 个；`read_file`/`write_file` → `read`/`write`；新增 `Dir`（`own` 工厂 + 字符串工厂）与 `Stat` 字段镜像；`scan_directory` 流式回调；`resolve_path` 为词法绝对路径。 |
| `0.7.0` | 未发布（开发里程碑，未打 tag） | **P3 stdio 资源化**：`IoFile` 退役，`File` / `FileDesc` 改为 Ct struct + `use Drop`；补全 seek/tell/EOF/错误位/字符与行 IO/flush/adopt；方法调用改 `->`；`own` 只认自由工厂。 |
| `0.6.0` | 未发布（开发里程碑，未打 tag） | **P2 五个新模块**：`std::env` / `std::process` / `std::errno` / `std::locale` / `std::wchar`；`LocaleHandle` 用 `own` + `Drop`，`apply` 明确为进程全局副作用。 |
| `0.5.0` | 已打 `v0.5.0` | **P1 补齐**：`Char` 新增 7 个谓词；`CStrOps`（现 `CharStr`）新增 `copy_from` / `move_from` / `fill` / `compare_with` / `find_byte` / `compare_prefix` / `split_into`（`copy_to` 移除）；`Float` / `Real` 扩到完整 libm 方法族，七个生僻名改全称，`is_inf` → `is_infinite`，数学只保留方法形态；新增 `std::search`。 |
| `0.4.0` | 已打 `v0.4.0` | **破坏性改名与删除**（P0）：`String` → `CStrOps`（`0.20.0` 起为 `CharStr`）；`len` → `length`；`open` → `open_file`；`to_upper` / `to_lower` → `uppercase` / `lowercase`；删除 `to_string`（只剩 `to_str(out, cap)`）与 `std::io` 的变参 `printf`（`Io.h.ct` 移除，输出改用 `std::io::Stdout`）。 |
| `0.3.2` | 已打 `v0.3.2` | 包身份与许可统一：`publisher` 改为 `std`，许可改为 MIT（`LICENSE`、README 与各单元头部表述一并更新）；`ns-root` 与 API 无变化。 |
| `0.3.1` | 已打 `v0.3.1` | 文档修正：`0.3.0` 打 tag 后仍写着「未打 tag」，本版订正该状态并同步 `ct.pkg` 版本号；API 无变化（包摘要因文档与版本号变动而更新）。 |
| `0.3.0` | 已打 `v0.3.0` | **三处破坏性变更 + 四个新接口**（见 §10.1）：删除 `std::vec` / `std::map`（`Vec` / `Map` 已是编译器内置类型，重名会让消费者撞 `'Vec' is a built-in type and cannot be redeclared`）；全量改名到 `snake_case`（`char *` 宿主 25 个方法及其他宿主的同名方法）；`fs.read_file` 对目录返回 `-1`；新增 `mkdir` / `remove` / `rename` 与 `FsEnv.get_last_error`；`requires` 抬到 `ct >= 0.30.0`。 |
| `0.2.0` | 已打 `v0.2.0` | **破坏性变更**（见 §10.2）：大小写转换方法改为写 `out + cap`，移除 `copyFrom`，编译器下限提到 0.20.3。 |
| `0.1.0` | 已打 `v0.1.0`（旧接口） | 文档重写：包根 README 改为总览；十个模块 README 全部吸收各自教程并删除教程文件；新建 `math/README.md`。API 未变。 |

### 10.1 `0.3.0` 变更（删除 + 改名 + 一处行为修正 + 四个新接口）

**1) 删除 `std::vec` / `std::map`（BREAKING）**

`Vec<T>` / `Map<K,V>` / `MapEntry<K,V>` 自 ct **0.30.0** 起是编译器的内置层（`lib/std/Vec.h.ct`（历史），
编译模式预解析、`ct build` 自动加载，不需要 import 也不需要 `-I`），这三个拼写是保留名。
本包里的 `std/vec/Vec.h.ct`、`std/map/Map.h.ct` 是同一批容器的旧实现，任何消费者只要同时
加载内置层就会在解析期硬错：

```text
./std/vec/Vec.h.ct:47:1: error: 'Vec' is a built-in type and cannot be redeclared
```

因此 `0.3.0` 删除：

| 删除项 | 内容 |
| --- | --- |
| `std/vec/` | `Vec.h.ct`（`VecInt` / `VecStr`）、README |
| `std/map/` | `Map.h.ct`（`MapStrInt` / `MapIntPtr`）、README |
| `tests/vec/`、`tests/map/` | 各自 `main.ct` / `first.ct` / `guide.ct` / `coverage.ct` 夹具 |
| `tests/all/main.ct` | 去掉两处 import 与容器断言（改为注释指向内置层） |
| `tests/run.sh` | 布局检查的模块列表去掉 `vec` / `map` |

消费者迁移：

| `0.2.0`（已删） | 内置层等价写法 |
| --- | --- |
| `import std::vec::Vec;` + `VecInt v; vp->init();` | 删掉 import；`Vec<int> v; v.h = 0;`（局部声明不自动清零） |
| `vp->push(x)` / `vp->at(i, &x)` / `vp->free()` | `v.push(x)` / `v.at(i)`（返回 `int *`）/ `v.release()`；长度查询用内置层的对应方法 |
| `import std::map::Map;` + `MapStrInt m; mp->init(4);` | 删掉 import；`Map<char *, int> m; m.h = 0;` |
| `mp->put(k, v)` / `mp->get(k, &x)` / `mp->free()` | `m.put(k, v)` / `m.get(k)`（返回 `int *`）/ `m.release()`；长度查询用内置层的对应方法 |
| `MapIntPtr` 的 `free_fn` | 内置层没有逐值回调，`release` 只释放自身缓冲区，值由调用方负责 |

`requires` 同步从 `ct >= 0.20.3` 抬到 **`ct >= 0.30.0`**：内置容器从 0.30.0 才有
（ct-lang Phase 29，「泛型 struct + 内置 `Vec` / `Map`」，随 v0.30.0 合并发布；
`std` 在 0.30.0 之前不存在 `lib/std/`（历史），也没有保留名校验）。

**2) `fs.read_file` 对目录返回 `-1`**

`std::fs` 的 `read_file` 对**目录**以前是静默错值：POSIX 允许以只读方式打开目录，随后第一次读取
就得到 EOF，于是它返回 `0` 并给出空字符串，调用方看不出「这不是文件」。`0.3.0` 起在打开后对
文件描述符做一次 `fstat`，命中目录即返回 `-1`，与「打不开」「放不下」同一约定。

明确**没有**变的部分：

- 普通文件：仍然返回字节数并补 NUL；容量不足（含 NUL）仍返回 `-1`。
- 空文件：仍然返回 `0`，`out[0]` 为 NUL。
- 含 `'\0'` 的文件：仍然按字节读满、返回完整字节数，NUL 之后的字节照样写入缓冲区；截断发生在
  字符串层（`write_file` 按 `strlen` 写、`%s` 打印停在下个 NUL），本轮不动。
- 没有新增错误返回值：目录与其他失败一样只是 `-1`，原因可用 `FsEnv.get_last_error()` 查询。

**3) 全量改名到 `snake_case`（BREAKING）**

Ct 语言规范 §5.1「源码命名约定」把函数 / 方法统一到 `snake_case`（见 §11），本包相关方法随之改名，
不保留旧名、不提供别名——旧名与新名同宿主会触发
`ambiguous type-host map for method '<name>' on type 'char *'`，属性上也无法并存。

| 模块 | 旧名 → 新名 |
| --- | --- |
| `std::fs` | `readFile` → `read_file`、`writeFile` → `write_file` |
| `std::str`（历史） | `findChar` → `find_char`、`startsWith` → `starts_with`、`endsWith` → `ends_with`、`toLower` → `lowercase`、`toUpper` → `uppercase`、`copyTo` → `copy_to`、`toInt` → `to_int`、`toDouble` → `to_double` |
| `std::utf8` | `codepointCount` → `count_codepoints` |
| `std::num`（`int` / `long` / `long long`） | `toStr` → `to_str`、`toBase` → `to_base`（十进制文本方法进 `to_str`，不再单独存在） |
| `std::num`（`char`） | `isDigit` → `is_digit`、`isAlpha` → `is_alpha`、`isSpace` → `is_space`、`isUpper` → `is_upper`、`isLower` → `is_lower`、`toUpper` → `uppercase`、`toLower` → `lowercase` |
| `std::math`（`float` / `double`） | `isNan` → `is_nan`、`isInf` → `is_infinite`（`0.5.0` 定名）、`toStr` → `to_str`（可往返文本只保留写缓冲区的形态） |
| `std::arena` | `freeAll` → `free_all` |
| `std::test` | `checkTrue` → `check_true`、`checkEqInt` → `check_eq_int`、`checkEqStr` → `check_eq_str` |

`std::io` 的方法名本来就合规：`open_file` / `read` / `write` / `close`，以及 `puts` / `putchar` /
`getchar` / `fflush`（命中 §5.1 的 libc 直映射例外）。

**4) 新增 `mkdir` / `remove` / `rename` / `FsEnv.get_last_error`**

```ct
int mkdir(int mode);              /* 0 / -1；已存在也返回 -1（EEXIST），不静默成功 */
int remove();                     /* remove(3)：文件或空目录；非空目录 ENOTEMPTY，不递归 */
int rename(const char *to);       /* rename(2)：跨文件系统 EXDEV；POSIX 覆盖目标 */

int get_last_error();             /* std::fs::FsEnv.get_last_error()，见 §10.1 的错误约定 */
```

`mode` 必须显式传（`p.mkdir(0755)`）：映射不支持重载，同宿主不能有第二个 `mkdir`。

错误约定：每次 `std::fs` 调用都刷新 `get_last_error()` —— 成功置 `0`，系统调用失败记当次
`errno`，本模块自身的拒绝记 `EINVAL`（参数非法）/ `ERANGE`（缓冲区放不下）/ `EISDIR`（读目录）。
缓存是 shim 里每翻译单元一份的 `static int`，**非线程安全、不跨翻译单元共享**。

### 10.2 `0.2.0` 破坏性变更（BREAKING）

> 本节记录 `0.2.0` 当时的接口。当时的命名是小驼峰，`0.3.0` 起统一改为 `snake_case`
> （见 §10.1 第 3 条）；下文按现行拼写书写，旧名只在迁移对照里以中文描述。

升级到 `0.2.0` 前逐条核对：

1. **大小写转换方法换了签名**。旧写法是原地改写接收者、返回状态码；新写法与 `copy` 同构，
   接收者只读，结果写调用方缓冲区：
   `s.lowercase(out, cap)` / `s.uppercase(out, cap)`（`cap` 含结尾 NUL，放不下返回 `-1`）。
   好处是字面量接收者不再有写只读页的风险。
2. **`char *` 上的 `copyFrom` 已删除**。旧写法 `dst.copyFrom(src, n)` 改成 `src.copy_to(dst, n)`，
   语义完全等价（恰好 `n` 字节、不补 NUL、不查容量）。
3. **编译器下限从 0.19.1 / 0.20.0 提到 0.20.3**。`std::io` 的 `pub type IoFile = struct ct_io_file;`
   需要 0.20.3；字面量接收者需要 0.20.0。`ct.pkg` 的 `requires` 当时写的是 `ct >= 0.20.3`；
   0.3.0 起抬到 `ct >= 0.30.0`（见 §10.1）。
4. **`char *` 上的方法数从 15 降到 14**（少一个 `copyFrom`）。同宿主方法名唯一，新增 trait 前
   仍按 §4.2 查名。

迁移对照：

| `0.1.0` | `0.2.0` |
| --- | --- |
| 原地改写接收者的大小写转换 | `s.lowercase(out, cap)` / `s.uppercase(out, cap)`（`out` 是调用方缓冲区） |
| `dst.copyFrom(src, n)` | `src.copy_to(dst, n)` |

版本策略：

| 项 | 约定 |
| --- | --- |
| 版本号 | 独立 semver，从 `0.1.0` 起；与编译器版本号无关 |
| `0.x` 期间 | 破坏性改动走 minor（`0.1.0` → `0.2.0`），修复走 patch；不承诺向后兼容 |
| `1.0.0` 之后 | 破坏性改动走 major |
| tag | `v<version>`；索引只认 `v*` 且取最高一个 |
| 编译器下限 | `ct >= 1.5.0`，写在 `ct.pkg` 的 `requires` |

打 tag 之后索引里的摘要会覆盖包目录下除 `.git`、`vendor`、`.ctcache` 外的所有文件，
包括 `README.md`、`tests/`、`.github/`。所以打 tag 前必须让所有文件定稿；tag 之后任何文件改动
都需要新版本号和新 tag，否则 `ct verify` 会报摘要不一致。

## 11. 命名约定

函数 / 方法一律 `snake_case` 且以动作动词开头，类型 `PascalCase`，任何标识符位置都不用
小驼峰；直接映射 libc 的同名函数（`puts` / `putchar` / `getchar` / `fflush` / `sqrt` / `fabs` 等）
保留原名。

完整规则与评审判据见 **Ct 语言规范 §5.1「源码命名约定」**（`ct-lang/docs/language-spec.md`），
其适用范围覆盖 Ct 语言自身暴露的名字、`lib/core` 内置层、本包以及所有 ct-pkg 包。本包不再另立
一套规则：本节只记录执行口径，规范修订时以 §5.1 为准。

本包当前口径（`0.3.0` 起）：`char *` 宿主 25 个方法、其余宿主全部符合 §5.1 判据 1
（`^[a-z][a-z0-9_]*$`，首词为动词或 `get_` / `set_` / `has_` / `is_` / `to_` / `from_` 前缀）。

保留名豁免（**不是合规范例**，按规范 §5.1 的保留名条款处理，不随本条改名）：

- 内建 `core::CharStr` 的 `length()` —— 字符串长度查询的惯用名，首词不是动词，按保留名处理；
- `std::num` 的 `max()` / `min()` —— `0.2.0` 起的存量名，数学惯用词，首词不是动词，
  但已列入保留清单（Ct 侧同步补进 §5.1）。

除以上保留名与 libc 直映射外，本包没有任何首词非动词的方法。

## License

MIT（见 `LICENSE`）。

来源与授权确认：`std/` 源码源自 `ct-lang`（GPLv3）；经负责人确认，本包整体改为 MIT 发布。


## Ct 1.5.0 迁移

`0.28.0` 是最后支持 Ct 1.4.2 的版本；从 `0.29.0` 起要求 `ct >= 1.5.0`。
shim 导出的内部符号统一改为 `stdpkg_*`，不再占用 Ct 保留的 `std_*` 面；
Ct 生成类型（`std_io_File` 等）和 `ct_std_*` 符号不变。
