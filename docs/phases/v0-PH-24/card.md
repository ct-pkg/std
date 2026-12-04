applies-to: v0.24.0
phase-id: v0-PH-24
version-minor: 24

# v0-PH-24：门禁完整性二期

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-24` |
| version-minor | 24 |
| 目标 | 把 `g8` 六个具名 skip 变成真检查，接通版本状态文件，把 `g1` / `g4` / `g8`（含 `g1-draft` / `g8-draft`）收敛到单一判据，并用 fixture 与负例证明等价 |
| 规范版本 | 2.0.0 |
| 依赖 | `v0-PH-23` 已收口（`0.23.0`，`v0.23.0` tag）；`spec.py selftest` 71/71；issue 0015（vendored `spec.py` 偏离）仍生效；issue 0014（上游 C11 清单键）不阻断本 phase |
| 状态 | 已收口（`v0.24.0`） |
| 开卡授权 | D-009（USER 2026-12-02） |
| 已知风险 | 上游 `spec.py` 可能仍未实现六项；`g8-version` 会重判历史偏移；`g1/g4` 历史卡与存量文档与上游判据冲突；负例必须真实变红 |

## 授权

- 正式编号：`v0-PH-24`
- 收口版本：`0.24.0`（`MINOR = n = 24`，D-005 收敛后不再偏移）
- 所有者授权：D-009（USER 2026-12-02，选定候选 A）
- 定稿方式：PN-13 三件原子（目录、卡头、账本行）；PN-15 授权来自 D-009
- 本卡只开卡；不派工、不开工、不收口

## 背景与量化

`v0-PH-23` 已把 `g2/g3/g5/g6` 接到 `spec.py`。但 `spec.py g8` 仍输出 6 条 `skip`（commit /
claim-cr / negative / phase-freeze / red-proof / tag）和 1 条 `skip g8-version`，且 `rc=0`，
只看退出码会假绿；`g1-draft` / `g8-draft` 在 `spec.py` 已实现但未接门禁；`g1/g4/g8` 仍走
`tools/gate_checks.py`。

`spec.py g4 --root .` 当前 `rc=1`，共 **138 条**：4 条 `g4-size`（`README.md` 657 行、
`docs/design/std-scope-and-presentation.md` 747 行、`docs/libc-inventory.md` 327 行、
`docs/review/std-scope-con-argument.md` 522 行）与 134 条 `g4-anchors`（列出 6 条，另有 128 条）。
本地 `check.sh g4` 为 `ok`，差异来自 D-001 存量豁免。

## 范围

**做**：

- 落地 `g8` 六项：`g8-commit`、`g8-claim-cr`、`g8-negative`、`g8-phase-freeze`、
  `g8-red-proof`、`g8-tag`。
- 建立 `docs/version.txt`、`docs/version-prev.txt`、`docs/version-log.txt`，接通 `g8-version`。
- 把 `g1` / `g4` / `g8` 及 `g1-draft` / `g8-draft` 收敛到单一判据；非 legacy 对象用 fixture
  证明 `check.sh` 与 `spec.py` 的退出码、失败条目逐字一致。
- 每个新增门禁至少一条负例：先红（`baseline: <sha>` + 原始输出），再绿。
- 修正 issue 0005 口径，使 pool.md、issue 正文、台账三处一致。

**不做**：

- 不改 `spec.py` 判定逻辑（PN-11）；六项以“上游已实现并重新 vendor”为硬前置，**不设适配层 fallback**。
- 不拆分 657 行 README、不重写 134 条历史锚点；legacy 对象按待签 deviation 处理。
- 不新增或修改 `std` 任何模块 API/ABI；不动已发布 tag。

## 交付物清单

- `tools/spec.py`（重新 vendor）、`tools/check.sh`、`tools/gate_checks.py`：g8 六项与单一判据
- `docs/version.txt`、`docs/version-prev.txt`、`docs/version-log.txt`
- `tools/tests/fixtures/gate-equivalence/`、`tools/gates/compare-gates.sh`
- `docs/review/v0-PH-24-gate-equivalence.md`：等价比对输出
- `tools/tests/selftest.sh`：新增负例与红证
- `docs/planning/pool.md`、`issues/0005-builtin-layer-followups.md`：0005 三处口径
- `CHANGELOG.md`、`docs/planning/roadmap.md`：0.24.0 收口

## B4 deviation（已签）

- deviation: g4 对 D-001 legacy 对象的适配层差异
  - 生效日期: 待签
  - 范围: `tools/check.sh` 的 `g4` / `tools/gate_checks.py` 的 `g4`
  - 依据: D-001（USER 2026-11-19）已授权存量文档豁免 G4 的 300 行 / snippet / `applies-to`
  - 差异: 适配层对 `tools/legacy-docs.txt` 中的对象跳过 `g4-size` / `g4-anchors`；
    非 legacy 对象与 `spec.py g4` 同判据
  - 量化: `spec.py g4` 当前 138 条（4 条 size + 134 条 anchors；`README.md` 657 行）
  - 收敛: 存量对象被实质改动（新增章节/重写 >30%）或 D-001 撤销时复核
  - 签字: USER 2026-12-04

## 任务清单

| 任务 | 交付物 | 验收命令 | 回滚方式 | effort | 提交 |
| --- | --- | --- | --- | --- | --- |
| T1 | 重新 vendor 上游已实现六项的 `spec.py`（硬前置；上游未实现则停下报告） | `python3 tools/spec.py g8 --root .` 输出不再含 `skip g8-commit` / `claim-cr` / `negative` / `phase-freeze` / `red-proof` / `tag`；`python3 tools/spec.py selftest --root .` rc=0 且六项不再是「未实现」 | 恢复 `tools/spec.py` 到 `0.23.0` 版本 | M | 单提交 |
| T2 | 三份版本状态文件，接通 `g8-version` | `python3 tools/spec.py g8 --root .` 不再含 `skip g8-version`；正例绿、错误 MINOR/PATCH fixture 红（红证入 selftest） | 删除三份文件并关闭对应检查 | S | 单提交 |
| T3 | `g1/g4/g8` 与 `g1-draft/g8-draft` 单一判据；fixture 与比对脚本 | `bash tools/gates/compare-gates.sh` 对 `tools/tests/fixtures/gate-equivalence/` 输出逐字一致；结果落 `docs/review/v0-PH-24-gate-equivalence.md`；`check.sh g4` 与 `spec.py g4` 仅 legacy 对象不同且计数为 138 | 恢复 `check.sh` / `gate_checks.py` 到双口径 | M | 单提交 |
| T4 | 六项 + `g8-version` 的负例与红证 | `bash tools/tests/selftest.sh` rc=0 且末行计数 ≥28；`grep -c 'baseline:' tools/tests/selftest.sh` ≥7；每条新负例能复现红 | 移除新增负例，保留原 21 条 | M | 单提交 |
| T5 | 0005 三处口径：开卡提交 `54e73a3` 已改 pool.md；T5 补 issue 0005 正文 `**verified**` → `fix_verified` 并加断言 | `! grep -q 'deferred' docs/planning/pool.md`；`! grep -q '\*\*verified\*\*' issues/0005-builtin-layer-followups.md`；`grep -q 'fix_verified' docs/planning/pool.md issues/0005-builtin-layer-followups.md`；`python3 tools/spec.py g6 --root .` rc=0 | 回退 pool.md 到 `54e73a3` 前文案，并把 issue 0005 正文恢复为 `**verified**` | S | 单提交 |
| T6 | 0.24.0 收口：版本、CHANGELOG、roadmap、annotated tag | `bash tools/check.sh all` 末行 `gates: 10 ok, 0 failed/blocked; spec.py selftest ok`；`git ls-remote origin refs/heads/main` 等于 `git rev-parse HEAD`；该 SHA 的 CI 为 success；`git rev-parse HEAD` 等于 `git rev-parse v0.24.0^{}` | 未推送撤销；已推送按 fix 走 PATCH | S | 单提交 |

## 退出判据

1. `python3 tools/spec.py g8 --root .` 不再输出六项 `skip`；`python3 tools/spec.py selftest --root .`
   中六项不再是「未实现」且全部通过。
2. `docs/version.txt` / `version-prev.txt` / `version-log.txt` 三份同时存在并一致；
   `spec.py g8` 不再输出 `skip g8-version`，正例绿、错误推进 fixture 红。
3. 非 legacy 对象在 `g1/g4/g8`（含 `g1-draft`/`g8-draft`）上只走一条判据，或两条路径退出码与
   失败条目逐字一致；legacy 对象按 D-001 与待签 deviation 跳过，`spec.py g4` 的 138 条差异
   已量化并入库；`docs/review/v0-PH-24-gate-equivalence.md` 可核对。
4. 每个新增门禁至少一条负例在 `tools/tests/selftest.sh` 可复现，红证带 `baseline: <sha>`；
   负例总数 ≥28，`baseline:` 计数 ≥7。
5. issue 0005 在 pool.md、issue 正文、台账三处均为 `fix_verified`；无 `deferred`、无 `**verified**`；
   `spec.py g6` 与 `check.sh g6` 均通过。
6. `bash tools/check.sh all` 10/10，末行为 `gates: 10 ok, 0 failed/blocked; spec.py selftest ok`；
   `spec.py g0/g9` 全绿。
7. 正式卡 `MINOR = 24`，收口版本 `0.24.0`，annotated tag `v0.24.0` 指向收口提交；同时满足
   AGENTS 0.4 第 3/4 条：目标提交已推 `main`、该提交 CI 绿、`HEAD` 与 tag 指向一致。
8. 任务清单每项可独立验收。

## 依赖

- 前置：`v0-PH-23` 收口（`0.23.0`）与 `v0.23.0` tag；`spec.py selftest` 71/71。
- 硬前置：上游 `spec.py` 已实现六个 `g8` 子检查；本仓只做重新 vendor，不在适配层补判定逻辑。
- 规范：2.0.0；`g8` 六项与 `g8-version` 判定以规范仓为准（PN-11）。
- 偏离：issue 0015 的 vendored `spec.py` 行解析偏离仍生效，重新 vendor 时须复核；g4 legacy
  差异见「待 USER 签字的 deviation」。
- 外部：issue 0014（CT 上游 C11 清单键）保持 `open`，不阻断本 phase。

## 已知风险

- 上游未实现六项时，本 phase 无法满足 T1；只能停下报告，不能用适配层伪造 `selftest` 绿。
- 启用版本状态文件后，`g8-version` 可能对 `v0-PH-8`–`16` 的 `+4` 偏移与 `v0-PH-21` 起的
  `MINOR == n` 分段报红。触发信号：历史版本 fixture 失败。
- `g1/g4` 切换判据后，历史卡（规范版本 1.17.0）与存量文档可能被判红。触发信号：出现历史对象
  失败条目；按待签 deviation 与 D-001 处理。
- 负例若只断言退出码、不比对失败条目，等价性证明不成立。触发信号：比对输出为空。
