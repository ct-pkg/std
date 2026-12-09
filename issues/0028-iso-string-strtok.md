---
id: 0028
status: open
---

# Issue 0028：ISO C `string` 的 `strtok` / POSIX `strtok_r` 缺口

| 项 | 值 |
| --- | --- |
| 编号 | 0028 |
| 状态 | **open**（v0-PH-28 候选，未开卡） |
| 类型 | ISO C / POSIX 功能缺口 |
| 版本落点 | 待排期 |
| 提出日期 | 2026-12-09 |

## 1. 缺口

`std` 目前没有 `strtok` / `strtok_r`。`strtok` 使用静态状态，不适合 Ct 的显式契约；
`strtok_r` 是可重入 POSIX 版本，更适合作为首选接口。

## 2. 证据

```console
$ grep -RIn "strtok" std
```

无输出；`docs/iso-c-gap.md` 的 `string.h` 条目只说明已补 `strspn` 等，未覆盖 tokenization。

## 3. 验收

- 优先实现 `strtok_r`（显式保存游标），再评估 `strtok` 是否只做兼容包装；
- 空分隔符、连续分隔符、结尾 token、无 token 有夹具；
- 不引入全局静态游标到 Ct API。


## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0028 |
| 状态 | open |
| 写者角色 | DEV |
| 落点 | 待排期 |
