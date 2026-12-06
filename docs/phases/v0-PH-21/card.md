applies-to: v0.21.0

# v0-PH-21：移除 `std::str`，并把实现对齐 ct 1.2 的语法特征

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-21` |
| 目标 | 删除包内 `std::str` 模块；`char *` 的方法改由编译器内建层 `lib/core` 提供；`requires` 抬到 `ct >= 1.2.1`；模块数 20 → 19；同一 minor 内把实现对齐 ct 1.2 的可用语法（函子回调、清单键、`core::` 拼写、`own` 优先） |
| 规范版本 | 1.17.0 |
| version-minor | 21（收口 `0.21.0`；自本 phase 起 `MINOR == n`，D-005） |
| 依赖 | `v0-PH-16` 已收口；语言仓 ADR D-036 已随 ct 1.2.1 落地（本机实测） |
| 状态 | 已收口（2026-12-02；执行方回执 T4–T9，验收通过，tag `v0.21.0`） |
| 所有者裁定 | 2026-11-30：「全部放入 phase 21，21 还没有发布」——语法现代化不新开 phase，直接进 0.21.0 这一次 breaking minor |
| 所有者授权（冻结项变更） | 2026-12-02：「当前版本 0.21.0 要充分利用 Ct 最新（1.2.1）语言特性……包括此前评估中暂缓的 ref/out、T[] 与泛型、own 作为默认写法等，都要重新论证，能用则用；确实不适用或与包边界冲突的，逐条写清理由。据此更新 v0-PH-21 卡的范围、任务清单与退出判据（涉及冻结项变更须记录所有者授权）」——授权修订本卡范围、任务清单与退出判据 |
| 版本前提更正 | 2026-12-02：ct 1.2.0 从未发布，首个带 `lib/core/CharStr.m.ct` 的正式 tag 是 `v1.2.1`；本卡与全仓的 `1.2.0` 引用按事实改为 `1.2.1`（不改任务、验收与退出判据的实质） |

## 范围

**做**：

- 删除 `std/str/`（`CharStr.m.ct`、`CharStr.shim.h`、`README.md`），整模块移除。
- 23 个夹具删掉 `import std::str::CharStr;`，方法名与调用不变。
- `ct.pkg`：`version = 0.21.0`、`requires = ct >= 1.2.1`，注释按实测重写。
- `CHANGELOG` 0.21.0 首条；README / `std/README.md` 模块表 20 → 19 行。
- 向语言仓回报 19 个模块的最终清单（模块名 + 入口 + 公开性），只出内容、不写对方仓。
- 语法对齐（ct 1.2，全部落在这一次 breaking minor 内）：
  - `std::search` 的比较器参数从 `void *` 改为函子类型 `(const void *, const void *) => int`，
    shim 去掉强转；调用点写法不变（T5，已落地）。
  - `ct.pkg` 显式写 `c-boundary = strict`、`leaks = warn`（v1.2 缺键即 strict，写出来防默认翻转，T6）。
  - 文档里引用内建类型时用 `core::` 规范拼写（`core::Vec` / `core::Str` / `core::CharStr` 等，T7）。
  - `own` 作为**语句式默认写法**：能写 `own File *f = std::io::open_file(...)` 且只作语句调用的
    示例/夹具优先用它；捕获方法返回值、转存或传参时保留 `defer { delete }`。1.2.1 实测 F-5 仍复现
    （见 T9 文档 §3），不能宣称 `own` 在所有用法下都会释放。
  - 1.2.1 特性逐项复核记录见
    [ct-1.2-feature-review.md](../../design/ct-1.2-feature-review.md)（T9）。

**复核后不采纳（均有 1.2.1 原始探针，详见 T9 文档）**：

- `ref` / `out`：原生 Ct 函数可用，但 `map trait` 调用点仍生成 `demo_get(n)` 而非 `demo_get(&n)`；
  本包标量出参只在该映射层，公共 API 不改造。
- `T[]` + 泛型：普通切片可用；泛型函数 + `T[]` 代码生成报 `use of undeclared identifier 'T'`。
  把 `std::search` 改成切片 + 泛型会放弃 `qsort` / `bsearch` 的 C ABI 与 `map trait`，不在本 phase 做。
- `Result` / `?` / `errdefer`：本包工厂以 `NULL` / `-1` 表示失败，没有 `return err:` 出口；改用
  `Result` 会破坏 C ABI 契约。
- `String` / `Str` / U16、`Box<T>` / `new`、ADT / `match`、常量键折叠、接口值下标：与 C 宿主映射 /
  包边界不符，或本包没有对应的用户 struct / trait 形态。
- `atomic T`：能力已确认（`ct build --std=c11` 编译运行通过），但新增 `std::atomic` 会是第 20 个模块，
  超出本 phase 的 19 模块范围；登记为 `v0-PH-22` 候选，本 phase 不实现。
- `ct check --types` 进 CI：仍报 `cannot resolve import`，整包验证继续用 `tests/run.sh`。
- libc I/O 按调用补头（§4.67）：实测对 `.m.ct` 映射配方仍不生效，`.shim.h` 与 `#include` 必须保留。

