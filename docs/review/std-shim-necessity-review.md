applies-to: v0.23.0

# std SHIM 必要性评审报告

| 项 | 值 |
| --- | --- |
| 评审日期 | 2026-12-04 |
| 评审对象 | `/Users/samxx/trae-ws/std`，基线 `f3d9716` |
| 评审主题 | std 中 SHIM 函数是否必要、是否产生中间代码 |
| 评审性质 | 只评审，不改业务代码；本报告提交主张方评估 |
| 评审依据 | 全部 32 个 `.shim.h`、3 个 `.shim.c`、ct 1.2.6 实测、ct-lang 源码包 `docs/` |

---

## 0. 摘要

1. std 共有 **367 个已定位 SHIM 符号**：**283 个 `static inline`**（头文件内），**84 个 out-of-line**（3 个 `.shim.c`：Net 19、Process 37、Time 28）。
2. **没有死 SHIM**。367 个符号中有 11 个未被 `.ct` 直接引用，逐个核实均为内部 helper 或 header 包装的 callee。
3. **“薄封装不产生中间代码”在默认构建下不成立。** `ct build` 不传 `-O`（即 `-O0`），所有 `static inline` 都落成真实局部函数并被调用；3 个 `.shim.c` 的函数在任何优化级别下都是外部调用。
4. **绝大多数 SHIM 是必要的**，但原因不是“薄”，而是 ct 的边界模型与 ABI 适配；约 **70～100 个**属于“零语义纯常量/纯转发”，是唯一明确的“可削减”面。
5. **存在两个文档级风险**：
   - `c-boundary = allow` 与 ct 契约 D-032 冲突（`allow` 仅限 `selfhost/ct-ast` 与 `lib/core` 两个内部 manifest）；
   - ct 1.2.6 生成工厂符号改为 `ct_std_*`，导致 io/net/fs/iso_c/time 等构建失败（全量 18/26，详见 issue 0017 补充）。
6. 没有阻塞性的逻辑缺陷；但存在**阻塞性的版本兼容缺陷**——ct 1.3.0 下 `tests/run.sh` 仍为 18/26，发布前须先处置 issue 0017。

---

## 1. 评审范围与方法

### 1.1 范围

- 32 个 `std/*/*.shim.h`
- 3 个 `std/*/*.shim.c`：`Net.shim.c`、`Process.shim.c`、`Time.shim.c`
- 对应映射单元 `.m.ct`、`ct.pkg`、ct-lang 契约文档

### 1.2 方法

1. 逐个读取全部 shim，按“纯声明 / 宏 / `static inline` / 真实函数体”分类。
2. 用 `ct build --emit-c` 生成消费者 C，确认映射是直接调用（无 vtable、无接口值）。
3. 对同一夹具分别用 `-O0` 与 `-O2` 编译到汇编，统计对 `_std_*` 的调用次数（`bl` 指令）。
4. 用 `nm -g` 统计 `.shim.c` 的导出符号。
5. 用定义/引用正则对比，排查死代码。
6. 核对 ct 1.2.6 实际构建与 ct-lang `docs/` 中的 C 边界契约。

> 说明：汇编计数统计的是生成 `main.c` 中的调用点，不含被调函数的内部实现；用于判断“调用层是否存在”，不用于判断绝对性能。

---

## 2. 事实与量化

### 2.1 SHIM 规模

| 指标 | 实测值 | 证据 |
| --- | --- | --- |
| `.shim.h` 文件 | 32 | `find std -name '*.shim.h'` |
| `.shim.c` 文件 | 3 | 同上 |
| `static inline` 函数 | **283** | `grep -rhE '^static inline' std --include='*.shim.h' \| wc -l` |
| out-of-line 函数 | **84** | Net 19（定义行）、Process 37（`nm -g`）、Time 28（`nm -g`） |
| 唯一 SHIM 符号 | 367 | 283 inline + 84 out-of-line |
| 未被 `.ct` 引用 | 11 | 按本仓定义正则；内部 helper 或 header 包装的 callee，非死代码 |

