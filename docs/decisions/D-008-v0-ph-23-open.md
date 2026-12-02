applies-to: v0.23.0
id: D-008
date: 2026-12-02
status: accepted
target: v0-PH-23
signer: USER
sign-date: 2026-12-02

# D-008：开 `v0-PH-23`，收敛评审发现与 spec 2.0 门禁接线

| 项 | 值 |
| --- | --- |
| id | D-008 |
| date | 2026-12-02 |
| anchor | `4e215f9` |
| status | accepted |
| trigger | 审核人 2026-12-02 全面评审核对指令：开 phase 卡收敛评审发现，不提前派工、不收口 |
| judge | USER |
| seats | REQ / EDITOR |
| scope | `v0-PH-23` 开卡；spec 2.0 全门禁接线、issue 台账补齐、当前态文档与旧规范清理、发布纪律固化 |
| target | `v0-PH-23` |
| signer | USER |
| sign-date | 2026-12-02 |

## 决定

1. 按 PN-13 / PN-15 定稿 `v0-PH-23`：目录 `docs/phases/v0-PH-23/`、正式编号、
   `version-minor: 23`、编号账本追加一行；收口版本 `0.23.0`（D-005 之后 `MINOR == n`）。
2. 范围限定为评审发现的整改，不新增 `std` API、不改既有模块行为：
   - 把 `g2` / `g3` / `g5` / `g6` 接入 `spec.py`，并把 `spec.py selftest` 纳入
     `bash tools/check.sh all`；
   - 补齐 16 个 issue 的 5.4 台账字段，`verified` 归一为规范八词内的 `fix_verified`；
   - 归档/删除旧的 `docs/spec/ai-coding-workflow.md`（1.17.0 草稿），同步
     `tools/legacy-docs.txt`；
   - 把“tag 前 CI 绿 + 全门禁 + spec selftest”写进收口流程，记录 `v0.22.0` 早于红 CI
     发布纪律问题。
3. 若某道门禁无法在不改 `spec.py` 判定逻辑（PN-11）的前提下接入，只能登记
   `deviation:` 并由 USER 签字；不得由实施方自行放宽。
4. 本次只开卡，不派工、不实施、不收口；实施由执行方按卡片任务清单推进。
5. 签字：USER 2026-12-02（审核人转达的会话指令）。