**其他不做**：

- 不保留同名 trait、兼容别名、空壳映射。
- 不复制 `Drop` / `Handback` / 容器 / `CharStr` 的声明。
- 不改任何方法名与运行语义；`print()` / `println()` 直接用内建层的那一对。

## 任务清单

| # | 交付物 | 验收命令 | effort |
| --- | --- | --- | --- |
| T1 | `std/str/` 整个目录删除，不留下空模块 | `test ! -d std/str && echo ok`；`grep -rn "std::str::CharStr" --include="*.ct" .` 为空 | S |
| T2 | 23 个夹具删 import | `bash tests/run.sh` → `std: 25 passed, 0 failed` | S |
| T3 | 版本与清单：`ct.pkg` 0.21.0 / requires 1.2.1、CHANGELOG、两处 README 表 19 行 | `grep -c '^| \`std::' std/README.md` = `ls -d std/*/ \| wc -l` = 19；四处版本落点一致 | S |
| T4 | 语言仓模块清单内容包（19 项：模块 / 入口 / 公开或内部） | 报告含三列且计数 19 | S |
| T5 | `std::search` 比较器函子化：trait 参数改 `(const void *, const void *) => int`，shim 去 `std_search_cmp_fn` 强转，README §4.3 行与 `std/search/README.md` 同步，CHANGELOG 0.21.0 补一条 | `bash tests/run.sh` 25/25；负例：传 2 参比较器给该形参时构建失败（贴原始输出）；`grep -c "std_search_cmp_fn" std/search/Search.shim.h` = 0 | M |
| T6 | `ct.pkg` 显式 `c-boundary = strict`、`leaks = warn` | `ct build` 全量夹具通过；`grep -E "^(c-boundary\|leaks) =" ct.pkg` 各 1 行 | S |
| T7 | 文档内建类型改 `core::` 规范拼写（根 README、`std/README.md` 及各模块 README 中 `Vec` / `Map` / `Str` / `String` / `CharStr` 的首次引用） | `grep -rnE "\\b(Vec\|Map\|Str\|String\|CharStr)\\b" --include='*.md' .` 中未带 `core::` 的**内建类型引用**为 0（历史句、0.20.0 前记录除外，逐条列出） | M |
| T8 | 资源句柄示例与夹具改 `own` 优先（`File` / `FileDesc` / `Dir` / `LocaleHandle` / `Timer`）；`defer { delete }` 标为替代；`Socket` 待所有者裁定，本轮不动 | `grep -rn "own .*=" tests std/*/README.md` 覆盖上述五类各 ≥1 处；`bash tests/run.sh` 25/25；`Socket` 条保持原状 | M |
| T9 | Ct 1.2.1 特性逐项复核记录（`docs/design/ct-1.2-feature-review.md`）：采纳 / 不采纳与原始探针 | 文档含 ≥12 项；每项有结论；`ref/out`、`T[]`+泛型、`own` 捕获、`atomic`、`ct check --types` 均有 1.2.1 原始输出 | M |

## 退出判据

1. `std/str` 不存在；全仓 `.ct` 无 `std::str::CharStr` 活引用。
2. 本机 ct 1.2.1 上 `bash tests/run.sh` 全绿（25/25）。
3. `requires = ct >= 1.2.1`；`ct.pkg` / README / roadmap / CHANGELOG 版本一致为 0.21.0。
4. 模块表 19 行 = 实际目录 19 个（`str` 已移除，其余不变）。
5. `bash tools/check.sh all`：除 g0 / g9（规范仓迁移未完成）外全绿。
6. 任务清单每项可独立验收；收口后打 annotated tag `v0.21.0`（V-7）。
7. `std::search` 的两个入口只接受函子类型比较器；`Search.shim.h` 无 `void *` 强转；调用点与
   `tests/search/main.ct` 写法保持 `cmp_int` 不变。
