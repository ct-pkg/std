applies-to: v0.26.1

# Changelog

## 0.29.0 — 2026-12-09

`v0-PH-29`：下限与 CI 迁到 Ct 1.5.0；shim 导出统一 `stdpkg_*`，保留 Ct 生成
tag 与 `ct_std_*`；`0.28.0` 是最后支持 Ct 1.4.2 的版本。测试 24/24；annotated
tag `v0.29.0`。

## 0.28.0 — 2026-12-09

`v0-PH-28`：`File` 宽字符流 I/O、`Fs.write_atomic`、`Utf8Ops.count_columns`；
`strtok` 仍归 core deferred。测试 24/24；annotated tag `v0.28.0`。

## 0.27.0 — 2026-12-09

`v0-PH-27`：补齐 ISO C17 的 stdlib / time / math 缺口——`div` / `ldiv` / `lldiv`、
`quick_exit` / `at_quick_exit`、`asctime` / `ctime`、`erf` / `erfc` / `tgamma` /
`lgamma` / `nextafter`。测试 24/24；annotated tag `v0.27.0`。

## 0.26.1 — 2026-12-09

Ct 1.4.2 下限 PATCH：启用 `Str.from_char_str` / `from_bytes`、`CharStr.to_str()` 与
修复后的 `CharStr` slice/compare codegen；issue 0019/0021 已用最小探针验证。
`requires = ct >= 1.4.2`，CI host 矩阵改为 1.4.2。无 tag（V-7），API 不变。

## 0.26.0 — 2026-12-09

`v0-PH-26`：stdio 收尾——`File.fgets`、`File.fputs`、`Stdout.fputs`；
`temp_name` 改为 `mkstemp` 薄封装；Ct 术语统一。std 仍为 19 模块，测试
24/24。annotated tag `v0.26.0`。

## 0.25.0 — 2026-12-06

`v0-PH-25`：将 `std::atomic` 移入独立的 `ct/concurrency` 0.1.0，std 回到
C99/POSIX 基线；删除 `std/atomic` 与测试，模块数 20 → 19，测试 24/24。
不再把 C11 作为 std 的包级要求。API 变动：`std::atomic` 不再由本包提供；
迁移到 `concurrency::atomic`。annotated tag `v0.25.0`。

## 0.24.0 — 2026-12-04

`v0-PH-24` 门禁完整性二期：六个 `g8` 子检查（commit / claim CR / negative /
phase-freeze / red-proof / tag）落地；`docs/version*.txt` 三份版本状态文件
接通；`g1/g4/g8` 等价比对与负例入库；issue 0005 口径统一。`tests/run.sh`
25/25，gates 10/10，spec selftest 71/71。API 不变；annotated tag `v0.24.0`。

## 0.23.1 — 2026-12-04

ct 1.3.0 兼容（issues 0017/0018）：shim 改调 `ct_std_*` 生成符号；
`tests/str` 归还 ct-lang core 测试（std 门禁 25/25）；`std::fs` 的
`is_readable` / `is_writable` 刷新 errno 快照。`requires = ct >= 1.3.0`。
annotated fix tag `v0.23.1`（所有者签字的 V-7 例外）。无 API 变化。

## 0.23.0 — 2026-12-02

**`v0-PH-23`（评审核对与 spec 2.0 全门禁接线）**：`g2` / `g3` / `g5` 改由
`tools/spec.py` 判定，`bash tools/check.sh all` 纳入 `spec.py selftest`；新增
`docs/testing.md` 与 `tools/gates/build-test.sh`。16 个 issue 补齐 5.4 台账字段，
`verified` 归一为 `fix_verified`，`g6` 同时跑 `spec.py` 与本仓口径。删除 1.17 旧副本
`docs/spec/ai-coding-workflow.md`，改由 `docs/spec/README.md` 记录 2.0 溯源。
`AGENTS.md` 0.4 固化发布纪律：tag 前 CI 绿 + 全门禁 + `spec.py selftest`。
`tests/run.sh` 26/26，`gates: 10 ok, 0 failed/blocked; spec.py selftest ok`，
`spec.py selftest` 71/71。annotated tag `v0.23.0` 指向收口提交；API 与 `0.22.1` 相同。