### 2.2 默认构建没有优化

`ct build` 实际执行：

```text
'cc' -std=c99 -I ... main.c Test.c -o a.out
```

没有 `-O`，即 `-O0`。[tests/run.sh](/Users/samxx/trae-ws/std/tests/run.sh) 也只传 `--cflags "-Wall -Wextra -D_DEFAULT_SOURCE"`。

### 2.3 调用层实测（`-O0` vs `-O2`）

| 模块 | `-O0` 调用数 | `-O2` 调用数 | 形态 |
| --- | --- | --- | --- |
| fs | 60 | 14 | header-only |
| posix | 10 | **0** | header-only |
| thread | 13 | **0** | header-only |
| poll | 6 | **0** | header-only |
| mmap | 6 | **0** | header-only |
| utf8 | 22 | **0** | header-only |
| num | 38 | **0** | header-only |
| atomic | 4 | **0** | header-only |
| **time** | **20** | **20** | `.shim.c` |
| **process** | **31** | **31** | `.shim.c` |
| io / net | 未能测量 | 未能测量 | issue 0017 阻断 |

### 2.4 调用点形态

生成 C 是直接调用，符合设计文档“零开销、无 vtable”的描述：

```text
stdpkg_fs_exists((dir))
stdpkg_fs_read_file((file), (buf), (64))
```

即：[Fs.m.ct](/Users/samxx/trae-ws/std/std/fs/Fs.m.ct) 的 `map trait ... -> std_fs_*(...)` 在调用点展开为 C 调用，**没有额外的对象/分派层**。问题不在调用点，而在 shim 函数本身是否作为独立函数存在。

---

## 3. 逐模块必要性判定

| 模块 | 形态/数量 | 本质 | 判定 |
| --- | --- | --- | --- |
| fs/Fs | inline 24 | errno 快照、缓冲读写、目录拼接、词法路径折叠 | 必须（语义） |
| fs/Dir | inline 10 | `DIR*` 不透明、跳过 `.`/`..`、名字拷贝 | 必须（ABI） |
| fs/Stat | inline 1 | `struct stat` → 15 个标量出参 | 必须（ABI） |
| atomic | inline 7 | C11 `_Atomic` + seq_cst | 必须 |
| search | inline 2 | `qsort`/`bsearch` 函数指针 | 必须 |
| posix | inline 68 | `uname/rlimit/statvfs/dlfcn/pwd/grp/glob/termios/aio/spawn/mq` | 必须（大量 ABI） |
| thread | inline 16 | pthread 不透明句柄 + 自实现信号量 | 必须（含真实逻辑） |
| poll | inline 16 | `pollfd` / `fd_set` 不透明 | 必须（ABI） |
| mmap | inline 13 | `mmap` + `MAP_ANON` 平台差异 + 常量 | 必须（常量/平台） |
| wchar | inline 12 | `wchar_t` 宽度断言 + 双向转换 | 必须（ABI/语义） |
| math/Fenv | inline 14 | `fe*` + 舍入/异常常量 | 必须（常量） |
| math/Real | inline 2 | double 往返无损格式化 | 必须（真实逻辑） |
| num/Num | inline 19 | clamp/max/min、`to_base`、ctype 安全转换 | 混合：算术偏薄，结构上必要 |
| num/Stdlib | inline 5 | `rand/srand`、`posix_memalign` | 混合：2 个纯转发 |
| io/File | inline 23 | `FILE*` + `read_line` 语义 | 必须 |
| io/FileDesc | inline 17 | fd + `O_*` 常量 | 必须（常量） |
| io/Stdout | inline 3 | 必须点名 `stdout` | 必须 |
| io/Path、FileDescFactory | inline 2 | 纯转发到生成工厂 | 结构性必要 |
| locale | inline 12 | `setlocale` / `lconv` / 分配 | 必须 |
| utf8 | inline 3 | 纯编解码算法，不是 libc 封装 | 必须 |
| env | inline 3 | `getenv` 拷贝出参 | 必须 |
| time | .c 28 | `tm` 字段展开、`strftime`、timer/setitimer | 必须（无 LTO 有调用层） |
| process | .c 37 | exec/wait/signal/popen | 必须（feature macro 顺序） |
| net | .c 19 + inline 6 | socket/addrinfo/sockaddr/iov | 必须（同上） |

