applies-to: v0.25.0

# D-012：`v0-PH-25` 将 atomic 拆分到 ct/concurrency

| 项 | 值 |
| --- | --- |
| id | D-012 |
| date | 2026-12-06 |
| anchor | `373bacb` |
| status | accepted |
| trigger | 用户指令“那就开 phase 25 吧”；前序“将 atomic 先移入 concurrency” |
| judge | USER |
| signer | USER |
| seats | REQ / ARCH |
| scope | `v0-PH-25` 的编号、目标与边界 |
| target | `v0-PH-25` |

## 决定

1. 开 `v0-PH-25`，收口版本 `0.25.0`；删除 `std/atomic`，保留 `ct/concurrency`
   0.1.0 的 `concurrency::atomic`。
2. `ct/concurrency` 是独立包，不合并进 `ct/process`。`process` 负责子进程、exec、
   pipe、信号；`concurrency` 负责进程内原子与同步，两者的标准、平台和用户边界不同。
3. `std` 回到 C99/POSIX 基线；不把 C11 写成 std 的包级要求，也不让 concurrency
   反向依赖 std。
4. thread/mutex/condvar 不随本 phase 迁移，留给 concurrency 路线图 C1/C2。
5. `v0.24.0` 已发布 tag 不动；std 0.25.0 与 concurrency 0.1.0 各自独立收口。
6. `ct/concurrency` 与 std 都只通过 `ct-pkg-index` 暴露；`ct-lang` 不保存内置官方版本 pin，
   也不建立 `ct-lang → 包` 依赖。反向依赖由消费项目的 `ct.pkg` 按需声明（D-013）。

## 签字

- USER 2026-12-06（会话指令“那就开 phase 25 吧”）
