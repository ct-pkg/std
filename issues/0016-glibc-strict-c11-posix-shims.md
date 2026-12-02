---
id: 0016
status: fixed
---

# Issue 0016：glibc 严格 C11 下 POSIX shim 缺 `_DEFAULT_SOURCE` 与 `sys/types.h`

| 项 | 值 |
| --- | --- |
| 编号 | 0016 |
| 状态 | **fixed**（USER 批准方案①，2026-12-02） |
| 类型 | 构建兼容性缺陷（Linux/GCC，C11） |
| 版本落点 | `0.22.1`（PATCH；`v0.22.1` 为 V-7 破例 fix tag，见 AGENTS 0.3） |
| 来源 | CI `ubuntu/gcc` 红；本仓 macOS clang 绿 |
| 关联 | `6b40d04`、`c4dfd34`、`v0-PH-22` |
| 提出日期 | 2026-12-02 |

## 1. 现象

`-std=c11` 是严格 ANSI 模式，glibc 会隐藏 `setenv` / `unsetenv` / `fileno` /
`readlink` / `truncate` 等 POSIX 声明，并让 `mode_t` / `off_t` / `time_t` 在
`sys/stat.h` 之前不可见。macOS clang 默认暴露这些符号，所以本地测试保持绿色；
Linux/GCC 的 CI 失败。

## 2. 证据

同一缺陷的两段修复：

- `6b40d04 fix(ci): pass -D_DEFAULT_SOURCE when building the ct seed`
- `c4dfd34 fix(ci): compile the POSIX shims with -D_DEFAULT_SOURCE`

`c4dfd34` 的实际产品改动是 `std/fs/Fs.shim.h` 增加 `<sys/types.h>`，同时
`tests/run.sh` 和 README 补 `-D_DEFAULT_SOURCE`。这不是纯测试/门禁修复，故按
V-3 计一次 fix；issue 0008 的纯门禁先例不适用。

## 3. 处置

- `std/fs/Fs.shim.h`：`<sys/types.h>` 先于 `<sys/stat.h>`；
- `tests/run.sh`：构建带 `-D_DEFAULT_SOURCE`；
- `tools/bootstrap-ct.sh`：seed 构建带同一宏；
- README：消费方构建示例与 glibc 说明；
- 版本 `0.22.1`；CHANGELOG 记一次 fix。

## 4. 验收

```console
$ bash tests/run.sh
std: 26 passed, 0 failed
$ ct pkg check .
ok: 4 criteria
$ bash tools/check.sh g4
  ok    g4
```

CI `ubuntu/gcc` 已转绿；macOS clang 仍绿。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0016 |
| 状态 | fixed |
| 写者角色 | DEV |
| 落点 | `0.22.1` |
