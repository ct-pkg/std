---
id: 0028
status: deferred
---

# Issue 0028：ISO C `string` 的 `strtok` / POSIX `strtok_r` 缺口

| 项 | 值 |
| --- | --- |
| 编号 | 0028 |
| 状态 | **deferred**（core 拥有 char * 方法；std 不新建 std::str） |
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


## 3. 处置（2026-12-09）

`strtok` / `strtok_r` 属于 `char *` 方法面，由 Ct core 的 `CharStr` 层拥有；
std 自 0.21.0 起没有 `std::str` 模块，不能为了 tokenization 重新引入。本 issue
转为 deferred，待 core 侧评估；std 不实现。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0028 |
| 状态 | deferred |
| 写者角色 | DEV |
| 落点 | 待排期 |

| blocked_on | core 的 CharStr / string 方法面 |
