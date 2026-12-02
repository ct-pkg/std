applies-to: v0.21.1

# D-006：`v0-PH-22` 开卡与 G0/G9 放宽

| 项 | 值 |
| --- | --- |
| id | D-006 |
| date | 2026-12-02 |
| anchor | `cfb754b` |
| status | accepted |
| trigger | 用户指令「取消 G0 红不得开新 phase 对本次的阻断，直接开 PH-22」 |
| judge | USER |
| seats | REQ |
| scope | `v0-PH-22` 开卡；`std::atomic`（第 20 个模块，C11 基线） |
| target | `v0-PH-22` |
| signer | USER |
| sign-date | 2026-12-02 |

## 决定

1. `v0-PH-22` 按 `draft-std-atomic` 定稿开卡，范围 `std::atomic`（第 20 个模块，C11 基线），
   收口版本 `0.22.0`。
2. 规范来源迁到 2.0.0，`bin/sync-agents.sh` 缺失；g0/g9 的修复由 issue 0012 跟踪。本次开卡按
   `AGENTS.md` 0.3 deviation 放宽：G0/G9 红不阻断 `v0-PH-22` 开卡。
3. 放宽仅限开卡；收口前必须完成 issue 0012，g0/g9 转绿后复核。未转绿不得收口。
4. 签字：USER 2026-12-02。

## 收敛记录

2026-12-02：独立复核 `python3 tools/spec.py g0/g9`、`stamp --check`、`bash tools/check.sh all`、
`bash tools/tests/selftest.sh`、`python3 tools/spec.py selftest --root .` 全绿；issue 0012 为 `fixed`；
AGENTS 0.3 的 G0/G9 放宽条目已标记失效。D-006 不再构成 `v0-PH-22` 的开卡放宽。
