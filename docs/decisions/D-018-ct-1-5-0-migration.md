---
target: v0-PH-29
signer: USER
date: 2026-12-09
---

applies-to: v0.29.0

# D-018：std 迁移到 Ct 1.5.0 与 shim 前缀收口

| 项 | 值 |
| --- | --- |
| id | D-018 |
| target | `v0-PH-29` |
| date | 2026-12-09 |
| anchor | `5e8c016` |
| status | accepted |
| trigger | 用户指令“全部迁移到 ct v1.5.0 吧。请安排 req 做下排期。” |
| judge | USER |
| signer | USER |
| seats | REQ / DEV |
| scope | `ct.pkg`、CI、30 个 `.shim.h` + 3 个 `.shim.c`、文档、`0.29.0` |

## 决定

1. 开 `v0-PH-29`，收口 `0.29.0`；不做 `0.28.1`。
2. shim 导出统一 `std_*` → `stdpkg_*`；只改 shim 自有标识符，保留 Ct 生成 tag 与 `ct_std_*`。
3. `requires` 从 `ct >= 1.4.2` 抬到 `ct >= 1.5.0`；CI 三个 host job 切到 `v1.5.0`。
4. 不保留 1.4.2 常驻 CI；`0.28.0` 是最后支持 1.4.2 的版本；T2 先在 1.4.2 CI 验证，T3 再切 1.5.0。
5. `c-boundary = allow` 保持已签字 deviation；不在本 phase 改 strict。
6. `c-boundary-macros` 是推荐非强制；std 现状已符合，只补文档引用。
7. 静态方法 `Type.name` → `Type::name` 无命中；不纳入本 phase。

## 签字

- USER 2026-12-09（会话指令“可以，那就开卡吧。”）