## 0.22.1 — 2026-12-02

**Linux/GCC 严格 C11 POSIX 修复（issue 0016）**：`std/fs/Fs.shim.h` 在
`<sys/stat.h>` 前补 `<sys/types.h>`；`tests/run.sh` 与 `tools/bootstrap-ct.sh`
的 seed 构建补 `-D_DEFAULT_SOURCE`；README 同步消费方构建标志。修复 glibc 下
`setenv` / `fileno` / `readlink` / `truncate` 与 `mode_t` / `off_t` / `time_t`
不可见导致的 ubuntu/gcc CI 失败。`tests/run.sh` 26/26，macOS clang 仍绿。

按 V-3 记一次 fix、PATCH +1；按 V-7 破例打 annotated fix tag `v0.22.1`
（AGENTS 0.3 deviation，USER 2026-12-02）。API 与 `0.22.0` 相同。

## 0.22.0 — 2026-12-02

**新增第 20 个模块 `std::atomic`（`v0-PH-22`）**：C11 基线，提供 `AtomicInt`
（`init` / `load` / `store` / `fetch_add` / `compare_exchange`）与 `AtomicFlag`
（`test_and_set` / `clear`），首版只承诺 `seq_cst`。`AtomicFlag` 是 Ct 自有的
4 字节 `_Atomic(int)`，不与 C 的 `atomic_flag` 互换。`ct.pkg` 在 Ct 1.2.1 没有
C 标准键，消费方必须显式 `--std=c11`（文档化合同 D-007；上游缺口见 issue 0014）。
`tests/run.sh` 26/26，模块数 19 → 20；API 不破坏既有 19 个模块。

**规范迁移**：本仓迁到 spec 2.0（issue 0012），g0/g9 转绿；vendored `spec.py`
的块边界改为按行精确解析并校验恰好一对（issue 0015，经所有者 2026-12-02
批准的偏离）。annotated tag `v0.22.0` 指向收口提交。

## 0.21.1 — 2026-12-02

**PATCH（issue 0011）**：`tests/run.sh` 每次 `ct build` 使用 `--outdir "$out/ctbuild-$base"`，
按夹具隔离生成物，修复共享 `.ctbuild` 导致 `thread` 夹具偶发链接到 `locale` 生成物的假红。
API 与 `0.21.0` 相同。

## 0.21.0 — 2026-12-02

**移除 `std::str` 模块（BREAKING）**：`CharStr` 随 ct 1.2.1 迁入编译器内建层
（`lib/core/CharStr.m.ct` + `Str.shim.h`），零 import 可用，并内建 `print()` / `println()`。
本包不再提供同名单元，也不留别名或兼容映射；方法名不变，迁移只需删掉
`import std::str::CharStr;`。`requires` 抬到 `ct >= 1.2.1`（实测 1.2.1 上
`tests/run.sh` 25/25）。模块数 20 → 19。

**`std::search` 比较器函子化**：`sort` / `binary_search` 的比较器形参改为
`(const void *, const void *) => int`，`Search.shim.h` 删除 `std_search_cmp_fn`
别名与 `void *` 强转；调用点写法不变，2 参 `int` 比较器现在构建失败。

**0.21.0 收口（2026-12-02）**：T4 语言仓 19 模块清单；T6 `c-boundary = strict` /
`leaks = warn`；T7 文档内建类型统一 `core::` 拼写；T8 语句式 `own` 夹具补齐
（Socket 以 `own FileDesc *` 拼写）；T9 ct 1.2.1 特性复核（`ref/out`、`T[]`+泛型、
`atomic` 等逐项结论）。`atomic T` 已可用，`std::atomic` 登记为 `v0-PH-22` 候选。

## 0.20.2 — 2026-11-29

