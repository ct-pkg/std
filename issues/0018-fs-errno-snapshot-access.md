---
id: 0018
status: fix_verified
---

# Issue 0018：`std::fs` 的 `is_readable` / `is_writable` 不刷新 errno 快照

| 项 | 值 |
| --- | --- |
| 编号 | 0018 |
| 状态 | **fix_verified**（0.23.1；2026-12-04） |
| 类型 | 行为一致性缺陷 |
| 版本落点 | `0.23.1`（待发布） |
| 来源 | [shim 必要性评审 §4 L1](../../docs/review/std-shim-necessity-review.md) |
| 关联 | `std/fs/Fs.shim.h`；`FsEnv.get_last_error()` |
| 提出日期 | 2026-12-04 |

## 1. 现象

`std_fs_is_readable` / `std_fs_is_writable` 直接返回 `access()` 的结果，没有调用
`std_fs_note`。同模块其他函数在失败时记录 `errno`、成功时记录 `0`，因此这两个调用后
`FsEnv.get_last_error()` 仍是上一次的值。

## 2. 证据

修复前（`baseline: 114815e`，ct v1.3.0）：

```text
missing readable: r=0 err=12345
tmp readable: r=1 err=12345
empty readable: r=0 err=12345 (EINVAL=22)
missing writable: r=0 err=12345
```

修复后：

```text
missing readable: r=0 err=2
tmp readable: r=1 err=0
empty readable: r=0 err=22 (EINVAL=22)
missing writable: r=0 err=2
```

## 3. 修复

两个函数改为与同模块一致的三段式：空路径记 `EINVAL`，`access()` 成功记 `0`，失败记
`errno`。只改 `std/fs/Fs.shim.h`，不动 API。

## 4. 验收

```text
$ cc -std=c11 -I . /tmp/l1test.c -o /tmp/l1test && /tmp/l1test
missing readable: r=0 err=2
tmp readable: r=1 err=0
empty readable: r=0 err=22 (EINVAL=22)
missing writable: r=0 err=2
```

`0.23.1` 发布前还需 `tests/run.sh` 全绿；当前受 issue 0017（ct 1.3.0 下 18/26）阻塞。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0018 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | `0.23.1`（待发布） |

## 5. 落库状态（2026-12-04）

修复已在本地分支 `fix/0018-fs-errno`（`8d79553`）完成并验证；未落 `main`。
原因：`v0.23.0` tag 之后出现 `std/` 代码改动会使 `g8` 判红，而 `0.23.1` 又受
issue 0017（ct 1.3.0 下 18/26）阻塞。待 0017 处置后随 `0.23.1` 一起落库；
排期见 [issue 0017 §7](0017-ct-1-2-6-generated-symbol-prefix.md#7-0231-修复排期2026-12-04)。


## 6. 复核（2026-12-04）

修复随 0.23.1 落库：`std/fs/Fs.shim.h` 的两个函数按空路径 / 成功 / 失败三段
`std_fs_note`。`bash tests/run.sh` 25/25（ct 1.3.0），`tests/fs` 通过；
`ct pkg check .` ok。
