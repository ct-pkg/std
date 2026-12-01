applies-to: v0.21.0

# v0-PH-21：移除 `std::str`，并把实现对齐 ct 1.2 的语法特征

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-21` |
| 目标 | 删除包内 `std::str` 模块；`char *` 的方法改由编译器内建层 `lib/core` 提供；`requires` 抬到 `ct >= 1.2.1`；模块数 20 → 19；同一 minor 内把实现对齐 ct 1.2 的可用语法（函子回调、清单键、`core::` 拼写、`own` 优先） |
| 规范版本 | 1.17.0 |
| version-minor | 21（收口 `0.21.0`；自本 phase 起 `MINOR == n`，D-005） |
| 依赖 | `v0-PH-16` 已收口；语言仓 ADR D-036 已随 ct 1.2.1 落地（本机实测） |
| 状态 | 进行中（2026-11-30 按所有者指示扩入语法对齐任务） |
| 所有者裁定 | 2026-11-30：「全部放入 phase 21，21 还没有发布」——语法现代化不新开 phase，直接进 0.21.0 这一次 breaking minor |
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
    shim 去掉强转；调用点写法不变。
  - `ct.pkg` 显式写 `c-boundary = strict`、`leaks = warn`（v1.2 缺键即 strict，写出来防默认翻转）。
  - 文档里引用内建类型时用 `core::` 规范拼写（`core::Vec` / `core::Str` / `core::CharStr` 等）。
  - 资源句柄的示例与夹具以 `own File *f = std::io::open_file(...)` 为默认写法，
    `defer { delete }` 保留为「提前关闭 / 不适配 `own`」的替代写法。

**不做**（均已实测，不靠猜）：

- 不保留同名 trait、兼容别名、空壳映射。
- 不复制 `Drop` / `Handback` / 容器 / `CharStr` 的声明。
- 不改任何方法名与运行语义；`print()` / `println()` 直接用内建层的那一对。
- **`ref` / `out` 参数改造**：探针红——`out` 注解在 `map trait` 配方层不产生调用点取址，
  生成 C 为 `demo_get(n)` 而非 `demo_get(&n)`（`-Wint-conversion`）。宿主映射模块无法使用，
  且本包标量 out 参数仅 2 处，收益不抵破坏面。
- **`T[]` + 泛型重写 `std::search`**：泛型实例是单元内 `static`、不跨单元共享，且泛型方法不能
  进 `map trait`；要做得把 `Search` 从命名空间 trait 改成 `pub` 泛型函数，API 形状改变，
  留作单独设计，不在本 phase 顺手做。
- **`String` / `Str`、`Box<T>` / `new`、ADT / `match`、`atomic`**：与包边界不符或本包无对应形态。
- **`ct check --types` 进 CI**：单文件模式解析不了跨单元 `import`（实测
  `cannot resolve import 'std/io/Path'`），整包验证继续用 `tests/run.sh`。
- **libc I/O 按调用补头（§4.67）**：实测对 `.m.ct` 映射配方不生效（`-> puts(s)` 生成 C 仍报
  `call to undeclared function 'puts'`），`.shim.h` 与 `#include <stdio.h>` 必须保留。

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
| T8 | 资源句柄示例与夹具改 `own` 优先（`File` / `FileDesc` / `Dir` / `LocaleHandle` / `Timer`），`defer { delete }` 标为替代 | `grep -rn "own .*=" tests std/*/README.md` 覆盖六类句柄各 ≥1 处；`bash tests/run.sh` 25/25 | M |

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

## 技术探针（2026-11-30，ct v1.2.1，macOS arm64）

| 探针 | 结果 | 影响 |
| --- | --- | --- |
| 函子参数 + `map trait` + shim | 通过：trait 写 `(int, int) => int`，映射到 `int (*)(int,int)` 形参可编译可运行 | T5 可做 |
| `out` 参数 + `map trait` | 失败：调用点发射 `demo_get(n)`，gcc 报 `incompatible integer to pointer conversion` | `ref`/`out` 改造剔除 |
| `.m.ct` 映射调用 `puts`（§4.67 补头） | 失败：生成 C 报 `call to undeclared function 'puts'` | 保留 shim 与 `#include <stdio.h>` |
| `c-boundary = strict` / `leaks = warn` 清单键 | 通过：键可解析，构建与运行不变 | T6 可做 |
| `ct check --types` 跨单元 | 失败：`cannot resolve import 'std/io/Path'` | 不进 CI |

## 收口对照

| 任务 | 验收输出 | 状态 |
| --- | --- | --- |
| T1 | 待填 | 待验收 |
| T2 | 待填 | 待验收 |
| T3 | 待填 | 待验收 |
| T4 | 待填 | 待验收 |
| T5 | 待填 | 待验收 |
| T6 | 待填 | 待验收 |
| T7 | 待填 | 待验收 |
| T8 | 待填 | 待验收 |
