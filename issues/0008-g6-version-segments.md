---
id: 0008
status: fix_verified
---

# Issue 0008：`g6` 的版本换算需按 D-005 分段（历史 `n + 4`，`v0-PH-21` 起 `n`）

| 项 | 值 |
| --- | --- |
| 编号 | 0008 |
| 状态 | **verified**（DEV 实现 + REV 复核，2026-11-29） |
| 类型 | 门禁变更（带负例） |
| 关联 | D-005（版本收敛）、`docs/planning/phase-id-ledger.md` |
| 提出日期 | 2026-11-29 |

## 1. 问题

`g6` 现在按永久偏移换算版本：

```text
$ grep -n "n + 4" tools/gate_checks.py
105:            if not any(re.match(rf"0\.{n + 4}\.\d+$", v) for n in ns):
```

D-005 自 `v0-PH-21` 起恢复 `MINOR == n`。若门禁不改，`v0-PH-21` 卡（`version-minor 21`）收口 `0.21.0` 时会被判「版本与 phase 不对应」。

## 2. 要求

`g6` 的版本匹配改为分段：

| 卡片号段 | 期望版本 |
| --- | --- |
| `v0-PH-8`–`v0-PH-16` | `0.<n + 4>.<patch>`（历史偏移，已发版） |
| `v0-PH-21` 起 | `0.<n>.<patch>`（D-005 收敛后） |

`v0-PH-17`–`20` 无卡片，不参与匹配。

## 3. 负例（必须随提交）

1. `v0-PH-21` 卡配 `0.21.0` → 绿；配 `0.25.0` → 红（旧偏移不再适用）。
2. `v0-PH-16` 卡配 `0.20.0` → 绿；配 `0.16.0` → 红（历史段仍按 `n + 4`）。
3. 卡片号落在 17–20 → 红（空号不得开卡）。

## 4. 验收

| # | 判据 | 命令 | 阈值 |
| --- | --- | --- | --- |
| 1 | 现状仍绿 | `bash tools/check.sh g6` | 退出 0 |
| 2 | 三条负例可复现 | `bash tools/tests/selftest.sh`（或等价） | 逐条红/绿符合 §3 |
| 3 | 全门禁 | `bash tools/check.sh all` | `gates: 10 ok` |


## 5. 红证（baseline `62b6e60`）

用修复前的 `tools/gate_checks.py` 跑新增 fixture：

```console
$ bash tools/tests/selftest.sh
FAIL: D-005 PH-21 uses minor 21: gate g6 unexpectedly failed
  FAIL  version 0.21.0 does not match any open/closed phase
# 退出码 1
```

## 6. 处置与复核（2026-11-29）

- `g6` 现在按卡片号分段：`v0-PH-8`–`16` 用 `n + 4`，`v0-PH-21` 起用 `n`；
- `v0-PH-17`–`20` 出现卡片直接判红；
- `selftest` 新增 4 个 fixture：PH-21/0.21 绿、PH-21/0.25 红、
  PH-17 红、PH-16/0.16 红（只保留 PH-16 卡时）。

复核：

```console
$ bash tools/tests/selftest.sh
selftest: 13 negative gates ok
$ bash tools/check.sh g6
  ok    g6
$ bash tools/check.sh g8
  ok    g8
```

门禁 `g0` / `g9` 因外部规范来源缺失仍无法运行；`g1`–`g8` 全绿。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0008 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | `v0-PH-21`（D-005 生效点） |
