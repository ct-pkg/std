applies-to: v0.24.0
phase-id: v0-PH-24
version-minor: 24

# v0-PH-24：门禁完整性二期

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-24` |
| version-minor | 24 |
| 目标 | 把 `g8` 六个具名 skip 变成真检查，接通版本状态文件，并把 `g1` / `g4` / `g8` 收敛到单一判据，用 fixture 与负例证明等价 |
| 规范版本 | 2.0.0 |
| 依赖 | `v0-PH-23` 已收口（`0.23.0`，`v0.23.0` tag）；`spec.py selftest` 71/71；issue 0015（vendored `spec.py` 偏离）仍生效；issue 0014（上游 C11 清单键）不阻断本 phase |
| 状态 | 已开卡（待实施） |
| 开卡授权 | D-009（USER 2026-12-02） |
| 已知风险 | `spec.py` 六个子检查是上游“未实现”，本仓不能自行改判定逻辑；版本状态文件会改变 `g8-version` 判定；`g1/g4` 历史卡与存量文档可能不兼容新判据；负例必须真实变红 |

## 授权

- 正式编号：`v0-PH-24`
- 收口版本：`0.24.0`（`MINOR = n = 24`，D-005 收敛后不再偏移）
- 所有者授权：D-009（USER 2026-12-02，选定候选 A）
- 定稿方式：PN-13 三件原子（目录、卡头、账本行）；PN-15 授权来自 D-009
- 本卡只开卡；不派工、不开工、不收口

## 背景

`v0-PH-23` 已把 `g2/g3/g5/g6` 接到 `spec.py`，并在 `check.sh all` 纳入 `spec.py selftest`。
但 `spec.py selftest` 仍具名输出六项 `g8`“未实现”，`g8-version` 因三份版本状态文件缺失
实际停用；`g1/g4/g8` 仍走 `tools/gate_checks.py`，与 `spec.py` 双口径并存。发布纪律
（AGENTS 0.4）要求 tag 前全绿，但关键发布判据尚未机器化。

## 范围

**做**：

- 落地 `g8` 六项：`g8-commit`（一提交一事 / 路径在角色权限内）、`g8-claim-cr`、`g8-negative`
  （门禁变更带负例）、`g8-phase-freeze`（退出判据未被修改）、`g8-red-proof`（红证父提交）、
  `g8-tag`（tag 名 / annotated / 指向提交）。
- 建立 `docs/version.txt`、`docs/version-prev.txt`、`docs/version-log.txt`，接通 `g8-version`
  的版本推进判定（含 `v0-PH-8`–`16` 偏移与 `v0-PH-21` 起 `MINOR == n` 的历史分段）。
- 把 `g1` / `g4` / `g8` 收敛到单一判据：同源判定 + 适配层，或用 fixture 证明两条路径的
  退出码与失败条目逐字一致。
- 每个新增门禁至少一条负例：先红（附 `baseline: <sha>` 与原始输出），再绿。
- 修正 issue 0005 的口径：`docs/planning/pool.md` 与 issue 0005 / 台账统一为 `fix_verified`。

**不做**：

- 不改 `spec.py` 判定逻辑（PN-11）；上游未实现时只能重新 vendor 或签 `deviation:`。
- 不新增或修改 `std` 任何模块 API/ABI。
- 不改已发布 tag 与历史提交；不动 `0.23.0` 的 tag 指向。
- 不做 ISO C/POSIX 能力项（候选 B）与 `std::atomic` 扩展（候选 C）。

## 交付物清单

- `tools/check.sh`、`tools/gate_checks.py`、`tools/spec.py`（仅 vendor 或适配层）：`g8` 六项与单一判据
- `docs/version.txt`、`docs/version-prev.txt`、`docs/version-log.txt`
- `tools/tests/selftest.sh`：新增负例与红证
- `docs/planning/pool.md`、`issues/0005-builtin-layer-followups.md`：0005 口径
- `docs/planning/roadmap.md`、`CHANGELOG.md`：0.24.0 收口

## 任务清单

| 任务 | 交付物 | 验收命令 | 回滚方式 |
| --- | --- | --- | --- |
| T1 | `g8` 六项接通：优先重新 vendor 上游 `spec.py`；上游未提供时在适配层实现并在 `deviation:` 登记（USER 签字） | `python3 tools/spec.py selftest --root .` 六项不再是「未实现」；`bash tools/check.sh g8` 退出 0 | 恢复 `tools/spec.py` 与 `gate_checks.py` 到 `0.23.0` 版本，保留负例文件 |
| T2 | 三份版本状态文件，接通 `g8-version` | `python3 tools/spec.py g8-version` 对 `docs/version*.txt` 给出与规范一致的判定；缺文件/错号时红 | 删除三份文件并关闭对应检查，回到 PH-23 行为 |
| T3 | `g1` / `g4` / `g8` 单一判据，用 fixture 证明与现判据等价 | 同一 fixture 下 `check.sh` 与 `spec.py` 的退出码、失败条目逐字一致（提供比对脚本输出） | 恢复 `check.sh` 到双口径，保留对比证据 |
| T4 | 每个新增门禁至少一条负例与红证 | `bash tools/tests/selftest.sh` 通过且包含新增负例；红证带 `baseline: <sha>` 与原始输出 | 移除新增负例，保留原有 21 条 |
| T5 | 0005 口径修复：pool.md / issue 0005 / 台账一致 | `python3 tools/spec.py g6 --root .` rc=0；`grep 0005 docs/planning/pool.md` 不再出现 `deferred` | 恢复 `pool.md` 原文案；issue 0005 不动 |
| T6 | 0.24.0 收口：版本、CHANGELOG、roadmap、annotated tag | `bash tools/check.sh all` 10/10 且末行含 `spec.py selftest ok`；`python3 tools/spec.py selftest --root .` 全绿后建 `v0.24.0` | 收口提交与 tag 未推送时撤销；已推送则不改 tag，按 fix 走 PATCH |

## 退出判据

1. `python3 tools/spec.py selftest --root .` 中六个 `g8` 子检查不再显示「未实现」，且全部通过。
2. `docs/version.txt` / `version-prev.txt` / `version-log.txt` 三份同时存在并一致；`g8-version`
   能对正确推进给出绿、对错误 PATCH/MINOR 给出红。
3. `g1` / `g4` / `g8` 在同一 fixture 上只走一条判据，或两条路径的退出码与失败条目逐字一致；
   比对输出入库。
4. 每个新增门禁至少一条负例在 `tools/tests/selftest.sh` 中可复现，红证带 `baseline: <sha>`。
5. issue 0005 在 pool.md、issue 与台账三处口径一致；`spec.py g6` 与 `check.sh g6` 均通过。
6. `bash tools/check.sh all` 10/10 且末行为 `gates: 10 ok, 0 failed/blocked; spec.py selftest ok`；
   `spec.py g0/g9` 全绿。
7. 正式卡 `MINOR = 24`，收口版本 `0.24.0`，annotated tag `v0.24.0` 指向收口提交。
8. 任务清单每项可独立验收。

## 依赖

- 前置：`v0-PH-23` 收口（`0.23.0`）与 `v0.23.0` tag；`spec.py selftest` 71/71。
- 规范：2.0.0；`g8` 六项与 `g8-version` 的判定逻辑以规范仓为准（PN-11）。
- 偏离：issue 0015 的 vendored `spec.py` 行解析偏离仍生效；本 phase 重新 vendor 时须复核。
- 外部：issue 0014（CT 上游 C11 清单键）保持 `open`，不阻断本 phase。

## 已知风险

- 上游 `spec.py` 若仍未实现六个 `g8` 子检查，本仓只能在适配层补齐并签 `deviation:`；
  触发信号：重新 vendor 后 `selftest` 仍报「未实现」。
- 三份版本状态文件一旦启用，`g8-version` 可能对历史 `v0-PH-8`–`16` 的 `+4` 偏移与
  `v0-PH-21` 起的 `MINOR == n` 分段判定报红。触发信号：`g8-version` 对历史版本失败。
- `g1/g4` 切换到 `spec.py` 后，历史卡（规范版本 1.17.0）与存量文档可能被判红。
  触发信号：`g1`/`g4` 出现历史对象失败条目。
- 负例若只断言退出码、不比对失败条目，等价性证明不成立。触发信号：fixture 比对输出为空。
