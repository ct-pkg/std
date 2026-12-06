---
id: 0017
status: fix_verified
---

# Issue 0017：ct 1.2.6 生成工厂符号加 `ct_` 前缀，io/net shim 旧名构建失败

| 项 | 值 |
| --- | --- |
| 编号 | 0017 |
| 状态 | **fix_verified**（0.23.1；2026-12-04） |
| 类型 | 构建兼容性缺陷（ct 1.2.6） |
| 版本落点 | `0.23.1`（已发布，`v0.23.1`） |
| 来源 | 本机 ct v1.2.6 复测；`ct build tests/io/main.ct`、`tests/net/tcp.ct` |
| 关联 | issue 0009（ct 1.2 strict 边界）、`ct.pkg` 的 `requires = ct >= 1.3.0` |
| 提出日期 | 2026-12-04 |

## 1. 现象

ct v1.2.6 下，`tests/io` 与 `tests/net` 无法构建。ct 生成的工厂符号带上了 `ct_` 前缀
（`ct_std_io_open_file`、`ct_std_io_open_as_file_desc`、`ct_std_io_adopt_file_desc`、
`ct_std_io_FileDesc_raw_file_desc`），而 shim 仍调用旧的无前缀名
（`std_io_open_file`、`std_io_open_as_file_desc`、`std_io_adopt_file_desc`、
`std_io_FileDesc_raw_file_desc`）。

ct 1.2.1 上这些夹具是绿的；问题只在较新的 1.2.6 上出现。

## 2. 证据

```console
$ ct --version
ct v1.2.6
$ git rev-parse --short HEAD
f3d9716
$ ct build -I . tests/io/main.ct -o /tmp/io
.ctbuild/Path.shim.h:29:12: error: call to undeclared function 'std_io_open_file'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
.ctbuild/Path.shim.h:29:12: error: incompatible integer to pointer conversion returning 'int' from a function with result type 'struct std_io_File *' [-Wint-conversion]
```

```console
$ ct build -I . tests/net/tcp.ct -o /tmp/net
.ctbuild/FileDescFactory.shim.h:29:12: error: call to undeclared function 'std_io_open_as_file_desc'; ISO C99 and later do not support implicit function declarations
.ctbuild/Net.shim.h:36:12: error: call to undeclared function 'std_io_adopt_file_desc'; ISO C99 and later do not support implicit function declarations
note: did you mean 'ct_std_io_open_as_file_desc'?
```

生成头里的实际声明：

```c
/* .ctbuild/File.h */
struct std_io_File * ct_std_io_open_file(const char *, const char *);
/* .ctbuild/FileDesc.h */
struct std_io_FileDesc * ct_std_io_open_as_file_desc(const char *, int);
int ct_std_io_FileDesc_raw_file_desc(struct std_io_FileDesc *);
```

## 3. 根因

ct 1.2.6 把生成的 C 符号从 `std_*` 改成 `ct_std_*`（`c-shim-contract` N-4 把 `std_*`
列为 Ct 保留面，shim 导出名不得占用）。本包的三处映射 shim 硬编码了旧生成名：

| 文件 | 旧调用 | ct 1.2.6 生成名 |
| --- | --- | --- |
| `std/io/Path.shim.h:29` | `std_io_open_file` | `ct_std_io_open_file` |
| `std/io/FileDescFactory.shim.h:29` | `std_io_open_as_file_desc` | `ct_std_io_open_as_file_desc` |
| `std/net/Net.shim.h:36,44` | `std_io_adopt_file_desc` | `ct_std_io_adopt_file_desc` |
| `std/net/Net.shim.c:110` | `std_io_FileDesc_raw_file_desc` | `ct_std_io_FileDesc_raw_file_desc` |

`requires = ct >= 1.2.1` 没有上限，也没有锁定该前缀变更所在的版本。

## 4. 候选处置

1. **改 shim 调 `ct_std_io_*`，并把 `requires` 下限提到引入该前缀的版本**。
   需要先确认是 1.2.x 的哪一版引入；会破坏 1.2.1–前一版。
2. **加兼容宏**：在受影响的 shim 里把旧名映射到新名，例如
   `#define std_io_open_file ct_std_io_open_file`。C 无法探测声明，需依赖 ct 提供的版本宏。
3. **向 ct-lang 反馈**：生成符号前缀变更属于破坏性变更，应提供兼容层或在版本说明中标注。
4. 不改 shim，改 `requires` 上限或 README 标注只支持旧版（不推荐）。

所有者 2026-12-04 决定：采用 1，**不做 1.2.x/1.3.0 双版本**；目标
`requires = ct >= 1.3.0`，按 `0.23.1` PATCH 发布。

## 5. 验收

```console
$ ct build -I . tests/io/main.ct -o /tmp/io
$ ct build -I . tests/net/tcp.ct -o /tmp/net
$ bash tests/run.sh
std: 26 passed, 0 failed
```

