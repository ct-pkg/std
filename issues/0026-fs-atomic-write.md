---
id: 0026
status: fix_verified
---

# Issue 0026：`write_file_atomic` 设计缺口

| 项 | 值 |
| --- | --- |
| 编号 | 0026 |
| 状态 | **fix_verified**（v0-PH-28；2026-12-09） |
| 类型 | 设计增强 |
| 版本落点 | 待排期 |
| 提出日期 | 2026-12-09 |

## 1. 缺口

`std/fs` 的 `write_file` 是直接覆盖；中途失败会留下半截文件。  
候选方案：同目录临时文件 + 写入 + `rename`，失败时保留旧文件或完整新文件。

## 2. 证据

`docs/backlog.md` 的「原子写」条目仍标未实现；`std/fs` 没有 `write_file_atomic`。

## 3. 验收

- 设计先定失败语义与临时文件命名；
- 成功后为完整新文件，失败保留旧文件；
- 有 fixture 断言两种路径。


## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0026 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | 待排期 |

## 4. 复核（2026-12-09）

已实现 `Fs.write_atomic`：同目录 `mkstemp` → 写入 → `fsync` → `rename`；
失败清理临时文件。`tests/fs/main.ct` 覆盖成功读取与缺失父目录。`bash tests/run.sh` 24/24。
