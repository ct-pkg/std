applies-to: v0.23.0
phase-id: v0-PH-23
version-minor: 23

# v0-PH-23：spec 2.0 全门禁接线与评审核对

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-23` |
| version-minor | 23 |
| 目标 | 把评审发现的两套门禁判据收敛成一套：`g2/g3/g5/g6` 接入 `spec.py`、issue 台账补齐、旧规范副本清理、发布纪律固化 |
| 规范版本 | 2.0.0 |
| 依赖 | `v0-PH-22` 已收口（`0.22.0`）；`0.22.1` PATCH 已发布；评审基线 `4e215f9`；issue 0016 `fixed`；issue 0014（上游 C11 清单键）不阻断本 phase |
| 状态 | 已收口（2026-12-02，`v0.23.0`） |
| 开卡授权 | D-008（USER 2026-12-02） |
| 已知风险 | `spec.py` 的 `g2/g3/g5` 字段契约与本仓现有文档结构差异较大；台账 16 份历史文件需逐条补字段；旧规范副本可能被外部引用；PN-11 禁止改判定逻辑 |

## 授权

- 正式编号：`v0-PH-23`
- 收口版本：`0.23.0`（`MINOR = n = 23`，D-005 收敛后不再偏移）
- 所有者授权：D-008（USER 2026-12-02）
- 定稿方式：PN-13 三件原子（目录、卡头、账本行）；PN-15 授权来自 D-008
- 本卡只开卡；不派工、不开工、不收口

## 评审输入与逐条判定

评审基线 `4e215f9`，审核人 2026-12-02 报告。逐条判定与落点如下。

| 编号 | 判定 | 依据 | 落点 |
| --- | --- | --- | --- |
| P1-1 | 真缺陷 | `tools/check.sh` 只把 `g0/g9` 接 `spec.py`；直接跑 `spec.py g2/g3/g5/g6` 均 rc=1，AGENTS 0.3 未登记该局部偏离 | T1 |
| P1-2 | 真缺陷 | `spec.py g6` 对 16 个 issue 全红（缺「台账字段」）；`verified` 不在规范八词内 | T2 |
| P2-1 | 真缺陷（流程） | `v0.22.0` tag（`ed3c751`）早于 `c4dfd34` 的 CI 修复，发布时 CI 未绿 | T4 |
| P2-2 | 真缺陷（门禁假绿） | `g4` 只查 `applies-to` 存在、`g6` 只查状态词；约十处陈旧仍通过。当前态部分已在 `66a58fb` 修复，旧规范副本留给 T3 | T3 |
| P2-3 | 真缺陷 | PH-22 卡头曾为 `v0.21.0` / 1.17.0 / 进行中，任务表缺回滚列；已在 `66a58fb` 修正 | 已修（`66a58fb`） |
| P2-5 | 不成立（当前 HEAD） | `methodology/*.md` 已在 `f7b6aa7` 提交，`sha256` 与 AGENTS pin 逐字一致；仅“上游 tag/commit 溯源”可加强，列为 T3 可选说明 | T3（可选） |
| P3-1 | 真缺陷 | roadmap §5 未限定 `MINOR = n + 4` 只适用 `v0-PH-8`–`v0-PH-16`；已在 `66a58fb` 修正 | 已修（`66a58fb`） |
| P3-2 | 真缺陷 | `docs/spec/ai-coding-workflow.md` 是 1.17.0 草稿，未随 2.0.0 更新 | T3 |
| P3-3 | 真缺陷 | `bash tools/check.sh all` 不含 `spec.py selftest` | T1 |

## 范围

**做**：

- `g2` / `g3` / `g5` / `g6` 从 `gate_checks.py` 的本地判据切到 `spec.py`，或在 PN-11 允许的
  适配层内让两者对同一 fixture 给出相同退出码；`check.sh all` 纳入 `spec.py selftest`。
- 16 个 issue 补 5.4 台账字段（`编号` / `状态` / `写者角色` / `落点` 与「台账字段」小节），
  `verified` 归一为 `fix_verified`。
- 归档或删除 `docs/spec/ai-coding-workflow.md`，同步 `tools/legacy-docs.txt`；补充
  `methodology/` 双正文的上游版本/提交溯源说明。
- 收口流程增加“tag 前 CI 绿 + 全门禁 + `spec.py selftest`”，并把 `v0.22.0` 早于红 CI 的
  教训写成流程条款。
- 0.23.0 收口：版本落点、CHANGELOG、roadmap、annotated tag。

**不做**：

- 不新增或修改 `std` 任何模块的 API/ABI。
- 不改 `spec.py` 的判定逻辑（PN-11）；确需放宽只能走 `deviation:` 并由 USER 签字。
- 不追溯改写已发布 tag 与历史提交。
- 不在本 phase 内收口 issue 0014（上游依赖，保持 `open`）。

## 交付物清单

- `tools/check.sh`、`tools/gate_checks.py`：`g2/g3/g5/g6` 接线与 `spec.py selftest` 入口
- `docs/acceptance.md`：`g2` 所需字段
- `tools/tests/selftest.sh`：`g5` 所需命令/期望字段
- `issues/*.md`：16 份台账字段与状态归一
- `docs/spec/ai-coding-workflow.md`：归档或删除；`tools/legacy-docs.txt` 同步
- `AGENTS.md`：发布纪律条款
- `CHANGELOG.md`、`docs/planning/roadmap.md`：0.23.0 收口

## 任务清单

| 任务 | 交付物 | 验收命令 | 回滚方式 |
| --- | --- | --- | --- |
| T1 | `g2/g3/g5` 接入 `spec.py`；`spec.py selftest` 纳入 `check.sh all` | `python3 tools/spec.py g2 --root .`、`g3`、`g5` 均 rc=0；`bash tools/check.sh all` 含 selftest 且不回归 | 恢复 `check.sh` 与 `gate_checks.py` 到接线前版本，保留 `spec.py` 不动 |
| T2 | 16 个 issue 的台账字段与状态归一 | `python3 tools/spec.py g6 --root .` rc=0；`bash tools/check.sh g6` 通过 | 逐文件回退台账字段；不改 issue 正文结论 |
| T3 | 旧规范副本归档/删除与 `legacy-docs.txt` 同步；双正文溯源说明；包内 README（如 `std/atomic/README.md`）的 `applies-to` 随 0.23.0 发行刷新 | `bash tools/check.sh g4` 通过；`docs/spec/ai-coding-workflow.md` 不再作为现行规范；包内 README 在 `v0.23.0` tag 后与 HEAD 一致 | 从提交历史恢复该文件并回退 `legacy-docs.txt`；包内 README 回退到发行前版本 |
| T4 | 发布纪律写入 `AGENTS.md`（tag 前 CI 绿 + 全门禁 + selftest） | `bash tools/check.sh g0`、`g8` 通过；条款可逐条核对 | 回退 `AGENTS.md` 对应小节 |
| T5 | 0.23.0 收口：版本、CHANGELOG、roadmap、annotated tag | `bash tools/check.sh all` 10/10；`python3 tools/spec.py selftest --root .` 全绿后建 `v0.23.0` | 收口提交与 tag 未推送时撤销；已推送则不改 tag，按 fix 走 PATCH |

## 退出判据

1. `python3 tools/spec.py g2/g3/g5/g6 --root .` 四条命令退出码均为 0，`bash tools/check.sh all`
   内含 `spec.py selftest` 且输出全绿。
2. 16 个 issue 均有「台账字段」小节，`编号` / `状态` / `写者角色` / `落点` 非空，状态在规范八词内；
   不再出现 `verified`。
3. `docs/spec/ai-coding-workflow.md` 已归档或删除，`tools/legacy-docs.txt` 与实际文件一致；
   `methodology/` 双正文的上游溯源说明可核对；包内 README 的 `applies-to` 在 `v0.23.0` 收口后与 HEAD 一致。
4. `AGENTS.md` 的收口流程明确“tag 前 CI 绿 + 全门禁 + `spec.py selftest`”，并能对应到 `v0.22.0`
   早于红 CI 的教训。
5. `bash tools/check.sh all` 10/10；`python3 tools/spec.py g0/g9` 全绿。
6. 正式卡 `MINOR = 23`，收口版本 `0.23.0`，annotated tag `v0.23.0` 指向收口提交。
7. 任务清单每项可独立验收。

## 收口对照（2026-12-02）

| 项 | 结果 / 证据 |
| --- | --- |
| T1 g2/g3/g5 接线 | `a7a2285`；`spec.py g2/g3/g5 --root .` 均 rc=0；`check.sh all` 增加 `== spec.py selftest ==` |
| T2 台账补齐 | `0637fb6`；`spec.py g6` → `16 条台账合法（fix_verified=6 fixed=4 open=1 superseded=5）` |
| T3 旧规范清理 | `0c62bfe` 删除 1.17 副本，新增 `docs/spec/README.md` 溯源，`legacy-docs.txt` 同步 |
| T4 发布纪律 | `5678e6c`；`AGENTS.md` 0.4 五条发布前检查 + `v0.22.0` 教训 |
| T5 收口 | `ct.pkg` / README / roadmap / CHANGELOG 均为 `0.23.0`；annotated tag `v0.23.0` |
| 退出判据 1 | `spec.py g2/g3/g5/g6` rc=0；`check.sh all` 末行 `gates: 10 ok, 0 failed/blocked; spec.py selftest ok` |
| 退出判据 2 | 16 份 issue 均有「台账字段」，状态计数见 T2；无 `verified` |
| 退出判据 3 | `docs/spec/ai-coding-workflow.md` 已删除；`std/atomic/README.md` 的 `applies-to` 为 `v0.23.0` |
| 退出判据 4 | `AGENTS.md` 0.4 四条发布前检查，教训条目引用 `ed3c751` / `c4dfd34` |
| 退出判据 5 | `bash tools/check.sh all` 10/10；`spec.py g0/g9` rc=0 |
| 退出判据 6 | `MINOR = 23`，版本 `0.23.0`，annotated tag `v0.23.0` |
| 退出判据 7 | T1–T5 均在上表逐项验收 |
| 测试与自证 | `tests/run.sh` → `std: 26 passed, 0 failed`；`spec.py selftest` → 71 passed, 0 failed |
| 偏差状态 | D-006 已于 2026-12-02 收敛；`v0.22.1` fix tag 偏离随本 tag 覆盖而失效（AGENTS 0.3） |

## 依赖

- 前置：`v0-PH-22` 收口（`0.22.0`）、`0.22.1` PATCH（issue 0016）。
- 评审输入：审核人 2026-12-02 报告（基线 `4e215f9`）。
- 外部：issue 0014 上游 C11 清单键缺口，保持 `open`，不阻断本 phase。
- 规范：2.0.0，判定逻辑以 `tools/spec.py` 为准（PN-11）。

## 已知风险

- `spec.py g2/g3/g5` 要求 `acceptance` / 构建测试命令 / selftest 的明确字段；现有文档只有自由文本，
  需要补结构，改动面可能超出预期。触发信号：任一 gate 的失败条目仍指向字段缺失。
- 16 份 issue 跨越多期，状态词与正文结论可能冲突。触发信号：`spec.py g6` 报“front matter 与台账状态不一致”。
- 删除旧规范副本可能被外部文档链接。触发信号：`g4` 报死链。
- 若接线必须改 `spec.py` 判定逻辑，按 PN-11 只能停下并请 USER 签 `deviation:`。