**估算**：约 100 个属于“零语义纯常量/纯转发”，其余约 267 个含真实逻辑或 ABI 适配。因此“绝大部分是薄封装”不成立。

---

## 4. 关键发现（分级）

### 高

**H1：默认 `-O0` 使所有 header-only shim 产生真实调用层。**
证据：fs 夹具 `-O0` 60 次 `bl _std_fs_*`，`-O2` 14 次；`stdpkg_fs_note` 这种内部 helper 在 `-O0` 被调用 26 次。
影响：与设计文档“零开销”的表述不一致，但功能正确。

**H2：3 个 `.shim.c` 的 84 个函数是永久 out-of-line 层。**
证据：time `-O0`/`-O2` 均为 20 次；process 均为 31 次；`nm` 显示 Time 28 个 `T` 符号。
原因：独立翻译单元，除非 LTO，否则消费者无法内联。

### 中

**M1：约 70～100 个纯常量/纯转发在 `-O0` 下“为返回常量调用一次函数”。**
例：`stdpkg_mmap_prot_read()`、`stdpkg_posix_o_creat()`、`stdpkg_process_sigint()`、`stdpkg_stdlib_rand()`。

**M2：字符串复制 helper 在多个 shim 重复实现。**
`stdpkg_fs_duplicate` / `stdpkg_fs_copy_string`、`stdpkg_locale_duplicate` / `stdpkg_locale_copy`，env/errno 也各写了一遍。

**M3：`c-boundary = allow` 与 ct 契约 D-032 冲突。**
ct-lang `docs/c-shim-contract.md` §1：`allow` 仅用于 `selfhost/ct-ast/ct.pkg` 与 `lib/core/ct.pkg`，“两处内部 manifest 之外没有 allow 窗口”。编译器接受，但发布包使用属于契约偏离。

**M4：ct 1.2.6 生成符号前缀变更导致 io/net、fs、iso_c、time 等构建失败。**
影响面不止 io/net（全量 18/26）；已立
[issue 0017](/Users/samxx/trae-ws/std/issues/0017-ct-1-2-6-generated-symbol-prefix.md)：
`std_io_open_file` vs `ct_std_io_open_file`，并在其补充节记录其余模块。

### 低

**L1：`stdpkg_fs_is_readable/is_writable` 不刷新 errno 快照**，与同模块其他函数不一致。
**L2：`stdpkg_net_receive_from/send_message/receive_message` 返回 `void*`/`sock`**，真实结果走出参，API 不够直观。
**L3：`std_*` 是 Ct 保留面（契约 N-4）。** 本包 shim 全部使用 `std_*`，长期存在命名冲突风险，也是 M4 的背景。

### 信息

**I1：没有死 SHIM。**
11 个“未被 `.ct` 引用”的符号均为内部 helper 或 header 包装的 callee（如 `stdpkg_fs_note`、`stdpkg_time_field`、`stdpkg_net_set_timeout`）。

**I2：映射调用点确实零分派。**
符合设计文档 [std-scope-and-presentation §3.1](/Users/samxx/trae-ws/std/docs/design/std-scope-and-presentation.md) 的“无接口值、无 vtable”描述；所谓“中间代码”是 C 函数本身，而非对象层。

---

## 5. Ct 最新语言特性可利用清单

以下来自 ct-lang 源码包 `docs/`（最新文档），具体行为需在 1.2.6 上试点确认。

