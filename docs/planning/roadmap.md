applies-to: v0.28.0

# `std` Roadmap（规范版）

| 项 | 值 |
| --- | --- |
| 性质 | 路线图；由主编维护，phase 卡片从本表立项 |
| 当前版本 | `0.28.0`（`v0-PH-28` 收口；`0.27.0` 是上一 phase） |
| 当前 phase | `v0-PH-28` 已收口（`0.28.0`）；`v0-PH-27` 已收口（`0.27.0`） |
| 已发布的 PATCH | `0.26.1`（无 tag，V-7；D-015）：Ct 1.4.2 下限；`0.23.1`（annotated `v0.23.1`）：ct 1.3.0 兼容（issue 0017）+ fs errno（issue 0018）+ `tests/str` 已删除（core 归属） |
| 进行中的下一步 | 当前无 open phase；`strtok` 归 core deferred |
| 版本偏移 | 已收敛：自 `v0-PH-21` 起 `MINOR == n`；`v0-PH-17`–`20` 记永久空号（D-005） |
| 规范版本 | 2.0.0 |

## 1. 范围

`std` 的交付面是 **ISO C17 标准库 + POSIX.1-2017**（变参函数除外），按 Ct 的调用形态呈现：

- **ISO C17 头文件**：`assert` / `complex` / `ctype` / `errno` / `fenv` / `float` / `inttypes` /
  `iso646` / `limits` / `locale` / `math` / `setjmp` / `signal` / `stdalign` / `stdarg` / `stdatomic` /
  `stdbool` / `stddef` / `stdint` / `stdio` / `stdlib` / `stdnoreturn` / `string` / `tgmath` /
  `threads` / `time` / `uchar` / `wchar` / `wctype`。
- **POSIX.1-2017 头文件**：`aio` / `dirent` / `dlfcn` / `fcntl` / `fnmatch` / `glob` / `grp` /
  `iconv` / `langinfo` / `mqueue` / `netdb` / `poll` / `pthread` / `pwd` / `regex` / `sched` /
  `semaphore` / `spawn` / `sys/mman` / `sys/resource` / `sys/select` / `sys/socket` /
  `sys/statvfs` / `sys/time` / `sys/utsname` / `termios` / `unistd` 等。
- **不在范围**：变参函数（`scanf` / `printf` / `sprintf` 族）、Windows 原生 API、C++ 标准库、
  Unicode 规范化 / 字素簇（归语言侧或上层包）。

> 该范围由 `docs/decisions/D-002-scope-iso-c-posix.md` 裁定；此前的 §2.9 “POSIX 长尾不包装”
> 由本表取代。

## 2. 已完成

| 期 | 版本 | 内容 | 状态 |
| --- | --- | --- | --- |
| `P0` | `0.4.0` | 改名与删除 | 已发布（`v0.4.0`） |
| `P1` | `0.5.0` | `str` 内存方法、`num` ctype、`math` 新族 | 已发布（`v0.5.0`） |
| `P2` | `0.6.0` | `env` / `process` / `errno` / `locale` / `wchar` | 开发里程碑，未打 tag |
| `P3` | `0.7.0` | stdio `File` / `FileDesc` | 开发里程碑，未打 tag |
| `P4` | `0.8.0` | `fs` 补全与 `Dir` | 开发里程碑，未打 tag |
| `P5` | `0.9.0` | `time` 与 `Timer` | 开发里程碑，未打 tag |
| `P6` | `0.10.0` | 资源对象 `Drop` 收口、`Socket` 别名 | 开发里程碑，未打 tag |
| `P7` | `0.11.0` | `net` TCP + UDP | 已发布（`v0.11.0`） |

历史阶段保留 `P0`–`P7` 标签（存量豁免，不迁移为 `v0-PH-*`）。

## 3. 新 phase