## 6. 补充：全量测试影响面（2026-12-04）

在 ct v1.2.6、`HEAD=c52eb7d` 上执行 `bash tests/run.sh`：`std: 18 passed, 8 failed`。
失败模块：`all`、`fs`、`io`、`iso_c`、`locale`、`net`、`str`、`time`。

- `all` / `fs` / `io` / `iso_c` / `net` / `time`：生成工厂符号旧名未声明（如
  `std_fs_open_dir`、`std_time_make_timer`、`std_io_*`），与本 issue 的前缀变更同源。
- `str`：`std/str` 已在 v0-PH-21 移除，`tests/str` 是 core `CharStr` 的遗留测试
  （只 `import std::test::Test`）。ct 1.3.0 把 `slice`/`compare` 生成成
  `ct_str_slice`/`ct_str_compare`，而 core 声明是 `ct_str_slice_copy`/
  `ct_str_compare_n`；属 ct-lang 的 codegen/API 对齐，不在 std 加 shim。
- `locale`：链接失败，首个错误之外还需单独定位。

因此本 issue 的影响面不止 io/net；`requires = ct >= 1.2.1` 的下限/上限与兼容策略需一并定。
ct v1.2.1 下同一套测试为 26/26；ct v1.3.0 复测仍为 18/26，失败模块相同（2026-12-04）。

## 7. 0.23.1 修复排期（2026-12-04）

目标：用 `0.23.1` PATCH 完成 ct 1.3.0 兼容（本 issue）与 issue 0018 的 fs errno 修复；
不新开 phase，`v0-PH-24` 暂不派工。

### 7.0 开工交接（dev 只读本节与 7.1–7.6）

本节即任务卡，dev 不需要额外口头交接。

- 基线：`HEAD = 4e81977`；`ct v1.3.0`；`g4/g6/g8` 绿。`g3/g7` 红是 0017 本身，
  预期内，不要为它们改代码。
- 分支：从当前 HEAD 建 `fix/0017-ct-1.3.0`，不要直接在 `main` 上提交代码。
- 工作树已有未提交改动，**必须保留**：
  - `AGENTS.md` / `README.md` / `ct.pkg`：`c-boundary = allow` 已签字；随 `0.23.1`
    发布提交一起落，不能单独提交（`g8` 会红）。
  - `std/fs/Fs.shim.h`：issue 0018 的修复；T3 复用，不要回退或重写。
- 不要整支 merge `fix/0018-fs-errno`（`8d79553`，基于 `114815e`）；T3 只重放两个
  函数的改动。
- `v0-PH-24` 不派工；本卡优先。
- 不改 ct-lang / ct-pkg-index；`str` 的 codegen 差异只报给 ct-lang。
- T5 全绿前不打 tag；tag 签字已记录在 7.5。
- 第一步只做 T0 取证，不改 shim。

### 7.1 已定口径（不再讨论）

| 决定 | 推荐 | 说明 |
| --- | --- | --- |
| D1 兼容范围 | **已定**：只支持 `ct >= 1.3.0`，不做双版本 | 所有者 2026-12-04 决定；不引入版本宏分支 |
| D2 `c-boundary` | **已定：allow**（AGENTS §0.3 deviation，2026-12-04 USER 签字） | 工作树改动未提交；g8 不允许 `v0.23.0` 后改 `ct.pkg`，故随 `0.23.1` 发布提交落库，不单独提交，也不再重开 allow/strict 讨论 |

### 7.2 任务顺序

| # | 任务 | 产物 | 验收 | 依赖 | effort |
| --- | --- | --- | --- | --- | --- |
| T0 | 逐模块收集未声明符号/链接错误；确认 `tests/str` 归属与 ct 1.3.0 生成名 | §7.3 表 | 8 个模块首错齐全；`str` 结论 | — | S |
| T1 | 按 T0 改 shim：`std_*` → `ct_std_*`，补 include；**不含 `str`** | `std/**/*.shim.h` | 除 `str` 外的失败模块逐个 `ct build` 通过 | T0/D1 | M |
| T2 | 依赖与文档：`requires`、README/AGENTS 的 ct 版本、`c-boundary` | `ct.pkg`、`README.md`、`AGENTS.md` | `ct pkg check .`；三处表述一致 | T1/D2 | S |
| T3 | 落 issue 0018 的 fs errno 修复 | `std/fs/Fs.shim.h` | 复用 0018 §2 红绿证据；`tests/fs` 通过 | T1 | S |
| T4 | 0.23.1 落点与台账 | `ct.pkg`、README、roadmap、AGENTS、CHANGELOG、0017/0018 | `g0/g4/g6/g8` | T2/T3 | S |
| T5 | 全量验证 | §7.4 输出 | 25/25（`str` 保留则 26/26）、包检查、全门禁、selftest | T4 | S |
| T6 | 发布与交接 | tag/摘要 | AGENTS 0.4 四条 | T5 + 签字 | S |

