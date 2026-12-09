---
target: v0-PH-27
signer: USER
date: 2026-12-09
---

applies-to: v0.27.0

# D-016：`v0-PH-27` 收口 ISO C17 剩余缺口并排期后续

| 项 | 值 |
| --- | --- |
| id | D-016 |
| date | 2026-12-09 |
| anchor | `bf1c041` |
| status | accepted |
| trigger | 用户指令“将所有任务都落库，然后做排期，如果需要开 phase 的话就开” |
| judge | USER |
| signer | USER |
| seats | REQ / ARCH |
| scope | issue 0022–0028、roadmap、pool、v0-PH-27 |
| target | `v0-PH-27` |

## 决定

1. 开 `v0-PH-27`，收口 `0.27.0`，补齐 ISO C17 中仍可执行的 stdlib / time / math 缺口。
2. `v0-PH-28` 候选只包含 wchar 宽字符 I/O（0025）与 `strtok`/`strtok_r`（0028），不提前开工。
3. `write_file_atomic`（0026）与 UTF-8 `count_columns`（0027）作为设计候选，不排 phase，待用户选择。
4. `complex` / `uchar` / `threads` 仍为 language-side / platform blocked，不列入 phase。
5. 本次只落库与排期；不改变版本号，不移动已发布 tag。

## 签字

- USER 2026-12-09（会话指令“将所有任务都落库，然后做排期”）
