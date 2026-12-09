---
id: 0025
status: fix_verified
---

# Issue 0025：`wchar` 宽字符 I/O 缺口

| 项 | 值 |
| --- | --- |
| 编号 | 0025 |
| 状态 | **fix_verified**（v0-PH-28；2026-12-09） |
| 类型 | ISO C17 功能缺口 |
| 版本落点 | 待排期（候选 `0.28.0`） |
| 提出日期 | 2026-12-09 |

## 1. 缺口

`std/wchar` 目前只有长度、转换与分类，没有宽字符 I/O：

- `fwide` / `fgetwc` / `fputwc` / `ungetwc`
- `fgetws` / `fputws`
- 非变参的宽字符文件接口

`std/wchar/README.md` 明确说明不做 `wprintf` / `wscanf` 族（变参），但非变参 I/O 仍可覆盖。

## 2. 证据

```console
$ grep -n "fwide\|fgetwc\|fputwc\|fgetws\|fputws" std/wchar/*
```

无输出。

## 3. 验收

- 至少实现 `fwide` / `fgetwc` / `fputwc` / `fgetws` / `fputws` 中的非变参集合；
- 宽字符编码/EOF/缓冲区不足有夹具；
- `tests/run.sh` 全绿；
- 明确变参 `wprintf` 族仍排除。


## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0025 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | 待排期 |

## 4. 复核（2026-12-09）

宽字符流 I/O 落在 `std::io::File`（FILE 句柄所在）：`fwide` / `fgetwc` / `fputwc` /
`fgetws` / `fputws`；`tests/io/wide.ct` 覆盖写入、方向、读取、EOF 与短缓冲。
`bash tests/run.sh` 24/24。
