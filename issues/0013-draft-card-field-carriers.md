---
id: 0013
status: fixed
---

# Issue 0013：`g1` 的草案分支只认表格行，误判合规草案卡

| 项 | 值 |
| --- | --- |
| 编号 | 0013 |
| 状态 | **fixed**（红证 `88ac7cb`，绿证见 §6） |
| 类型 | 门禁缺陷（字段承载形态） |
| 版本落点 | 无版本变更（按 issue 0008 先例，门禁修复不改版本） |
| 提出日期 | 2026-12-02 |
| 来源 | 复核 `e7a2b69`（`docs/phases/draft-std-atomic/card.md`）时发现 |
| 关联 | PN-12、PN-14、issue 0012 |

## 1. 现象

草案卡按规范在卡头写 `phase-id:` 与 `status:` 两行，`g1` 仍判红：

```console
$ python3 tools/gate_checks.py g1 --root .
  FAIL  draft-std-atomic: phase-id mismatch
  FAIL  draft-std-atomic: missing status draft
```

同一张卡上 `g4`、`g8` 都通过。

## 2. 根因

`tools/gate_checks.py` 的草案分支把字段承载形态写死成表格行：

```python
if f"| phase-id | `{base}` |" not in ds: self.fail(f"{base}: phase-id mismatch")
if "| status | draft |" not in ds: self.fail(f"{base}: missing status draft")
```

而 PN-12 的原文是「卡头写 `phase-id: draft-<slug>` 与 `status: draft`」。草案卡照做，于是
「合规写法」被门禁判成缺失。规范仓 `spec.py` 的字段读取按「前置 `key: value`、表格行、
小节」三种形态放宽，本仓适配层没有跟上。

## 3. 影响

- 合规草案卡无法通过 `g1`，会把「卡不合规」的结论错误地安在作者身上；
- 若为迁就门禁在卡里重复写表格行，会出现同一字段两处承载，干扰定稿时的原子改名；
- 不影响 `tests/run.sh`、构建与运行。

## 4. 期望

`g1` 草案分支接受 PN-12 的三种承载形态（卡头 `key: value`、表格行、字段小节），且：

- 字段值必须与目录名一致；
- `status` 必须是 `draft`；
- 草案不得占用 `v<M>-PH-<n>` 正式号；
- 草案不得出现 `version-minor`；
- 同一字段多处承载且值冲突时判红。

## 5. 处置

按 G8「门禁变更带负例」：先加正例/负例到 `tools/tests/selftest.sh`（红），再放宽
`tools/gate_checks.py` 的取值（绿），不改任何其它判定。

## 6. 证据

- 红证：`bash tools/tests/selftest.sh` 在正例「draft head keys」处失败；
- 绿证：修复后 `bash tools/tests/selftest.sh` → `selftest: 16 negative gates ok`；
  `python3 tools/gate_checks.py g1 --root .` → `ok g1`（`draft-std-atomic` 通过）。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0013 |
| 状态 | fixed |
| 写者角色 | DEV |
| 落点 | `0.21.1` |