T3 说明：fs 补丁已在本地分支 `fix/0018-fs-errno`（`8d79553`）与工作树；该分支基于
`114815e`，建议手工重放两个函数的改动，不要整支 merge。

### 7.3 T0 取证表（执行方填写）

| 模块 | 首个错误 | 新符号 | 文件 |
| --- | --- | --- | --- |
| `fs` | `std_fs_open_dir` | `ct_std_fs_open_dir`（待确认） | `std/fs/DirFactory.shim.h` |
| `io` | `std_io_open_file` | `ct_std_io_open_file`（待确认） | `std/io/Path.shim.h` |
| `net` | 待填 | 待填 | `std/net/*.shim.h` |
| `time` | `std_time_make_timer` | 待确认 | `std/time/*.shim.h` |
| `iso_c` | 待填 | 待填 | `tests/iso_c/*` |
| `str` | `ct_str_slice`/`ct_str_compare` 未声明 | core 声明为 `ct_str_slice_copy`/`ct_str_compare_n` | `tests/str/*.ct`（core `CharStr`，非 std） |
| `locale` | 链接失败 | 待查 | `tests/locale/*` |
| `all` | 聚合失败 | 随模块 | `tests/all/*` |

`tests/str` 是 core `CharStr` 的遗留测试，std 已不拥有 `str`。T0 确认无 std 专属
覆盖后，把它移出 std 门禁（`tests/run.sh` 自动发现目录），并把上面两处 codegen
差异报 ct-lang；不在 std 增加 `ct_str_*` shim。

### 7.4 验收命令

```console
$ bash tests/run.sh
std: 25 passed, 0 failed
$ ct pkg check .
ok: 4 criteria
$ bash tools/check.sh all
gates: 10 ok, 0 failed/blocked; spec.py selftest ok
$ python3 tools/spec.py selftest --root .
71 passed, 0 failed
```

`tests/str` 保留时仍为 26/26，但前提是 ct-lang 修复 1.3.x 的 `slice`/`compare`
生成名；否则 0.23.1 会被该项阻塞。

### 7.5 发布与交接

1. 目标提交推 `main`，该提交 CI 两个 host job 绿；
2. `HEAD` 与 tag 指向一致；所有者 2026-12-04 已同意签 `v0.23.1` annotated
   fix tag deviation（同 `0.22.1` 先例），T5 全绿后由 T6 打 tag；
3. 若 T5 未全绿，不得打 tag，也不交接；
4. tag 后按 AGENTS §0.2.1 向 ct-lang 提供版本/tag/提交/`gen-index.sh` 摘要；
   ct-pkg-index 由维护者同步；std 不改这两个仓。

### 7.6 停止条件

- T0 若发现 1.3.0 仍兼容旧符号或提供版本宏，回到 D1 重选；
- 任一 gate 红，停止，不进入 T6；
- 不把本 issue 的兼容修复混入 `v0-PH-24` 卡。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0017 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | `0.23.1` |


## 8. 处置与复核（2026-12-04）

按 §7 完成：

- shim 调用改为 ct 1.3.0 的 `ct_std_*` 生成名：`fs/DirFactory`、`io/Path`、
  `io/FileDescFactory`、`net/Net`、`time/TimerFactory`、`locale/LocaleHandle`；
- `tests/str` 已从 std 删除（core `CharStr` 测试归 ct-lang），`tools/sanitizer.sh`
  改用 `tests/atomic/main.ct`；
- `tests/fs` 的 `compare` 改为 `compare_with`，避开 core `ct_str_compare` 的
  ct-lang codegen 缺口；
- `requires = ct >= 1.3.0`，版本 `0.23.1`；`c-boundary = allow` 随本 PATCH 落库。

验证：

```console
$ ct --version
ct v1.3.0
$ bash tests/run.sh | tail -1
std: 25 passed, 0 failed
$ ct pkg check .
ok: 4 criteria
$ bash tools/check.sh all | tail -1
gates: 10 ok, 0 failed/blocked; spec.py selftest ok
```

### 8.1 ct 1.3.2 复测（2026-12-06）

- `ct v1.3.2` 下 `tests/run.sh` 为 25/25，`ct pkg check .` 为 `ok: 4 criteria`，
  `spec.py selftest` 71/71；io/net/fs/iso_c/time/locale/all 均通过。
- `tests/str` 仍失败：`ct_str_slice` 对 `ct_str_slice_copy`、`ct_str_compare` 对
  `ct_str_compare_n`；属 core codegen，见 issue 0019。std 已删除该目录，25/25 不受影响。
- CI host 仍 pin `v1.3.0`，`compiler-head` 跟踪 ct-lang main；1.3.2 为本地验证通过。

修复提交与 tag 见 0.23.1 收口；`v0.23.1` 为所有者签字的 V-7 例外。
