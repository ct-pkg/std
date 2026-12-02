---
id: 0009
status: fix_verified
---

# Issue 0009：ct 1.2.1 的 strict 边界与 `self` 返回使 0.20.x 不可用

| 项 | 值 |
| --- | --- |
| 编号 | 0009 |
| 状态 | **verified**（REV 复核通过，2026-11-29；`0.20.2`，fix 无 tag） |
| 类型 | 兼容性缺陷（编译器 1.2.1） |
| 版本落点 | `0.20.2`（PATCH，一次 fix） |
| 来源 | `ct/json` 提案 `docs/proposals/2026-11-29-std-arena-strict-boundary.md`（CF 渠道）+ 本仓独立复测 |
| 提出日期 | 2026-11-29 |

> **版本号说明（2026-12-02）。** ct 1.2.0 从未发布；本文所指的编译器树最终以 `v1.2.1` 发布。
> 下方原始输出里的 `ct v1.2.0` 是发布前的版本字符串，按证据原样保留；正文与命令解释一律按 1.2.1 记。

## 1. 现象

ct v1.2.1 默认 `--c-boundary=strict`，本包 0.20.1 在 25 个测试套件中 **22 个编译失败**，根因两类：

```text
std/arena/Arena.h.ct:27:1: error: a strict C boundary forbids '#include'; use .m.ct or <base>.shim.h
std/test/Test.h.ct:24:1:  error: a strict C boundary forbids '#include'; use .m.ct or <base>.shim.h
std/io/FileDesc.h.ct:169:16: error: return: expected 'struct std_io_FileDesc *', got 'struct std_io_FileDesc'
```

第二类与 C 边界无关：1.2.1 在返回位置把 `self` 判为值类型；`return self;` 三处（`FileDesc.h.ct:169/178/181`）全部报错。实测 `return (FileDesc *)self;` 可通过且生成 C 是空转换。

## 2. 复现

```text
$ ct --version
ct v1.2.0
$ bash tests/run.sh | tail -1
std: 3 passed, 22 failed
```

最小消费方（与提案一致）：

```text
import std::arena::Arena;
int main(void) { Arena a = {}; return 0; }
→ <store>/std/arena/Arena.h.ct:27:1: error: a strict C boundary forbids '#include'
```

红证基线：`v0.20.1` 的工作树；编译器 `ct v1.2.1`（当时开发树自报 `ct v1.2.0`，见版本号说明）；命令与原始输出如上。

## 3. 范围（三处，缺一仍挂）

| 文件 | 直接调用 | 归属问题 |
| --- | --- | --- |
| `std/test/Test.h.ct` | `fprintf`、`strcmp`、`#include <stdio.h>` / `<string.h>` | 边界 |
| `std/arena/Arena.h.ct` | `malloc`、`free`、`#include <stdlib.h>` | 边界 |
| `std/io/FileDesc.h.ct` | `return self;` ×3 | 1.2 返回类型判定 |

## 4. 修法（按本仓分层原则，不建任何 shim）

| 位置 | 改法 |
| --- | --- |
| `std/test/Test.h.ct` | 去掉 include；`fprintf` 改 `std::num` 的 `to_str` + `std::io` 的 `write` / `write_line`；`strcmp` 改 `CharStr.compare` |
| `std/arena/Arena.h.ct` | 去掉 include；`malloc` / `free` 改调同模块新单元 `std/arena/Raw.m.ct`（`#include <stdlib.h>` 写在该 `.m.ct` 前导） |
| `std/io/FileDesc.h.ct` | `return self;` → `return (FileDesc *)self;` |

硬约束：`.h.ct` 不直连 libc；**不得为 `.h.ct` 新建空 shim**；shim 只承载真实 C 声明。

不采用：`c-boundary = allow` / `--c-boundary=allow`。它只是把 strict 关掉，会让包在默认配置下继续不可用。

## 5. 验收

| # | 判据 | 命令 | 阈值 |
| --- | --- | --- | --- |
| 1 | 默认 strict 下全绿 | `bash tests/run.sh` | `25 passed, 0 failed` |
| 2 | 包清单 | `ct pkg check .` | `ok: 4 criteria` |
| 3 | 无新增 shim | `git diff --name-only` | 不含 `*.shim.h` |
| 4 | `.h.ct` 无 include | `grep -n "^#include" std/*/*.h.ct` | 0 命中 |
| 5 | 全门禁 | `bash tools/check.sh all` | 除 g9（规范仓迁移，另案）外全绿 |
| 6 | 消费者路径 | 隔离 `CT_HOME` 下 `ct get` + `ct build` 最小程序 | 退出 0 |

## 6. 发布与后续

- 落 `0.20.2`，发版说明写明「0.20.0 / 0.20.1 在 ct 1.2.1 上不可用」。
- 发版后同步 ct 侧 pin 表（当前 pin 只有 `0.20.0`）。
- 文档口径：`requires = ct >= 0.67.0` 保留，但 README 的「只承诺 0.67.0 验证」改为「0.67–1.1 已验证；1.2 由 0.20.2 起支持」。

## 7. 对提案的两处回正

