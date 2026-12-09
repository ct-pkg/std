> 后继：下限与 CI 部分由 D-018（2026-12-09，Ct 1.5.0）取代；本文件保留历史记录。

---
applies-to: v0.26.1
---

# D-015：ct 1.4.2 下限与 CI 矩阵

| 项 | 值 |
| --- | --- |
| id | D-015 |
| date | 2026-12-09 |
| anchor | `be6e5b8` |
| status | accepted |
| trigger | 用户指令“更新到 1.4.2 吧。” |
| judge | USER |
| signer | USER |
| seats | REQ / DEV |
| scope | `ct.pkg`、`.github/workflows/test.yml`、当前版本/下限文档、issue 0019/0021 |
| target | `0.26.1` |

## 决定

1. std 的编译器下限从 `ct >= 1.3.0` 抬到 `ct >= 1.4.2`。
2. 依据：ct 1.4.2 提供 `Str.from_char_str` / `from_bytes`、`CharStr.to_str()`，
   并修复 `CharStr` 的 `slice` / `compare` codegen；issue 0019、0021 已用最小探针
   验证关闭。
3. CI 的 `host` 矩阵改为 `v1.4.2`（ubuntu/gcc 与 macos/clang）；`compiler-head`
   继续跟踪 ct-lang main，覆盖“当前 / 未来”。
4. 这是 PATCH `0.26.1`，不新增 API、不改变 std 模块面；`0.26.0` 的 `v0-PH-26`
   卡保持冻结，只追加版本与验证记录。
5. D-011 中“下限 1.3.0 / CI 覆盖 1.3.0 与 1.3.2”的矩阵由本决定取代；D-011 的
   历史内容不回写。

## 签字

- USER 2026-12-09（会话指令“更新到 1.4.2 吧。”）