8. `ct.pkg` 同时声明 `c-boundary = strict` 与 `leaks = warn`。
9. 文档里内建类型的当前引用均带 `core::`；剩余根拼写只出现在历史句（逐条列出）。
10. 六类资源句柄（`File` / `FileDesc` / `Dir` / `LocaleHandle` / `Timer` / `Socket`）各有至少一处
    `own` 用法示例或夹具；`defer { delete }` 在文档中标注为替代写法。
11. Ct 1.2.1 特性逐项有结论：采纳项已落地；不采纳项在 T9 文档有 1.2.1 原始探针；
    `atomic` 等超出本 phase 的项登记为 `v0-PH-22` 候选。

## 技术探针（2026-11-30，ct v1.2.1，macOS arm64）

| 探针 | 结果 | 影响 |
| --- | --- | --- |
| 函子参数 + `map trait` + shim | 通过：trait 写 `(int, int) => int`，映射到 `int (*)(int,int)` 形参可编译可运行 | T5 可做 |
| `out` 参数 + `map trait` | 失败：调用点发射 `demo_get(n)`，gcc 报 `incompatible integer to pointer conversion` | `ref`/`out` 改造剔除 |
| `.m.ct` 映射调用 `puts`（§4.67 补头） | 失败：生成 C 报 `call to undeclared function 'puts'` | 保留 shim 与 `#include <stdio.h>` |
| `c-boundary = strict` / `leaks = warn` 清单键 | 通过：键可解析，构建与运行不变 | T6 可做 |
| `ct check --types` 跨单元 | 失败：`cannot resolve import 'std/io/Path'` | 不进 CI |
| `out` + 原生 Ct 函数 | 通过：`get(n)` 编译运行，rc=0 | 原生可用，但本包无标量出参落点 |
| `out` + `map trait` | 失败：生成 `demo_get((n))`，`int`→`int *` 错误 | 公共映射层不采纳 |
| `T[]` 普通切片 | 通过：`xs.len` / `xs[i]`，rc=0 | 可用，但公共 API 为 C 缓冲区契约 |
| 泛型函数 + `T[]` | 失败：生成 C 报 `use of undeclared identifier 'T'` | 不采纳 Search 重写 |
| `own` + 捕获方法结果 | 失败：生成 C 无 Drop，读回 rc=3；语句式可用 | `own` 仅语句式默认 |
| `atomic int` | 通过：`ct build --std=c11` 运行 rc=0 | 能力确认；新模块留 `v0-PH-22` |
| `ct check --types` 跨单元（复核） | 失败：`cannot resolve import 'std/io/File'` | 不进 CI |

## 收口对照

| 任务 | 验收输出 | 状态 |
| --- | --- | --- |
| T1 | `test ! -d std/str` → absent；`grep -rn "std::str::CharStr" --include="*.ct" .` → 空 | 已验收 |
| T2 | `bash tests/run.sh` → `std: 25 passed, 0 failed` | 已验收 |
| T3 | `grep -c '^| \`std::' std/README.md` = 19；`ls -d std/*/ \| wc -l` = 19；g0 `version landing points agree (0.21.0)` | 已验收 |
| T4 | 19 行 × 3 列；`g4` ok | 已验收 |
| T5 | `tests/run.sh` 25/25；负例 rc=0，`incompatible function pointer types ... int (int, int)`；`grep -c std_search_cmp_fn` = 0 | 已验收 |
| T6 | `c-boundary = strict`；`leaks = warn`；`ct pkg check .` → `ok: 4 criteria`；`tests/run.sh` 25/25 | 已验收 |
| T7 | 残余 25 行均为文件名 / 代码块 / 历史行；`g4` ok（分类见下） | 已验收 |
| T8 | `own File *` 2、`own FileDesc *` 3（含 Socket）、`own Dir *` 1、`own LocaleHandle *` 1、`own Timer *` 1；`tests/run.sh` 25/25 | 已验收 |
| T9 | 161 行、14 项结论；`g4` ok；own 捕获以生成 C 无 Drop 为证（rc=0 不作证据），F-5 结论不变 | 已验收 |

**T7 残余分类**：①文件/单元名（`CharStr.m.ct`、`CharStr.shim.h`、`Vec.h.ct` 等）；
②代码块（`Vec<int>`、`Map<char *, int>`）；③历史行（§10 版本表、`std::str::String` →
`CharStr` 改名记录、ct 0.30.0 容器历史）；④`map trait CharStr` 代码标识符。均为非当前类型引用。