| phase | 主题 | 版本 | 状态 | 卡片 |
| --- | --- | --- | --- | --- |
| `v0-PH-8` | 工程规范纳管（G0–G9） | `0.12.0` | 已收口 | [card](../phases/v0-PH-8/card.md) |
| `v0-PH-9` | ISO C17 补全 | `0.13.0` | 已收口 | [card](../phases/v0-PH-9/card.md) |
| `v0-PH-10` | POSIX 核心：线程 / 同步 / 内存映射 / 多路复用 | `0.14.0` | 已收口 | [card](../phases/v0-PH-10/card.md) |
| `v0-PH-11` | POSIX 服务：uname / rlimit / statvfs / fnmatch / dlfcn | `0.15.0` | 已收口 | [card](../phases/v0-PH-11/card.md) |
| `v0-PH-12` | POSIX 服务续：pwd / grp / sched / shm / termios / glob | `0.16.0` | 已收口 | [card](../phases/v0-PH-12/card.md) |
| `v0-PH-13` | POSIX 异步：aio / posix_spawn | `0.17.0` | 已收口 | [card](../phases/v0-PH-13/card.md) |
| `v0-PH-14` | POSIX mqueue | `0.18.0` | 已收口 | [card](../phases/v0-PH-14/card.md) |
| `v0-PH-16` | `std::str` 的 `CharStr` 改名与内建层边界对齐 | `0.20.0` | 已收口 | [card](../phases/v0-PH-16/card.md) |
| `v0-PH-21` | 移除 `std::str` + ct 1.2 语法对齐（函子、清单键、`core::`、`own`、特性复核） | `0.21.0` | 已收口（`v0.21.0`） | [card](../phases/v0-PH-21/card.md) |
| `v0-PH-22` | `std::atomic`（第 20 个模块，C11 基线，seq_cst 首版） | `0.22.0` | 已收口（`v0.22.0`） | [card](../phases/v0-PH-22/card.md) |
| `v0-PH-23` | spec 2.0 全门禁接线与评审核对（g2/g3/g5/g6、台账、旧规范、发布纪律） | `0.23.0` | 已收口（`v0.23.0`） | [card](../phases/v0-PH-23/card.md) |
| `v0-PH-24` | 门禁完整性二期（g8 六子检查、版本状态文件、g1/g4/g8 单一判据、负例、0005 口径） | `0.24.0` | 已收口（`v0.24.0`） | [card](../phases/v0-PH-24/card.md) |
| `v0-PH-25` | atomic 拆分到 `ct/concurrency`；std 回到 C99/POSIX 基线 | `0.25.0` | 已收口（`v0.25.0`） | [card](../phases/v0-PH-25/card.md) |
| `v0-PH-26` | stdio 收尾（`fgets` / `fputs` / `temp_name`）与 Ct 术语统一 | `0.26.0` | 已收口（`v0.26.0`） | [card](../phases/v0-PH-26/card.md) |
| `v0-PH-27` | ISO C17 剩余缺口（stdlib / time / math） | `0.27.0` | 已收口（`v0.27.0`） |
| `v0-PH-28` | 宽字符 I/O、原子写、UTF-8 列宽 | `0.28.0` | 已收口（`v0.28.0`） | [card](../phases/v0-PH-27/card.md) |

`v0-PH-22` 已收口：`std::atomic`（第 20 个模块，C11 基线，seq_cst 首版），收口版本 `0.22.0`，annotated tag `v0.22.0`。`0.22.1` 是收口后的 PATCH（issue 0016：glibc 严格 C11 下 POSIX shim 修复），按 V-7 破例打 annotated fix tag `v0.22.1`（AGENTS 0.3 deviation）。`v0-PH-8`–`v0-PH-16`、`v0-PH-21`、`v0-PH-22` 已收口（`v0-PH-15` 未开卡，`0.19.0` 是官方身份发行（D-004 例外），号位不复用）。`0.21.1` 是 `v0-PH-21` 之后的 PATCH 修复（`tests/run.sh` 按夹具隔离 `--outdir`，issue 0011），不占 phase 号、不打 tag。G0/G9 已随 spec 2.0 迁移转绿（issue 0012），D-006 开卡放宽已收敛。ISO C 的 `complex`/`threads`/`uchar` 与 `madvise` 仍为 language-side / platform blocked（不是 phase）。

`v0-PH-23` 已收口（`0.23.0`，annotated tag `v0.23.0`）：收敛审核人 2026-12-02 的评审发现，
把 `g2/g3/g5/g6` 接入 `spec.py`、`check.sh all` 纳入 `spec.py selftest`、补齐 16 个 issue
台账、删除 1.17 旧规范副本、固化发布纪律（AGENTS 0.4）。`tests/run.sh` 26/26，
`gates: 10 ok, 0 failed/blocked; spec.py selftest ok`，`spec.py selftest` 71/71。

## 4. 各期目标

