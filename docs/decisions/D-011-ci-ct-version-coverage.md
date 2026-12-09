applies-to: v0.24.0

> 后续：ct 1.4.2 下限与 CI 矩阵由 D-015（2026-12-09）取代；本文件保留历史记录。

# D-011：CI 覆盖 ct 1.3.0 下限与 1.3.2 当前版

| 项 | 值 |
| --- | --- |
| id | D-011 |
| date | 2026-12-06 |
| anchor | `0ccba61` |
| status | accepted |
| trigger | 用户指令“一切以 core 为准”“按你的意见来吧，将所有的决定都入库” |
| judge | USER |
| signer | USER |
| seats | REQ / DEV |
| scope | `.github/workflows/test.yml`、`tools/gate_checks.py` 的 g8 簿记白名单、issue 0020 |
| target | `0.24.x` 基础设施，不新增包版本 |

## 决定

1. std 只承诺 `ct >= 1.3.0`，不做 1.2.x/1.3.0 双版本。
2. CI 的 `host` 矩阵保留 `v1.3.0` 作为最低支持版本（floor），并新增 `v1.3.2`
   作为当前发布版；`compiler-head` 继续跟踪 ct-lang main，三者合起来覆盖
   “下限 / 当前 / 未来”。
3. `g8` 的 tag 后滞后白名单加入 `tests/` 与 `.github/`：测试与 CI 配置不随包
   发布，改它们不会使已发布产物失效；`std/` 等发货代码仍不允许 tag 后改动。
4. `tests/str` 已从 std 删除，core `CharStr` 的 codegen 缺陷由 issue 0019
   跟踪；std 不重新引入 core 测试。
5. 本次 CI 改动不触发版本号或 tag；只有包代码变化才需要新的 PATCH/MINOR。

## 签字

- USER 2026-12-06（会话指令“按你的意见来吧……将所有的决定都入库”）