**T9 更正**：执行方撤回 `rc=3` 作为证据；验收确认捕获用例生成的 C 在正常落出路径没有 Drop
（`rc=0` 只是 stdio 在进程退出时冲刷），F-5 结论不变。

### 执行方回执

T4 `4c566f3`、T6 `98947a3`、T7 `bb8e4cf`、T8 `12c8400`、T9 `1699c19`；T5 复核未改
（`e66862e` 红 + `bc00357` 绿）。

## 执行方交接（2026-12-02）

所有者 2026-12-02 更正角色：需求方只负责范围、任务、验收判据、收口安排与汇总；实施交执行方。
本节是交给执行方的任务包；执行完成后回执，需求方再逐项验收、填收口表并执行收口。

### 交接时状态（历史）

交接时 T4 未开始、T7 部分完成、T6/T8/T9 在工作树；执行方已于 2026-12-02 完成全部任务并回执
（见上）。

### 交接任务（已完成）

| 任务 | 执行方交付物 | 验收命令 |
| --- | --- | --- |
| T4 | 新建 `docs/planning/language-module-list.md`：19 行「模块 / 入口 / 公开或内部」，公开性按根 README 模块表；只出内容，不写语言仓 | 表行数 = `ls -d std/*/ \| wc -l` = 19；三列非空；`python3 tools/gate_checks.py g4 --root .` 通过 |
| T6 | 复核工作树中的 `ct.pkg` 两键与 README/AGENTS 同步，提交 | `grep -E "^(c-boundary\|leaks) =" ct.pkg` 各 1 行；`ct pkg check .`；`bash tests/run.sh` 25/25 |
| T7 | 补 `core::`：`std/env`、`std/io`、`std/math`、`std/num`、`std/utf8`、`std/wchar` 的 README；根 README 剩余项逐条判定 | `grep -nE "\b(Vec\|Map\|Str\|String\|CharStr)\b" README.md std/README.md std/*/README.md \| grep -v core::` 只剩历史句、代码块、文件名；逐条列在回执 |
| T8 | 复核三份 `own.ct`；按下方 Socket 裁定新增 `tests/net/own.ct` 与 `std/net/README.md` 一句 | 五类句柄 `grep -rn "own .*="` 各 ≥1；Socket 以 `own FileDesc *` 计；`bash tests/run.sh` 25/25 |
| T9 | 复核 `docs/design/ct-1.2-feature-review.md`，补/改探针输出后提交 | 文档 ≥12 项；`ref/out`、`T[]`+泛型、`own` 捕获、`atomic`、`ct check --types` 均有原始输出；`g4` 通过 |

### Socket 裁定（需求方，2026-12-02）

`Socket` 是 `pub type Socket = FileDesc`，`own Socket *` 不满足 `own` 的字面 struct 名匹配
（`std/net/Socket.h.ct` 已注明）。裁定：Socket 句柄的 `own` 形态写作
`own FileDesc *s = std::net::connect("host:port");`（或 `open_datagram` / `accept_connection`），
并在 `tests/net/own.ct` 用该形态覆盖；`std/net/README.md` 写一句「Socket 用 FileDesc 拼写 own」。
退出判据 10 的 Socket 条以该形态判定，不改判据文字。

### 提交与 T-7

- T5 已按 T-7 完成红/绿两提交；执行方只复核。
- T6 为纯配置 + 文档：提交正文写 `no-test:` 与 `ct pkg check` / `tests/run.sh` 输出。
- T7、T4、T9 为纯文档：`no-test:`。
- T8 为夹具：测试夹具自身即交付物，新增 `tests/net/own.ct` 后跑 `tests/run.sh` 并把原始输出贴回执。
- 不修改任务清单、退出判据与 `version-minor`；如需变更，先回报需求方并由所有者授权留痕。

### 收口执行（2026-12-02 已完成）

1. 逐项跑上表验收命令，填「收口对照」T1–T9。
2. 更新 `docs/planning/roadmap.md`（当前 phase 收口；`v0-PH-22` 候选：`std::atomic`）与
   `CHANGELOG.md` 0.21.0 的收口日期。
3. `bash tools/check.sh all`；g0/g9 仍按环境例外，g8 在 tag 后复核。
4. 建 annotated `v0.21.0`（message 含 `v0-PH-21` 与收口提交短 sha），推分支与 tag（所有者已授权）。
