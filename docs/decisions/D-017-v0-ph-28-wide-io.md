---
target: v0-PH-28
signer: USER
date: 2026-12-09
---

applies-to: v0.28.0

# D-017：`v0-PH-28` 宽字符 I/O、原子写与 UTF-8 列宽

| 项 | 值 |
| --- | --- |
| id | D-017 |
| target | `v0-PH-28` |
| date | 2026-12-09 |
| anchor | `8d16d0d` |
| status | accepted |
| trigger | 用户指令“任务排期完成之后就直接开干吧，一个个去实现所有的未完成任务” |
| judge | USER |
| signer | USER |
| seats | REQ / DEV |
| scope | issue 0025 / 0026 / 0027、v0-PH-28 |
| target | `v0-PH-28` |

## 决定

1. 开 `v0-PH-28`，收口 `0.28.0`。
2. 宽字符 I/O 放在 `std::io::File`（FILE 句柄所在），不在 `std::wchar` 另造 FILE 类型。
3. `write_atomic` 与 `count_columns` 作为本 phase 任务实现。
4. `strtok` / `strtok_r` 不进入本 phase：`char *` 方法归 core，std 不新建 `std::str`。
5. `complex` / `uchar` / `threads` 继续 blocked。

## 签字

- USER 2026-12-09（会话指令“一个个去实现所有的未完成任务”）
