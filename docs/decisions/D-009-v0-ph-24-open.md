applies-to: v0.24.0
id: D-009
date: 2026-12-02
status: accepted
target: v0-PH-24
signer: USER
sign-date: 2026-12-02

# D-009：开 `v0-PH-24`，门禁完整性二期

| 项 | 值 |
| --- | --- |
| id | D-009 |
| date | 2026-12-02 |
| anchor | `8bedd9b` |
| status | accepted |
| trigger | 所有者选定候选 A：门禁完整性二期（2026-12-02，经审核人转达） |
| judge | USER |
| seats | REQ / EDITOR |
| scope | `v0-PH-24` 开卡；g8 六个子检查与版本状态文件、g1/g4/g8 单一判据、负例、0005 口径修复 |
| target | `v0-PH-24` |
| signer | USER |
| sign-date | 2026-12-02 |

## 决定

1. 按 PN-13 / PN-15 定稿 `v0-PH-24`：目录 `docs/phases/v0-PH-24/`、正式编号、
   `version-minor: 24`、编号账本追加一行；收口版本 `0.24.0`。
2. 范围限定为门禁完整性与口径修复，不新增 `std` API、不改既有模块行为：
   - 落地 `g8` 的 `g8-commit` / `g8-claim-cr` / `g8-negative` / `g8-phase-freeze` /
     `g8-red-proof` / `g8-tag` 六项，并接通 `g8-version` 所需的三份版本状态文件；
   - 把 `g1` / `g4` / `g8` 收敛到单一判据，用 fixture 证明与现判据等价；
   - 为新增门禁补负例与红证；
   - 修正 issue 0005 在 `docs/planning/pool.md` 与台账之间的口径矛盾。
3. 判定逻辑以规范仓 `spec.py` 为准（PN-11）。本仓只允许改适配层；若必须实现上游尚未提供的
   子检查，只能重新 vendor 上游或在 `deviation:` 登记并由 USER 签字，不得自行改写判定逻辑。
4. 本次只开卡与规划，不派工、不实施、不收口；完成后交审核人签收。
5. 签字：USER 2026-12-02（所有者选定 A）。
