applies-to: v0.21.0
phase-id: draft-std-atomic
status: draft

# draft-std-atomic：`std::atomic`

| 项 | 值 |
| --- | --- |
| 编号 | `draft-std-atomic` |
| 目标 | 新增第 20 个模块 `std::atomic`：在 C11 基线上提供 C ABI 兼容的原子标量包装；不改现有 19 个模块的 API 与行为 |
| 候选 MINOR | 22（定稿时正式卡补 MINOR 字段，收口 `0.22.0`；草案按 PN-12 不写该字段） |
| 规范版本 | 1.17.0 |
| 依赖 | `v0-PH-21` 已收口（`0.21.0`）；`0.21.1` PATCH 已推送；CT 1.2.1 的 `atomic T` 已实测可编译运行；issue 0012（g0/g9 接 `spec.py`）关闭后才能定稿 |
| 状态 | draft |
| 定稿前置 | issue 0012 关闭且 g0/g9 绿；PN-15 的 decision 或 roadmap 授权；PN-13 账本行 |
| 已知风险 | C11 基线抬高；`atomic` 的 ABI/对齐需探针确认；第 20 个模块会牵动模块表、T4 清单与文档；g0 未绿前不能定稿 |

## 定稿候选

- 正式编号候选：`v0-PH-22`
- 收口版本候选：`0.22.0`（MINOR 22，按 PN-2）
- 草案按 PN-12 不写正式 MINOR 字段；定稿时补。
- PN-14：本卡为 `draft`，不得派工、实施或收口；定稿前置见上表。

## 范围

**做**：

- 新建 `std/atomic/`，提供 `AtomicInt` 与 `AtomicFlag` 两个最小类型；方法使用 C11
  `<stdatomic.h>` 语义，首版只承诺 `memory_order_seq_cst`。
- `AtomicInt`：`init` / `load` / `store` / `fetch_add` / `compare_exchange`；
  `AtomicFlag`：`test_and_set` / `clear`。
- `ct.pkg` 明确 C11 基线；现有 19 个模块的构建与测试在 C11 下复跑。
- 文档：模块表 19 → 20，`std/atomic/README.md`，根 README 的方法表，
  `docs/planning/language-module-list.md` 19 → 20 行。
- 0.22.0 收口：roadmap / CHANGELOG / tag `v0.22.0`。

**不做**：

- 不提供 C++ 风格的全套 `memory_order` 参数；首版固定 seq_cst。
- 不覆盖指针原子、128 位原子、fence/信号量；这些留后续 phase。
- 不改 `std::thread` / `std::poll` 的现有 API。
- 不为 atomic 引入新的全局状态或运行时初始化。

## 交付物清单

- `std/atomic/AtomicInt.h.ct`、`std/atomic/AtomicFlag.h.ct`、`std/atomic/Atomic.shim.h`
- `std/atomic/README.md`
- `tests/atomic/` 夹具（单线程语义 + 线程冒烟）
- `ct.pkg` 的 C11 基线声明
- README / `std/README.md` / `docs/planning/language-module-list.md` 的 20 模块版本
- CHANGELOG 0.22.0、roadmap 收口行

## 任务清单

| # | 交付物 | 验收命令 |
| --- | --- | --- |
| T1 | API/ABI 探针与设计记录：`atomic int` 作为 struct 字段、C11 编译、方法生成签名 | 探针在 ct 1.2.1 + C11 上编译运行；记录对齐与 ABI 结论 |
| T2 | 实现 `AtomicInt` / `AtomicFlag` 与 shim；方法按 seq_cst | `ct build` 通过；生成的 C 使用 C11 `atomic_*`，无手写锁 |
| T3 | 夹具：init/load/store/fetch_add/CAS/flag；线程冒烟 | `tests/run.sh` 中 atomic 目录 0 failed |
| T4 | 包与文档：`ct.pkg` C11、根 README 20 模块、模块 README、T4 清单 20 行 | `ct pkg check .`；`g4` 通过；模块表 20 = 目录 20 |
| T5 | 0.22.0 收口：版本、CHANGELOG、roadmap、annotated tag | `g0`/`g1`/`g2`/`g3`/`g4`/`g5`/`g6`/`g7`/`g8` 全绿（g9 按 issue 0012 结论）后建 `v0.22.0` |

## 退出判据

1. `std/atomic` 是第 20 个模块；根 README / `std/README.md` / T4 清单均为 20 行，现有 19 个模块 API 不变。
2. `ct.pkg` 明确 C11 基线；ct 1.2.1 上全量构建与测试通过，旧夹具无回归。
3. `AtomicInt` 的 init/load/store/fetch_add/compare_exchange 与 `AtomicFlag` 的 test_and_set/clear 均有夹具；首版语义明确为 seq_cst。
4. `tests/run.sh` 0 failed，新增 atomic 夹具计入基线；`ct pkg check .` 通过。
5. `g0`/`g1`/`g2`/`g3`/`g4`/`g5`/`g6`/`g7`/`g8` 全绿；g9 按 issue 0012 的迁移结论处理。
6. 正式卡 MINOR = 22，收口版本 `0.22.0`，annotated tag `v0.22.0` 指向收口提交。
7. 任务清单每项可独立验收。
8. 文档写明 C11 基线、seq_cst 范围，以及不覆盖指针/128 位/fence 的边界。

## 定稿阻塞

`spec.py g0` / `g9` 现在不能只靠改 `tools/check.sh` 接线：

- `spec.py g0` 报 `methodology/engineering.md`、`methodology/ai-engineering.md` 两份正文不存在；
- 当前 `AGENTS.md` 的受控小节与 `spec.py` 新 schema 不一致；
- `g0` 的「版本落点」解析失败，当前实例化节写的是说明句而不是 `spec.py` 期望的落点值。

因此 issue 0012 仍是独立迁移项：先补 methodology 正文、重刷 AGENTS 块、修版本落点格式，再把
g0/g9 指到 `tools/spec.py`。g0 绿之前本卡保持 `draft`，不进入正式定稿。

## 依赖

- 前置：`v0-PH-21` 收口、`0.21.1` PATCH、CT 1.2.1 `atomic T` 可用。
- 阻塞：issue 0012（g0/g9 迁移）；未关闭不得定稿。

## 已知风险

- C11 基线会改变包的最低构建要求，需要所有者确认。
- `atomic` 的 ABI/对齐依赖平台与编译器；T1 必须先出探针结论。
- 新增第 20 个模块会牵动模块表、T4 清单与收口版本；文档改动需与代码同批验收。
- g0 未绿时 G1 会拦正式定稿；草案阶段不得产生实施或收口证据。
