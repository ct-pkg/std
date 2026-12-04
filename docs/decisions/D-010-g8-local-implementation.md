applies-to: v0.24.0

# D-010：`g8` 六项由本仓 vendored `spec.py` 实现

| 项 | 值 |
| --- | --- |
| id | D-010 |
| date | 2026-12-04 |
| anchor | `12b26d3` |
| status | accepted |
| trigger | 用户指令“我们现在解决这两个前置问题吧” |
| judge | USER |
| signer | USER |
| seats | REQ / DEV |
| scope | `tools/spec.py` 的 `g8-commit` / `g8-claim-cr` / `g8-negative` / `g8-phase-freeze` / `g8-red-proof` / `g8-tag` |
| target | `v0-PH-24` |

## 决定

1. 上游 2.0.0 的 `spec.py` 尚未实现六项 `g8` 子检查；本仓 vendored 副本按
   issue 0015 的裁决补齐实现，六项按本仓可执行的最小判据落地：
   commit 路径/正文、claim CR、门禁负例、phase 卡片任务/退出判据冻结、fix
   红证、phase tag。
2. 该实现只在本仓 `tools/spec.py`，不写上游、不建适配层 fallback；上游合入
   同等判定后重新 vendor，并以 `stamp --check` 与负例复核。
3. 本决定解除 PH-24 T1 的“上游已实现”硬前置；T1 验收改为
   `python3 tools/spec.py g8 --root .` 不再输出六项 `skip`，`g8-version`
   仍由 T2 单独接通。

## 签字

- USER 2026-12-04（会话指令“我们现在解决这两个前置问题吧”）
