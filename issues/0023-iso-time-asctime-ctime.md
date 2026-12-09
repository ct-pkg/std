---
id: 0023
status: fix_verified
---

# Issue 0023：ISO C `time` 的 `asctime` / `ctime` 缺口

| 项 | 值 |
| --- | --- |
| 编号 | 0023 |
| 状态 | **fix_verified**（v0-PH-27；2026-12-09） |
| 类型 | ISO C17 功能缺口 |
| 版本落点 | `0.27.0`（待 v0-PH-27 收口） |
| 提出日期 | 2026-12-09 |

## 1. 缺口

`std/time/Time.m.ct` 有 `format` / `now_timespec`，但没有 ISO C 的：

- `char *asctime(const struct tm *)`
- `char *ctime(const time_t *)`

`now_timespec` 也不是 ISO 的 `timespec_get` 命名（是否新增别名见 T2）。

## 2. 证据

```console
$ grep -n "asctime\|ctime\|timespec_get" std/time/Time.m.ct
```

无输出。

## 3. 验收

- Ct 暴露 `asctime` / `ctime` 的等价接口（写调用方缓冲，避免返回静态缓冲区）；
- 至少覆盖固定时间、空指针/失败路径；
- `tests/run.sh` 全绿；
- 文档标注线程安全/静态缓冲区差异。


## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0023 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | 待排期 |


## 4. 复核（2026-12-09）

已实现 `Time.asctime` / `Time.ctime`（写调用方缓冲，使用本地时间，保留结尾换行），
`tests/iso_c/time.ct` 覆盖固定时间、换行和短缓冲失败。`timespec_get` 仍以
`now_timespec` 提供（Ct 无 struct timespec 值类型），在文档中标注。`bash tests/run.sh` 24/24。