### v0-PH-8 工程规范纳管

把本仓纳入 1.17.0 规范：G0 落地、G0–G9 可执行、phase 卡片/验收/决策/台账可用；存量文档与
历史提交按 `AGENTS.md` 的 deviation 豁免。**不改 std 的 API。**

### v0-PH-9 ISO C17 补全

先产出“ISO C17 头文件 × 现状”的逐项缺口表，再按缺口实现：

- 缺失头文件族：`fenv` / `complex` / `uchar` / `wctype` / `stdatomic` / `threads`（C11）/ `inttypes`+`stdint`。
- `string.h` 缺口：`strspn` / `strcspn` / `strpbrk` / `strcoll` / `strxfrm` / `strtok_r`（POSIX）。
- `stdio.h`：`fgets` / `fputs` / `temp_name`（`mkstemp`）已交付；`putc` / `getc` 用 `write_char` / `read_char`。
- `stdlib.h` 缺口：`div` / `ldiv` / `lldiv` / `aligned_alloc` / `at_quick_exit` / `quick_exit` / `rand` 族。
- `time.h` 缺口：UTC 侧（`gmtime` / `timegm`）、`timespec_get`、`clock_getres`（POSIX）。
- `math.h` / `float.h` / `limits.h`：宏与边界值的登记，不新增运行时类型。

### v0-PH-10 POSIX 核心

`pthread`（线程、mutex、cond、rwlock、once、key）、`semaphore`、`sys/mman`（`mmap` / `munmap` /
`mprotect` / `msync` / `madvise`）、`poll` / `sys/select`。C 结构体（`pthread_mutex_t`、
`pthread_cond_t`、`pollfd`、`fd_set`）用**不透明句柄 + 显式 `*_free`/`destroy`**，不建 Ct 值类型；
回调（线程启动）走 `void *`。

### v0-PH-11 POSIX 服务

`aio`、`mqueue`、`shm`、`sched`、`sys/resource`、`sys/utsname`、`unistd` 的 `sysconf` / `getrusage` /
`times`、`glob` / `fnmatch`、`regex`（可选）、`dlfcn`、`spawn` / `posix_spawn`、`pwd` / `grp`、
`termios`、`statvfs`。`aiocb` 同样用不透明句柄 + 访问器。

## 5. 版本规则

- 新 phase 的 `version-minor` 写 `n`；`v0-PH-8`–`v0-PH-16` 的收口版本按 `MINOR = n + 4` 计算
  （偏移 deviation）；自 `v0-PH-21` 起偏移废止，`MINOR == n`（D-005）。
- 每个 phase 收口一个 MINOR；PATCH 只记 fix；纯文档不 bump。
- phase 收口打 annotated tag `v<版本>` 并推送；分支推送仍须用户指令。

## 6. 外部依赖

无。`POSIX` 与 `ISO C` 都由宿主 libc 提供；平台差异（macOS 无 `timer_t`、无 `SO_NOSIGPIPE` 等）
按 phase 卡片的“已知风险”处理，必要时不实现并写明原因（`deferred` 需写触发条件）。

`v0-PH-26` 已收口（`0.26.0`，annotated tag `v0.26.0`）：stdio 收尾与 Ct 术语统一；`v0-PH-25` 已收口（`0.25.0`，annotated tag `v0.25.0`）：atomic 拆分到 `ct/concurrency` 0.1.0，std 19 模块、24/24；`v0-PH-24` 已收口（`0.24.0`，annotated tag `v0.24.0`）：六个 `g8` 子检查落地，三份版本状态文件接通，
`g1/g4/g8` 等价比对与负例入库，issue 0005 口径统一。`tests/run.sh` 25/25，gates 10/10。


`v0-PH-27` 已收口（D-016）：stdlib `div` / `quick_exit`、time `asctime` / `ctime`、
math `erf` / `tgamma` / `nextafter`。wchar I/O、strtok、原子写、UTF-8 列宽分别登记为
0025–0028；前两者为 `v0-PH-28` 候选，后两者为设计候选。


`v0-PH-27` 已收口（`0.27.0`，annotated tag `v0.27.0`）：stdlib `div` / `quick_exit`、
time `asctime` / `ctime`、math `erf` / `tgamma` / `nextafter`；`tests/run.sh` 24/24。
 `v0-PH-28` 候选保持 wchar I/O（0025）与 strtok（0028）。
