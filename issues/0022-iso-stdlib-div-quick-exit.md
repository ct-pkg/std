---
id: 0022
status: fix_verified
---

# Issue 0022：ISO C `stdlib` 的 `div` 族与 `quick_exit` 缺口

| 项 | 值 |
| --- | --- |
| 编号 | 0022 |
| 状态 | **fix_verified**（v0-PH-27；2026-12-09） |
| 类型 | ISO C17 功能缺口 |
| 版本落点 | `0.27.0`（待 v0-PH-27 收口） |
| 提出日期 | 2026-12-09 |

## 1. 缺口

`std/num/Stdlib.m.ct` 目前只有：

```text
rand / srand / div_quot / div_rem / aligned_alloc
```

缺少 ISO C 的：

- `div_t div(int, int)`
- `ldiv_t ldiv(long, long)`
- `lldiv_t lldiv(long long, long long)`
- `void quick_exit(int)`
- `int at_quick_exit(void (*)(void))`

`div_quot` / `div_rem` 是自定义拆分，不是 ISO 的 `div_t` 结构。

## 2. 证据

```console
$ grep -n "div_quot\|div_rem\|quick_exit\|at_quick_exit" std/num/Stdlib.m.ct
```

只看到 `div_quot` / `div_rem`，没有 ISO 名称。

## 3. 验收

- Ct 暴露 `div` / `ldiv` / `lldiv`（可用 Ct 值类型承载商/余数）；
- `quick_exit` / `at_quick_exit` 有可运行夹具；
- `tests/run.sh` 24/24 或更高；
- 文档说明 `div_quot` / `div_rem` 与 ISO `div` 的关系。


## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0022 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | 待排期 |


## 4. 复核（2026-12-09）

已实现 `std/num/Div.h.ct` 的 `Div` / `LDiv` / `LLDiv` 与 `div` / `ldiv` / `lldiv`，
`Stdlib.quick_exit` / `at_quick_exit` 已接入 shim；`tests/iso_c/stdlib.ct` 覆盖商/余与
`at_quick_exit(NULL)` 错误路径。`bash tests/run.sh` 24/24。