### A. 全大写宏透传（收益最大，且不需要 `allow`）

ct 对全大写标识符按宏放行；`.m.ct` 允许对象式宏。可把纯常量 getter 改为直接映射：

```text
// 现在
prot_read() -> stdpkg_mmap_prot_read();
// 可改为（Mmap.m.ct 顶部 #include <sys/mman.h>）
prot_read() -> PROT_READ;
```

覆盖约 70～100 个：mmap `PROT_*`/`MAP_*`/`MS_*`、process `SIG*`、io `O_*`/`SEEK_*`、posix `RLIMIT_*`/`SCHED_*`/`RTLD_*`、fenv `FE_*`、locale `LC_*`、fs/poll 常量。

### B. 函数式宏在 `.m.ct` / `.shim.c`

`WIFEXITED` / `WEXITSTATUS` / `WIFSIGNALED` / `WTERMSIG` / `WNOHANG` 可直接写在 `.m.ct`，减少 process shim 的 5～7 个宏包装。

### C. `#ct-raw` 在 `.m.ct`（待试点，不作收益承诺）

契约只确认 `#ct-raw` 在 `.m.ct` / `.shim.c` 合法，并未确认 `.m.ct` 的 `#ct-raw` 可带函数体。
[Fs.m.ct](/Users/samxx/trae-ws/std/std/fs/Fs.m.ct) 的注释明确称 `.m.ct` 的 prologue 只接受
`#include`/`#define`，`#ct-raw` 带函数体是 hard parse error。在 1.2.6 最小试点通过前，
不得据此删除 shim，也不得据此回退 `strict`。

### D. 其他选项

`--emit-model` / `--emit-map`（审计映射展开）、`--diagnostics=json` / `--diag-codes` / `ct check --types`（CI 诊断）、`--alloc` / `--freestanding` / `--lib` / `--runtime-checks`（构建形态）。

### E. 契约风险

`std_*` 是 Ct 保留面（N-4），本包 shim 全部使用该前缀，长期应迁移到其他域前缀。

---

## 6. 待主张方评估的问题

| # | 问题 | 评审建议（供评估，非结论） |
| --- | --- | --- |
| Q1 | `c-boundary` 保留 `allow` 还是回退 `strict`？ | 若 A/B 可行再评估；C 未验证前不得据此删除 shim 或回退 `strict`。注意 1.2.6 的 strict 目前会在 `lib/core` 报 `#include` 禁区 |
| Q2 | 是否把 `-O2` 写入 CI/测试与文档？ | 与 shim 精简正交；可等精简后再定，避免优化将被删除的函数 |
| Q3 | 纯常量 getter 是否改为直连？ | 先验证裸宏映射；成功后按模块分批 |
| Q4 | 重复字符串 helper 合并还是删除？ | `allow` 下可删；`strict` 下建议合并为一份 |
| Q5 | 3 个 `.shim.c` 是否改造？ | 功能宏顺序是硬约束；建议保留并记录 ct 侧需求（`-include` / 宏预置） |
| Q6 | issue 0017 如何处置？ | 先确认 `ct_` 前缀引入版本，再在“改 shim + 提 `requires` 下限”与“兼容宏”之间选择 |
| Q7 | 是否做 mmap 试点？ | 建议做一次，同时验证 A/B/C |

---

## 7. 附录

### 7.1 复现命令

```text
# 规模
grep -rhE '^static inline' std --include='*.shim.h' | wc -l
nm -g Time.o | grep -c ' T '

# 调用层对比（以 fs 为例）
ct build -I . tests/fs/main.ct --emit-c --outdir /tmp/fs
cc -std=c11 -O0 -I /tmp/fs -I "$HOME/.local/share/ct/lib/core" -S /tmp/fs/main.c -o /tmp/fs_O0.s
cc -std=c11 -O2 -I /tmp/fs -I "$HOME/.local/share/ct/lib/core" -S /tmp/fs/main.c -o /tmp/fs_O2.s
grep -cE 'bl[[:space:]]+_std_fs_' /tmp/fs_O0.s
grep -cE 'bl[[:space:]]+_std_fs_' /tmp/fs_O2.s

# 构建失败复现（issue 0017）
ct build -I . tests/io/main.ct -o /tmp/io
ct build -I . tests/net/tcp.ct -o /tmp/net
```