| 提案原文 | 事实 |
| --- | --- |
| 「只有 `arena` 这一个 `.h.ct` 自有类型命中」 | 还有 `std/test/Test.h.ct`；JSON 不 import 它，所以未暴露 |
| 「不受影响：`str` / `io` / `num` / `math`」 | `io` 的 `FileDesc` 在 1.2.1 上有独立编译错误（`return self;`），与边界无关 |

## 8. 处置（DEV，2026-11-29）

按 §4 三处修复，未新建 shim：

- `std/test/Test.h.ct`：删除 `<stdio.h>` / `<string.h>`；`fprintf` 改为
  `std::io::Stdout` 的 `write` / `write_line`，整数用 `std::num` 的 `to_str`；
  字符串相等改为本单元逐字节比较。失败详情与汇总都写 stdout。
- `std/arena/Arena.h.ct`：删除 `<stdlib.h>`；新增 `std/arena/Raw.m.ct`
  承载唯一 include 与 `malloc` / `free`，Arena 改调 `std::arena::Raw`。
- `std/io/FileDesc.h.ct`：三处 `return self;` 改为 `return (FileDesc *)self;`。
- `tests/run.sh` 的负例改为从 stdout+stderr 合并统计 `FAIL:` 行，适配新的输出流。

验证：

```console
$ ct --version
ct v1.2.0
$ bash tests/run.sh | tail -1
std: 25 passed, 0 failed
$ ct pkg check .
ok: 4 criteria
$ grep -rn '^#include' std/*/*.h.ct | wc -l
0
```

版本落 `0.20.2`；fix 无 tag（V-7）。


## 9. 复核（REV，2026-11-29）

修复提交：`1b2e0cc`（`fix(std): 0009 support ct 1.2 strict C boundary`）。
版本 `0.20.2`，按 V-7 不建 `v0.20.2` tag。

| # | 命令 | 原始输出 | 退出码 |
| --- | --- | --- | --- |
| 1 | `ct --version` | `ct v1.2.0` | 0 |
| 2 | `bash tests/run.sh \| tail -1` | `std: 25 passed, 0 failed` | 0 |
| 3 | `ct pkg check .` | `ok: 4 criteria` | 0 |
| 4 | `grep -rn '^#include' std/*/*.h.ct \| wc -l` | `0` | 0 |
| 5 | `git show --name-status 1b2e0cc` | 不含 `*.shim.h` | 0 |
| 6 | 隔离 `CT_HOME` 下 `ct get file:///…` + `ct build main.ct` | `resolved ct/std 0.20.2`；`build_rc=0`；`run_rc=0`；`1 checks, 0 failures` | 0 |

本地门禁 `g1`–`g8` 全部通过；`g0` / `g9` 因规范来源
`/Users/samxx/trae-ws/.ai-engineering/bin/sync-agents.sh` 不存在而无法运行，
属环境缺失，不是本次代码改动引入。复核未改版本、未移动 tag。

## 10. 消费方复现（2026-11-30，来源 JSON-21）

JSON 侧立案 `JSON-21`：“`std::arena` 在 strict 下不可 import，`std/arena/Arena.h.ct:27`
的 `#include` 被拒”。评估结论：**报告属实，但只对已发布 tag `v0.20.0`；根因与本条相同，
不是新缺陷。**

复现（同一最小消费者，`import std::arena::Arena;`，默认 strict）：

```console
$ git archive v0.20.0 | tar -x -C /tmp/std-200
$ ct build -I /tmp/std-200 main.ct -o h0
/tmp/std-200/std/arena/Arena.h.ct:27:1: error: a strict C boundary forbids '#include'; use .m.ct or <base>.shim.h

$ ct build -I <本仓 HEAD> main.ct -o h1 && ./h1
$ echo $?
0
```

- `v0.20.0` 的 `Arena.h.ct:27` 就是 `#include <stdlib.h>`；HEAD 的 0 处 `.h.ct` include。
- 修复随 `0.20.2` 落地（`1b2e0cc`），但 `0.20.2` 按 V-7 无 tag，索引只收录最新 tag，
  消费方默认取不到；可获取的修复点是 `0.21.0`（`v0-PH-21`）。
- `0.21.0` 同时要求 `ct >= 1.2.1`；`v1.2.1` 已发布，因此消费方的实际升级条件只剩 std 0.21.0 发布。
  `--c-boundary=allow` 只是把 guard 关掉，不是修法（§4 已列不采用）。
- `std::arena` 在 0.21.0 仍是**公开**模块（不在 `mmap` / `poll` / `posix` / `thread` 的内部清单）。

## 11. 版本号更正（2026-12-02）

所有者确认：ct 1.2.0 从未发布，首个带内建层 `lib/core/CharStr.m.ct` 的正式发行是 `v1.2.1`。
本条正文、标题与后续消费方结论已按 1.2.1 记；§2、§8、§9 的原始输出保留 `ct v1.2.0`（发布前的
版本字符串），仅作历史证据，不代表存在 1.2.0 发行。

核对：

```console
$ ct --version
ct v1.2.1
$ git ls-remote --tags https://github.com/samxxu/ct-lang 'refs/tags/v1.2.*'
079b4f3aad58268a2975e16ab6e869a7e80cb5e5	refs/tags/v1.2.1
b80e966bc44627ec67b9627acdd1d71314dec91e	refs/tags/v1.2.1^{}
```

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0009 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | `0.20.2` |
