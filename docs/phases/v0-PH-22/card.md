applies-to: v0.22.0
phase-id: v0-PH-22
version-minor: 22

# v0-PH-22：`std::atomic`

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-22` |
| version-minor | 22 |
| 目标 | 新增第 20 个模块 `std::atomic`：在 C11 基线上提供 C ABI 兼容的原子标量包装；不改现有 19 个模块的 API 与行为 |
| 规范版本 | 2.0.0 |
| 依赖 | `v0-PH-21` 已收口（`0.21.0`）；`0.21.1` PATCH 已推送；Ct 1.2.1 的 `atomic T` 已实测可编译运行；issue 0012（g0/g9 接 `spec.py`）在收口前关闭 |
| 状态 | 已收口（2026-12-02，`v0.22.0`） |
| 开卡授权 | USER 2026-12-02（D-006）；G0/G9 红按 AGENTS 0.3 deviation 放宽 |
| 已知风险 | C11 基线抬高；`atomic` 的 ABI/对齐需探针确认；第 20 个模块会牵动模块表、T4 清单与文档；G0/G9 未绿只允许开卡，不允许收口 |

## 授权

- 正式编号：`v0-PH-22`
- 收口版本：`0.22.0`（MINOR 22，按 PN-2）
- 所有者授权：USER 2026-12-02（D-006）；G0/G9 红不阻断本次开卡，收敛条件见 D-006 与 AGENTS 0.3。
- D-006 收敛：2026-12-02 独立复核 g0/g9 全绿，开卡放宽已失效。
- 判据变更：退出判据 2 按 D-007 改为文档化 C11 合同（`ct.pkg` 注释 + README + `tests/run.sh --std=c11` + issue 0014）。

## 范围

**做**：

- 新建 `std/atomic/`，提供 `AtomicInt` 与 `AtomicFlag` 两个最小类型；方法使用 C11
  `<stdatomic.h>` 语义，首版只承诺 `memory_order_seq_cst`。
- `AtomicInt`：`init` / `load` / `store` / `fetch_add` / `compare_exchange`；
  `AtomicFlag`：`test_and_set` / `clear`。
- 文档化 C11 合同：`ct.pkg` 注释 + README + `tests/run.sh --std=c11`；现有 19 个模块的构建与测试在 C11 下复跑。
- 文档：模块表 19 → 20，`std/atomic/README.md`，根 README 的方法表，
  `docs/planning/language-module-list.md` 19 → 20 行。
- 0.22.0 收口：roadmap / CHANGELOG / tag `v0.22.0`。

**不做**：

- 不提供 C++ 风格的全套 `memory_order` 参数；首版固定 seq_cst。
- 不覆盖指针原子、128 位原子、fence/信号量；这些留后续 phase。
- 不改 `std::thread` / `std::poll` 的现有 API。
- 不为 atomic 引入新的全局状态或运行时初始化。

## 交付物清单

- `std/atomic/AtomicInt.h.ct`、`std/atomic/AtomicFlag.h.ct`、`std/atomic/AtomicInt.shim.h`、`std/atomic/AtomicFlag.shim.h`
- `std/atomic/README.md`
- `tests/atomic/` 夹具（单线程语义 + 线程冒烟）
- `ct.pkg` 的 C11 注释（无清单键，见 D-007 / issue 0014）
- README / `std/README.md` / `docs/planning/language-module-list.md` 的 20 模块版本
- CHANGELOG 0.22.0、roadmap 收口行

## 任务清单

| 任务 | 交付物 | 验收命令 | 回滚方式 |
| --- | --- | --- | --- |
| T1 | API/ABI 探针与设计记录：`atomic int` 作为 struct 字段、C11 编译、方法生成签名 | 探针在 ct 1.2.1 + C11 上编译运行；记录对齐与 ABI 结论 | 删除探针记录；此时尚未引入 `std::atomic` 代码，无运行影响 |
| T2 | 实现 `AtomicInt` / `AtomicFlag` 与 shim；方法按 seq_cst | `ct build` 通过；生成的 C 使用 C11 `atomic_*`，无手写锁 | 删除 `std/atomic/` 与 shim，恢复 19 模块状态 |
| T3 | 夹具：init/load/store/fetch_add/CAS/flag；线程冒烟 | `tests/run.sh` 中 atomic 目录 0 failed | 删除 `tests/atomic/` 夹具并复跑 `tests/run.sh` |
| T4 | 包与文档：`ct.pkg` C11 注释、根 README 20 模块、模块 README、T4 清单 20 行 | `ct pkg check .`；`g4` 通过；模块表 20 = 目录 20 | 模块表与文档回退到 19 模块，保留 `std/atomic` 代码不动 |
| T5 | 0.22.0 收口：版本、CHANGELOG、roadmap、annotated tag | `g0`/`g1`/`g2`/`g3`/`g4`/`g5`/`g6`/`g7`/`g8` 全绿（g9 按 issue 0012 结论）后建 `v0.22.0` | 收口提交与 tag 未推送时撤销；已推送则不改 tag，按 fix 走 PATCH |

## 退出判据

1. `std/atomic` 是第 20 个模块；根 README / `std/README.md` / T4 清单均为 20 行，现有 19 个模块 API 不变。
2. C11 基线按文档化合同验收：`ct.pkg` 注释、根 README / `std/atomic/README.md` 的 `--std=c11` 说明、`tests/run.sh` 的 `--std=c11` 构建三者一致；issue 0014 跟踪 `ct.pkg` 清单键的上游缺口。ct 1.2.1 上全量构建与测试通过，旧夹具无回归。
3. `AtomicInt` 的 init/load/store/fetch_add/compare_exchange 与 `AtomicFlag` 的 test_and_set/clear 均有夹具；首版语义明确为 seq_cst。
4. `tests/run.sh` 0 failed，新增 atomic 夹具计入基线；`ct pkg check .` 通过。
5. `g0`/`g1`/`g2`/`g3`/`g4`/`g5`/`g6`/`g7`/`g8` 全绿；g9 按 issue 0012 的迁移结论处理。开卡放宽不延续到收口：g0/g9 必须在收口前转绿（D-006 收敛）。
6. 正式卡 MINOR = 22，收口版本 `0.22.0`，annotated tag `v0.22.0` 指向收口提交。
7. 任务清单每项可独立验收。
8. 文档写明 C11 基线、seq_cst 范围，以及不覆盖指针/128 位/fence 的边界。

## 收口对照（2026-12-02）

| 项 | 结果 / 证据 |
| --- | --- |
| T1 API/ABI 探针 | `docs/design/atomic-abi-probe.md`：`atomic int` 字段、C11 构建、方法签名与对齐结论 |
| T2 实现 | `std/atomic/AtomicInt.h.ct` / `AtomicFlag.h.ct` + 两个同名 shim；生成 C 使用 C11 `atomic_*`，无手写锁 |
| T3 夹具 | `tests/run.sh`：`std: 26 passed, 0 failed`（atomic 目录 0 failed） |
| T4 包与文档 | `ct pkg check .` → `ok: 4 criteria`；`g4` 通过；根 README / `std/README.md` / T4 清单均 20 模块 |
| T5 收口 | `ct.pkg` / README / roadmap / CHANGELOG 均为 `0.22.0`；annotated tag `v0.22.0` |
| 退出判据 1 | `std/atomic` 是第 20 个模块；既有 19 个模块 API 未变 |
| 退出判据 2 | 文档化 C11 合同：`ct.pkg` 注释 + 根/模块 README + `tests/run.sh --std=c11` 一致；issue 0014 跟踪上游（D-007） |
| 退出判据 3 | `AtomicInt` / `AtomicFlag` 方法均有夹具；首版明确 seq_cst |
| 退出判据 4 | `tests/run.sh` 26/26；`ct pkg check` 4/4 |
| 退出判据 5 | `bash tools/check.sh all` → `gates: 10 ok, 0 failed/blocked`；g0/g9 已转绿 |
| 退出判据 6 | MINOR = 22，版本 `0.22.0`，annotated tag `v0.22.0` |
| 退出判据 7 | 任务清单 T1–T5 均在上表逐项验收 |
| 退出判据 8 | README / ABI 探针写明 C11、seq_cst 与不覆盖指针/128 位/fence 的边界 |
| spec 自证 | `python3 tools/spec.py selftest --root .` → `71 passed, 0 failed`；`stamp --check` 逐字一致 |

> `0.22.1` 是 `v0-PH-22` 收口后的 PATCH（issue 0016：glibc 严格 C11 POSIX shim 修复）；
> phase 收口版本与 `v0.22.0` tag 不变，`v0.22.1` 是经所有者批准的 V-7 破例 fix tag。

## 规范迁移（已解决）

B1 已把本仓迁到 spec 2.0：`methodology/` 双正文、`tools/spec.py`、AGENTS 2.0 受控块与
`g0/g9` 接线均已落地。issue 0012 已 `fixed`；`spec.py g0/g9`、`bash tools/check.sh all`
在 2026-12-02 独立复核通过。D-006 的开卡放宽已按收敛条件失效。

开卡时卡片声明的规范版本是 1.17.0；B1 迁移后统一按 2.0.0 复核，卡头规范版本已更新为 2.0.0。

## 依赖

- 前置：`v0-PH-21` 收口、`0.21.1` PATCH、Ct 1.2.1 `atomic T` 可用。
- 上游：Ct 1.2.1 的 `ct.pkg` 没有 C 标准键；消费方需显式 `--std=c11`，按 D-007 文档化合同验收，由 issue 0014 跟踪上游缺口（不阻断收口）。
- 规范迁移：issue 0012 已 `fixed`（2026-12-02），g0/g9 已转绿；D-006 已收敛。

## 已知风险

- C11 基线会改变包的最低构建要求；已由 D-007 确认按文档化合同验收。
- `atomic` 的 ABI/对齐依赖平台与编译器；T1 必须先出探针结论。
- 新增第 20 个模块会牵动模块表、T4 清单与收口版本；文档改动需与代码同批验收。
- `AtomicFlag` 用 `_Atomic(int)`（4 字节），不是 C 的 `atomic_flag`（1 字节）；不与 C `atomic_flag` 互换，README 与 ABI 探针已写明。
- Ct 1.2.1 不能在 `ct.pkg` 声明 C11；消费方默认 `-std=c99` 在严格编译器上会报 `_Atomic` 扩展，需显式 `--std=c11`；按 D-007 接受为文档化合同，issue 0014 跟踪上游。
- G0/G9 已于 2026-12-02 转绿；D-006 开卡放宽已收敛，不再适用。
