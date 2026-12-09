---
id: 0024
status: fix_verified
---

# Issue 0024：ISO C `math` 的 `erf` / `tgamma` / `nextafter` 缺口

| 项 | 值 |
| --- | --- |
| 编号 | 0024 |
| 状态 | **fix_verified**（v0-PH-27；2026-12-09） |
| 类型 | ISO C17 功能缺口 |
| 版本落点 | `0.27.0`（待 v0-PH-27 收口） |
| 提出日期 | 2026-12-09 |

## 1. 缺口

`std/math/Real.m.ct` 已覆盖 `remainder` / `fdim` / `fma` 等，但缺少：

- `erf` / `erfc`
- `tgamma` / `lgamma`
- `nextafter`

`std/math/README.md` 也明确列出这些未覆盖项。

## 2. 证据

```console
$ grep -n "erf\|erfc\|tgamma\|lgamma\|nextafter" std/math/Real.m.ct
```

无对应方法。

## 3. 验收

- `Float` / `Real` 两层都有 `float` / `double` 对应方法；
- 边界值（0、负值、溢出域）有夹具；
- `tests/run.sh` 全绿；
- 文档更新方法表与限制。


## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0024 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | 待排期 |


## 4. 复核（2026-12-09）

`Float` / `Real` 已加入 `erf` / `erfc` / `tgamma` / `lgamma` / `next_after`；
`tests/iso_c/math.ct` 覆盖零点、gamma 与 next_after 方向。`bash tests/run.sh` 24/24。