ct 1.2.1 strict C 边界兼容（issue 0009）：`Test.h.ct` / `Arena.h.ct` 不再
直接 include libc，`Test` 改用 `std::io` / `std::num`，`Arena` 新增
`Raw.m.ct` 承载 `malloc` / `free`；`FileDesc` 的 `self` 返回加显式转换。
默认 strict 下测试全绿。`requires` 保持 `ct >= 0.67.0`（0.67–1.1 已验证；
1.2.1 由本版起支持，实测 25/25）。文档推荐的 `Str.println()` 需要 1.2，
但包本身不抬高下限。无 tag（fix，V-7）。

> **版本前提更正（2026-12-02）**：ct 1.2.0 从未发行，首个带 `lib/core/CharStr.m.ct`
> 的正式 tag 是 `v1.2.1`。本条目与 issue 0009 的原始输出里出现的 `1.2.0` 一律按
> `1.2.1` 记；原始命令输出不改写。

## 0.20.1 — 2026-11-21

门禁 PATCH 修复（issue 0006）：`g8` 接受按 V-7 未打 tag 的 fix 版本，
只有 PATCH=0 的 phase 发行仍要求 annotated tag；删除 `g6` 的 `0.19.x`
硬编码，改由 D-004 记录。无 API 变化，无 tag。

## 0.20.0 — 2026-11-21

`v0-PH-16` 破坏性改名：`std::str` 的单元与 trait 统一为 `CharStr`（原单元 `String`、原 trait
`CStrOps`），`import std::str::String` 改为 `import std::str::CharStr`，单元文件改为
`CharStr.m.ct` / `CharStr.shim.h`。方法名与 C 符号 `std_str_*` 不变，不留兼容别名（项目未正式发布）。
同时记录内建层边界：只删语言级类型重复，C 资源句柄与 libc/POSIX 映射保留。

## 0.19.0 — 2026-11-19

官方包身份归一：`publisher = std` → `publisher = ct`，规范名 `ct/std`；版本 0.19.0，
API 无变化。旧 tag 与旧 store 不移动、不删除。

## 0.18.0 — 2026-11-19

`v0-PH-14` POSIX mqueue：Linux 真实 mqueue，macOS stub。

## 0.17.0 — 2026-11-19

`v0-PH-13` POSIX 异步：aio 句柄与 posix_spawn；mq 归 PH-14。

## 0.16.0 — 2026-11-19

`v0-PH-12` POSIX 服务续：pwd/grp、sched、shm、termios、glob；aio/mq/posix_spawn
归 PH-13。

## 0.15.0 — 2026-11-19

`v0-PH-11` POSIX 服务：uname、rlimit、statvfs、fnmatch、dlfcn；其余服务归 PH-12。

## 0.14.0 — 2026-11-19

`v0-PH-10` POSIX 核心：mmap/munmap/mprotect/msync、poll、select、pthread
thread/mutex/cond、匿名 semaphore；句柄为 `void *` + 显式释放。

## 0.13.0 — 2026-11-19

`v0-PH-9` ISO C17 补全：string（5）、stdio（5）、stdlib（4）、time（UTC/timespec）、
wctype、fenv；complex/atomic/threads/uchar 探针后 deferred 到 PH-10。

## 0.12.0 — 2026-11-19

`v0-PH-8` 工程规范纳管，**API 无变化**。

- G0–G9 门禁脚本 `tools/check.sh` 与负例 `tools/tests/selftest.sh`。
- `docs/session-map.md`、`docs/phases/`、`docs/requirements/`、`docs/decisions/`、`docs/acceptance.md`。
- D-001：采用 1.17.0；存量文档/issue/历史提交豁免；版本永久偏移 `d=-4`。
- D-002：std 范围定为 ISO C17 + POSIX.1-2017。
- 路线图：`v0-PH-9` ISO C、`v0-PH-10` POSIX 核心、`v0-PH-11` POSIX 服务。

## 0.11.0 — 2026-11-18

P7 `net`：TCP/UDP、`resolve_host`、`set_option`、超时；`Socket = FileDesc` 别名；补齐 P1 漏项与 `exp2`。
