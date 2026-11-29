applies-to: v0.21.0

# v0-PH-21：移除 `std::str`，改由内建层提供 `CharStr`

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-21` |
| 目标 | 删除包内 `std::str` 模块；`char *` 的方法改由编译器内建层 `lib/core` 提供；`requires` 抬到 `ct >= 1.2.0`；模块数 20 → 19 |
| 规范版本 | 1.17.0 |
| version-minor | 21（收口 `0.21.0`；自本 phase 起 `MINOR == n`，D-005） |
| 依赖 | `v0-PH-16` 已收口；语言仓 ADR D-036 已随 ct 1.2.0 落地（本机实测） |
| 状态 | 进行中（2026-11-29） |

## 范围

**做**：

- 删除 `std/str/`（`CharStr.m.ct`、`CharStr.shim.h`、`README.md`），整模块移除。
- 23 个夹具删掉 `import std::str::CharStr;`，方法名与调用不变。
- `ct.pkg`：`version = 0.21.0`、`requires = ct >= 1.2.0`，注释按实测重写。
- `CHANGELOG` 0.21.0 首条；README / `std/README.md` 模块表 20 → 19 行。
- 向语言仓回报 19 个模块的最终清单（模块名 + 入口 + 公开性），只出内容、不写对方仓。

**不做**：

- 不保留同名 trait、兼容别名、空壳映射。
- 不复制 `Drop` / `Handback` / 容器 / `CharStr` 的声明。
- 不改任何方法名与运行语义；`print()` / `println()` 直接用内建层的那一对。

## 任务清单

| # | 交付物 | 验收命令 | effort |
| --- | --- | --- | --- |
| T1 | `std/str/` 整个目录删除，不留下空模块 | `test ! -d std/str && echo ok`；`grep -rn "std::str::CharStr" --include="*.ct" .` 为空 | S |
| T2 | 23 个夹具删 import | `bash tests/run.sh` → `std: 25 passed, 0 failed` | S |
| T3 | 版本与清单：`ct.pkg` 0.21.0 / requires 1.2.0、CHANGELOG、两处 README 表 19 行 | `grep -c '^| \`std::' std/README.md` = `ls -d std/*/ \| wc -l` = 19；四处版本落点一致 | S |
| T4 | 语言仓模块清单内容包（19 项：模块 / 入口 / 公开或内部） | 报告含三列且计数 19 | S |

## 退出判据

1. `std/str` 不存在；全仓 `.ct` 无 `std::str::CharStr` 活引用。
2. 本机 ct 1.2.0 上 `bash tests/run.sh` 全绿（25/25）。
3. `requires = ct >= 1.2.0`；`ct.pkg` / README / roadmap / CHANGELOG 版本一致为 0.21.0。
4. 模块表 19 行 = 实际目录 19 个（`str` 已移除，其余不变）。
5. `bash tools/check.sh all`：除 g0 / g9（规范仓迁移未完成）外全绿。
6. 任务清单每项可独立验收；收口后打 annotated tag `v0.21.0`（V-7）。

## 收口对照

| 任务 | 验收输出 | 状态 |
| --- | --- | --- |
| T1 | 待填 | 待验收 |
| T2 | 待填 | 待验收 |
| T3 | 待填 | 待验收 |
| T4 | 待填 | 待验收 |
