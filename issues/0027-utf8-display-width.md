---
id: 0027
status: fix_verified
---

# Issue 0027：UTF-8 显示宽度（`count_columns`）缺口

| 项 | 值 |
| --- | --- |
| 编号 | 0027 |
| 状态 | **fix_verified**（v0-PH-28；2026-12-09） |
| 类型 | 设计增强 |
| 版本落点 | 待排期 |
| 提出日期 | 2026-12-09 |

## 1. 缺口

`std/utf8` 只做码点解码/编码/计数，没有终端列宽：

```text
count_columns()
```

全角、组合符、emoji 的列宽无法从 `count_codepoints()` 得到。

## 2. 证据

`std/utf8/Utf8Ops.m.ct` 只有 `decode` / `count_codepoints` / `encode`；`docs/backlog.md` 的「UTF-8 显示宽度」标未实现。

## 3. 验收

- 设计明确 Unicode 版本、East Asian Width、组合符/emoji 处理；
- 全角、组合符、emoji 各有用例；
- 不改变现有 `count_codepoints` 语义。


## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0027 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | 待排期 |

## 4. 复核（2026-12-09）

已实现 `Utf8Ops.count_columns`（East Asian Width 近似：组合符 0、CJK/全角/emoji 2、
其余 1）。`tests/utf8/main.ct` 覆盖 ASCII、CJK、组合符；非法 UTF-8 返回 -1。
`bash tests/run.sh` 24/24。
