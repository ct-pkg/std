---
id: 0005
status: fix_verified
reviewed: 2026-11-29
---

# Issue 0005：内建 trait 显性化与内建层路径接应

| 项 | 值 |
| --- | --- |
| 编号 | 0005 |
| 状态 | **fix_verified**（2026-11-29：两个触发条件均已满足，§4 清单 9 行执行完毕） |
| 类型 | 跨仓接应（本仓只改文档，不复制声明、不留别名） |
| 提出日期 | 2026-11-21 |
| 复核日期 | 2026-11-29 |

## 1. 触发条件（均已满足）

| # | 条件 | 现状 |
| --- | --- | --- |
| ① | 内建 trait 声明收归内建层 | 已落地：`lib/core/Vec.h.ct` 的 `pub trait Drop` / `pub trait Handback`（LANG-23） |
| ② | 内建层目录改名 | 已落地：`lib/std`（历史）→ `lib/core`；环境变量 `CT_STD_DIR`（历史）→ `CT_CORE_DIR` |

## 2. 执行结果

| 检查 | 结果 |
| --- | --- |
| 把 `Drop` 写成「用户自定义 trait」的段落 | 0 处；README 术语表写「语言内建的析构钩子」 |
| `AutoDrop` / `Handback` 引用 | 0 / 0 |
| `trait Drop` 等声明复制 | 0 |
| 现状句里的旧路径 `lib/std`（历史）/ `CT_STD_DIR`（历史） | 0 处 |
| 9 行路径清单 | 8 处改为 `lib/core` / `CT_CORE_DIR`，2 处历史句保留并标注「（历史）」；见 [规划文档 §4.1](../planning/builtin-layer-boundary.md) |

## 3. 验收证据（2026-11-29）

```text
$ grep -rn "lib/std\|CT_STD_DIR" --include='*.md' . | grep -v CHANGELOG
（仅历史句，均带「（历史）」标注）

$ grep -rn "trait Drop" .
（无输出）
```

## 4. 不做

- 不复制 `Drop` / `AutoDrop` / `Handback` 声明；不为旧路径保留别名或兼容层。
- 不改 `arena` / `test` / `str` / `fs` / `utf8` 的功能。
- 不新增模块。

## 5. 关联

- 规划与清单：[builtin-layer-boundary.md](../planning/builtin-layer-boundary.md)
- 相邻改名：issue [0004](0004-str-unit-name-charstr.md)（`std::str::String` → `CharStr`）
- 编译器兼容缺陷：issue [0009](0009-ct-1-2-compat.md)

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0005 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | ct 内建层（`1.2.x`） |
