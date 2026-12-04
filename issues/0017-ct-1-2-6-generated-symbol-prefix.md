---
id: 0017
status: open
---

# Issue 0017：ct 1.2.6 生成工厂符号加 `ct_` 前缀，io/net shim 旧名构建失败

| 项 | 值 |
| --- | --- |
| 编号 | 0017 |
| 状态 | open |
| 类型 | 构建兼容性缺陷（ct 1.2.6） |
| 版本落点 | 待定（0.23.1 PATCH 或下一 MINOR） |
| 来源 | 本机 ct v1.2.6 复测；`ct build tests/io/main.ct`、`tests/net/tcp.ct` |
| 关联 | issue 0009（ct 1.2 strict 边界）、`ct.pkg` 的 `requires = ct >= 1.2.1` |
| 提出日期 | 2026-12-04 |

## 1. 现象

ct v1.2.6 下，`tests/io` 与 `tests/net` 无法构建。ct 生成的工厂符号带上了 `ct_` 前缀
（`ct_std_io_open_file`、`ct_std_io_open_as_file_desc`、`ct_std_io_adopt_file_desc`、
`ct_std_io_FileDesc_raw_file_desc`），而 shim 仍调用旧的无前缀名
（`std_io_open_file`、`std_io_open_as_file_desc`、`std_io_adopt_file_desc`、
`std_io_FileDesc_raw_file_desc`）。

ct 1.2.1 上这些夹具是绿的；问题只在较新的 1.2.6 上出现。

## 2. 证据

```console
$ ct --version
ct v1.2.6
$ git rev-parse --short HEAD
f3d9716
$ ct build -I . tests/io/main.ct -o /tmp/io
.ctbuild/Path.shim.h:29:12: error: call to undeclared function 'std_io_open_file'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
.ctbuild/Path.shim.h:29:12: error: incompatible integer to pointer conversion returning 'int' from a function with result type 'struct std_io_File *' [-Wint-conversion]
```

```console
$ ct build -I . tests/net/tcp.ct -o /tmp/net
.ctbuild/FileDescFactory.shim.h:29:12: error: call to undeclared function 'std_io_open_as_file_desc'; ISO C99 and later do not support implicit function declarations
.ctbuild/Net.shim.h:36:12: error: call to undeclared function 'std_io_adopt_file_desc'; ISO C99 and later do not support implicit function declarations
note: did you mean 'ct_std_io_open_as_file_desc'?
```

生成头里的实际声明：

```c
/* .ctbuild/File.h */
struct std_io_File * ct_std_io_open_file(const char *, const char *);
/* .ctbuild/FileDesc.h */
struct std_io_FileDesc * ct_std_io_open_as_file_desc(const char *, int);
int ct_std_io_FileDesc_raw_file_desc(struct std_io_FileDesc *);
```

## 3. 根因

ct 1.2.6 把生成的 C 符号从 `std_*` 改成 `ct_std_*`（`c-shim-contract` N-4 把 `std_*`
列为 Ct 保留面，shim 导出名不得占用）。本包的三处映射 shim 硬编码了旧生成名：

| 文件 | 旧调用 | ct 1.2.6 生成名 |
| --- | --- | --- |
| `std/io/Path.shim.h:29` | `std_io_open_file` | `ct_std_io_open_file` |
| `std/io/FileDescFactory.shim.h:29` | `std_io_open_as_file_desc` | `ct_std_io_open_as_file_desc` |
| `std/net/Net.shim.h:36,44` | `std_io_adopt_file_desc` | `ct_std_io_adopt_file_desc` |
| `std/net/Net.shim.c:110` | `std_io_FileDesc_raw_file_desc` | `ct_std_io_FileDesc_raw_file_desc` |

`requires = ct >= 1.2.1` 没有上限，也没有锁定该前缀变更所在的版本。

## 4. 候选处置

1. **改 shim 调 `ct_std_io_*`，并把 `requires` 下限提到引入该前缀的版本**。
   需要先确认是 1.2.x 的哪一版引入；会破坏 1.2.1–前一版。
2. **加兼容宏**：在受影响的 shim 里把旧名映射到新名，例如
   `#define std_io_open_file ct_std_io_open_file`。C 无法探测声明，需依赖 ct 提供的版本宏。
3. **向 ct-lang 反馈**：生成符号前缀变更属于破坏性变更，应提供兼容层或在版本说明中标注。
4. 不改 shim，改 `requires` 上限或 README 标注只支持旧版（不推荐）。

建议先做 4 的取证（确认引入版本），再在 1 与 2 之间选。

## 5. 验收

```console
$ ct build -I . tests/io/main.ct -o /tmp/io
$ ct build -I . tests/net/tcp.ct -o /tmp/net
$ bash tests/run.sh
std: 26 passed, 0 failed
```

## 6. 补充：全量测试影响面（2026-12-04）

在 ct v1.2.6、`HEAD=c52eb7d` 上执行 `bash tests/run.sh`：`std: 18 passed, 8 failed`。
失败模块：`all`、`fs`、`io`、`iso_c`、`locale`、`net`、`str`、`time`。

- `all` / `fs` / `io` / `iso_c` / `net` / `time`：生成工厂符号旧名未声明（如
  `std_fs_open_dir`、`std_time_make_timer`、`std_io_*`），与本 issue 的前缀变更同源。
- `str`：`tests/str/*.ct` 调用的 `ct_str_slice` / `ct_str_compare` 未声明；属 ct 1.2.6
  对外 `str` 接口变化，需单列核对。
- `locale`：链接失败，首个错误之外还需单独定位。

因此本 issue 的影响面不止 io/net；`requires = ct >= 1.2.1` 的下限/上限与兼容策略需一并定。
ct v1.2.1 下同一套测试为 26/26；ct v1.3.0 复测仍为 18/26，失败模块相同（2026-12-04）。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0017 |
| 状态 | open |
| 写者角色 | DEV |
| 落点 | 待定 |
