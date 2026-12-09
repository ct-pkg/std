applies-to: v0.24.0

# Session map

| 对话名 | 角色 | 职责 | 作用域 |
| --- | --- | --- | --- |
| `lead` | EDITOR | 排期、拆任务、收口判定、发布清单 | 常驻 |
| `verify` | VERIFY | 复现、红证认定、独立验收 | 常驻 |
| `review` | REVIEW | 评审报告、issue 立项、P0/P1 清零 | 常驻 |
| `v0-PH-8-dev` | DEV | 实现 PH-8 任务、先红后绿 | `v0-PH-8` |
| `v0-PH-8-verify` | VERIFY | PH-8 红证与退出判据 | `v0-PH-8` |
| `v0-PH-8-review` | REVIEW | PH-8 评审 | `v0-PH-8` |
| `v0-PH-9-dev` | DEV | 实现 PH-9 任务、先红后绿 | `v0-PH-9` |
| `v0-PH-9-verify` | VERIFY | PH-9 红证与退出判据 | `v0-PH-9` |
| `v0-PH-9-review` | REVIEW | PH-9 评审 | `v0-PH-9` |
| `v0-PH-10-dev` | DEV | 实现 PH-10 任务、先红后绿 | `v0-PH-10` |
| `v0-PH-10-verify` | VERIFY | PH-10 红证与退出判据 | `v0-PH-10` |
| `v0-PH-10-review` | REVIEW | PH-10 评审 | `v0-PH-10` |
| `v0-PH-11-dev` | DEV | 实现 PH-11 任务、先红后绿 | `v0-PH-11` |
| `v0-PH-11-verify` | VERIFY | PH-11 红证与退出判据 | `v0-PH-11` |
| `v0-PH-11-review` | REVIEW | PH-11 评审 | `v0-PH-11` |
| `v0-PH-12-dev` | DEV | 实现 PH-12 任务、先红后绿 | `v0-PH-12` |
| `v0-PH-12-verify` | VERIFY | PH-12 红证与退出判据 | `v0-PH-12` |
| `v0-PH-12-review` | REVIEW | PH-12 评审 | `v0-PH-12` |
| `v0-PH-13-dev` | DEV | 实现 PH-13 任务、先红后绿 | `v0-PH-13` |
| `v0-PH-13-verify` | VERIFY | PH-13 红证与退出判据 | `v0-PH-13` |
| `v0-PH-13-review` | REVIEW | PH-13 评审 | `v0-PH-13` |
| `v0-PH-14-dev` | DEV | 实现 PH-14 任务、先红后绿 | `v0-PH-14` |
| `v0-PH-14-verify` | VERIFY | PH-14 红证与退出判据 | `v0-PH-14` |
| `v0-PH-14-review` | REVIEW | PH-14 评审 | `v0-PH-14` |
| `v0-PH-16-dev` | DEV | 实现 PH-16 任务、先红后绿 | `v0-PH-16` |
| `v0-PH-16-verify` | VERIFY | PH-16 红证与退出判据 | `v0-PH-16` |
| `v0-PH-16-review` | REVIEW | PH-16 评审 | `v0-PH-16` |

## 规则

- phase 对话命名：`v<M>-PH-<n>-dev` / `-verify` / `-review`；草案（`draft-*`）不得进入本表。
- `v0-PH-29` 已收口（`0.29.0`，`v0.29.0`，D-018）；`v0-PH-28` 已收口（`0.28.0`，`v0.28.0`，D-017）；`v0-PH-27` 已收口（`0.27.0`，`v0.27.0`，D-016）；`v0-PH-26` 已收口（`0.26.0`，`v0.26.0`；PATCH `0.26.1` 无 tag，D-015）；`v0-PH-25` 已收口（`0.25.0`，`v0.25.0`）；`v0-PH-24` 已收口（`0.24.0`，`v0.24.0`）；`v0-PH-8`–`v0-PH-16`、`v0-PH-21`、`v0-PH-22`、`v0-PH-23` 已收口；`v0-PH-15` 空号（D-004），`v0-PH-17`–`20` 空号（D-005）。`v0-PH-22`–`v0-PH-24` 由本会话完成验收与收口，未另建 phase 对话；后续 phase 在派工时再登记。
- 角色的读写边界见 `AGENTS.md` 生成块 §3 与 §5；`lead` 不写实现代码。
