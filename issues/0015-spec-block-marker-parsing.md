---
id: 0015
status: fixed
---

# Issue 0015：`spec.py` 把行内 `spec:end` 误当块尾，stamp 留下旧块残留

| 项 | 值 |
| --- | --- |
| 编号 | 0015 |
| 状态 | **fixed**（红绿见 §5） |
| 类型 | 工具缺陷（vendored 规范脚本的块解析） |
| 版本落点 | 无版本变更（工具修复，不抬版本、不打 tag） |
| 提出日期 | 2026-12-02 |
| 来源 | B1 迁移（issue 0012）后的复核 |
| 关联 | issue 0012、D-006、所有者 2026-12-02 对 vendored `spec.py` 判定逻辑偏离的批准 |

## 1. 现象

B1 迁移后 `stamp` 报成功、`verify` 报逐字一致，但 `AGENTS.md` 里同时存在：

- 一个 2.0 的受控块；
- 旧 1.17 块的大段残留（表格、L-2…L-7 段落）；
- **两个** `<!-- spec:end -->`：一个行内出现（旧正文引用）、一个独占行。

即门禁给的是假阳性：块体只覆盖到行内标记处，旧内容被当成「块外正文」保留了下来。

## 2. 根因

`spec.py` 用字符串首次出现定位块边界：

```text
text.index(BEGIN) ... text.index(END)
```

旧 1.17 块正文里有一句 `<!-- spec:end -->`：块头说明 + … 的引文，`text.index(END)`
命中这处行内标记，`stamp` 于是只替换到该行，后面的旧块内容全部留在文件里。

## 3. 期望

- `spec:begin` / `spec:end` 各**恰好出现一次**；
- `spec:end` 必须独占一行（`strip()` 后等于标记本身）；
- `spec:begin` 行必须以标记开头、以 `-->` 结尾；
- 顺序颠倒、缺失、多于一对都判红；
- `stamp`、`_stamp_check`、`verify`、`g0` 共用同一解析。

## 4. 处置

- `tools/spec.py` 新增 `_block_span(text)`，上述四处共用；`_g4_size` / `_declared_paths` /
  `_api_docs` 里残留的 `text.index()` 一并替换。
- `AGENTS.md` 删除旧块残留，只留 2.0 块，块外从 `### 0.1` 开始。
- `tools/tests/selftest.sh` 增加两条负例：行内 `spec:end`、第二个 `spec:end`。

这是对 vendored 判定逻辑的偏离：所有者 2026-12-02 已批准，主张方随后在本条补记录。

## 5. 红绿证据

负例原始输出（各自在临时副本造错后跑 `g0`）：

```text
FAIL verify: spec:end 必须独占一行
FAIL g0
  受控小节校验失败（见上）
rc=1
```

```text
FAIL verify: 受控小节标记必须恰好一对（begin 1 / end 2）
FAIL g0
  受控小节校验失败（见上）
rc=1
```

修复后：

```text
$ bash tools/tests/selftest.sh
selftest: 21 negative gates ok
$ python3 tools/spec.py selftest --root .
selftest(spec): 71 passed, 0 failed
$ bash tools/check.sh all
gates: 10 ok, 0 failed/blocked
```

## 6. 上游提案

规范仓 `spec.py` 的块边界同样按首次出现定位；建议改成按行匹配并校验「恰好一对」，
错误信息区分「行内标记」「多于一对」「顺序颠倒」。本条只改本仓 vendored 副本，
不写上游仓。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0015 |
| 状态 | fixed |
| 写者角色 | DEV |
| 落点 | `0.22.0` |