### 7.2 关键参考

- ct-lang `docs/c-shim-contract.md` §1（D-032，`allow` 范围）
- ct-lang `docs/c-interop-semantics-matrix.md` §1（宏、`#ct-raw`、strict 禁区）
- ct-lang `docs/language-spec.md` §4.66（C 边界与 shim）
- 本仓 [std-scope-and-presentation.md](/Users/samxx/trae-ws/std/docs/design/std-scope-and-presentation.md) §3.1
- 本仓 [issue 0017](/Users/samxx/trae-ws/std/issues/0017-ct-1-2-6-generated-symbol-prefix.md)

### 7.3 评审期间的工作树状态

截至本报告生成，工作树有 4 处未提交改动：

- `ct.pkg`：`c-boundary = strict` → `allow`（**因 D-032 冲突，处于待评估状态**）
- `README.md`：同步 `allow`
- `AGENTS.md`：同步 `allow`，并新增 2026-12-04 的 deviation 记录
- `issues/0017-...md`：新增

本报告不主张上述改动立即生效；`allow` 的去留由主张方评估后决定。

## 8. 本仓核验附注（2026-12-04）

本节由主张方在落库前补记，不改变前文结论；只记录复核结果与需对账项。

**已复核为真**

- 默认构建无 `-O`：`ct build` 实际调用为 `cc -std=c99 -I ...`，即 `-O0`；`static inline` 共 283 个。
- M1 示例属实：`stdpkg_mmap_prot_read()` / `stdpkg_posix_o_creat()` / `stdpkg_stdlib_rand()` 分别为常量与 `rand()` 转发。
- M2 属实：`stdpkg_fs_duplicate` / `stdpkg_fs_copy_string` 与 `stdpkg_locale_duplicate` / `stdpkg_locale_copy` 重复实现。
- M3 属实：D-032 明确 `allow` 仅限两处内部 manifest。
- M4 属实但影响面更大：ct v1.2.6 下 io/net 复现 `std_io_*` / `ct_std_io_*` 未声明错误；
  全量 `tests/run.sh` 为 18/26，fs/iso_c/time 等同类失败，见 issue 0017 补充。
- ct v1.3.0 复测：`tests/run.sh` 仍为 18/26，失败模块与 1.2.6 相同。
- L1/L2/L3 属实：`is_readable`/`is_writable` 不刷新 errno 快照；net 三个函数返回 `void*`；N-4 保留 `std_*`。
- 已修订：`.shim.h` 实际 **32** 个（原文 33），摘要、范围与 2.1 表已同步。

**未能复现或需修正**

- 已修订：符号总数统一为 **367**（283 inline + 84 out-of-line）；“未被 `.ct` 引用”按本仓定义正则改为 **11**（内部 helper 或 header 包装的 callee），示例 `stdpkg_io_adopt_file_desc` 已剔除（ct 生成符号）。
- 5.D 已删除：`--show-io-headers` 在 ct v1.2.6 中不存在；原 5.E/5.F 顺延为 5.D/5.E。
- 5.C `#ct-raw` 函数体与 `Fs.m.ct` 注释冲突（hard parse error），需 1.2.6 试点，不能视为已成立收益。
- 5.A / 5.B 有契约依据，但仍需试点确认 `.m.ct` 直接映射的编译结果。
- `ct.pkg` / `README.md` / `AGENTS.md` 的 `c-boundary = allow` 未提交；与 D-032 的冲突待对齐。
