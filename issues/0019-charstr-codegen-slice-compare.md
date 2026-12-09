---
id: 0019
status: fix_verified
---

# Issue 0019：ct 1.3.2 的 `CharStr` `slice`/`compare` codegen 与 core 声明不一致

| 项 | 值 |
| --- | --- |
| 编号 | 0019 |
| 状态 | **fix_verified**（ct v1.4.2；2026-12-09） |
| 类型 | 上游 codegen/API 不一致（core `CharStr`） |
| 版本落点 | 无（std 不改 core；std 已删除 `tests/str`） |
| 提出日期 | 2026-12-06 |
| 来源 | ct v1.3.2 复测 `tests/str/main.ct` |
| 关联 | issue 0017 §8；`tests/str`（已从 std 删除，归 ct-lang） |

## 1. 现象

`tests/str/main.ct` 调用的内置字符串方法 `slice` / `compare`，在 ct v1.3.2 生成的 C
里变成 `ct_str_slice` / `ct_str_compare`，但 core 实际声明的是
`ct_str_slice_copy` / `ct_str_compare_n`。编译器因此报 implicit declaration。

## 2. 复现

```text
$ ct --version
ct v1.3.2
$ ct build -I . tests/str/main.ct -o /tmp/std-str
tests/str/main.ct:34:51: error: call to undeclared function 'ct_str_slice'
  note: 'ct_str_slice_copy' declared here
tests/str/main.ct:46:51: error: call to undeclared function 'ct_str_compare'
  note: 'ct_str_compare_n' declared here
```

## 3. 影响

- `std/str` 已在 v0-PH-21 移除，`tests/str` 是 core `CharStr` 的遗留测试；
- std 已删除该目录，`tests/run.sh` 为 25/25，不受影响；
- 该缺陷属 ct-lang 的 core/codegen 对齐，std 不增加 `ct_str_*` shim。

## 4. 处置

- 报 ct-lang 修复 `slice` / `compare` 的生成名或补声明；
- 修复后由 ct-lang 恢复其 core 测试；std 不重新引入 `tests/str`；
- std 以 issue 0017 的 0.23.1 兼容面为准，不把 core 缺陷计入 std 发布阻塞。
- 交接材料：[P-002](../docs/proposals/P-002-charstr-codegen-symbols.md)（2026-12-06）。

## 5. 验收口径（2026-12-07）

- USER 选 A：不恢复 `tests/str`，core 测试归 ct-lang；
- ct-lang 修复发布后，std 只跑一个最小 `char *` 探针（`slice` 正/反/越界、`compare` 三态）；
- 探针通过即关闭 0019，不把 core 测试重新带回 std。

## 6. 关闭记录（2026-12-09）

ct v1.4.2 复测通过：

- `s.slice(1, 4, buf, 8)` 编译到 `ct_str_slice_copy`，返回 0；正向、反向、越界用例通过；
- `s.compare(...)` 编译到 `ct_str_compare_cstr`，三态结果正确；
- 最小 `char *` 探针编译无 implicit declaration，运行 `probe rc=0`；
- 按 2026-12-07 的验收口径，std 不恢复 `tests/str`，core 测试归 ct-lang。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0019 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | 外部（ct-lang） |


## 6. 复核（2026-12-09）

Ct v1.4.2 的 core 已把映射改为：

```text
slice   -> ct_str_slice_copy
compare -> ct_str_compare_cstr
```

最小探针（不依赖 std 的任何模块）：

```console
$ ct --version
ct v1.4.2
$ ct build -I . /tmp/issue19-probe.ct -o /tmp/issue19-probe
# 退出码 0
$ /tmp/issue19-probe
# 退出码 0
```

探针覆盖 `slice(1,2,...)` 与 `compare("abd") < 0`。std 不恢复 `tests/str`；core
测试仍归 ct-lang。按 §5 验收口径，0019 关闭。
