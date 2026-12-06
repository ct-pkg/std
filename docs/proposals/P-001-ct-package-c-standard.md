applies-to: v0.24.0

# P-001：包清单需要可传递的 C 标准声明

| 项 | 值 |
| --- | --- |
| 提案编号 | P-001 |
| 提出日期 | 2026-12-05 |
| 提出方 | std 项目会话 |
| 目标项目 | Ct 工具链（ct-lang） |
| 关联本仓条目 | issue 0014 |
| 性质 | 跨项目提案；是否受理、编号与排期由目标项目决定 |

## 1. 现象

Ct 包可以包含 C11 代码，但包清单没有可用的 C 标准键。**在本次实测的 ct v1.3.0 构建路径**
生成的命令是 `-std=c99`；这不推断所有路径都固定为 c99（目标项目已说明存在自动升 c11 的路径）。
把下列键写进 `ct.pkg` 都不会改变本次观测到的生成命令：

```text
cflags
c-std
std
c-standard
```

结果是“包本身能构建，但消费方必须知道并手工追加 `--std=c11`”。这是包清单无法表达
构建前提的问题，不是某个包实现错误。

## 2. 最小复现命令与原始输出

环境：macOS arm64，`ct v1.3.0`，Apple clang。

在一个临时副本的 `ct.pkg` 末尾加入：

```text
c-std = c11
```

然后构建一个需要 C11 `_Atomic` 的包内夹具：

```text
$ ct build -I . tests/atomic/main.ct -o /tmp/ph22-c11-bin --cflags "-Wall -Wextra"
'cc' -std=c99 '-Wall' '-Wextra' -I './std/io' -I './std/num' -I './std/thread' \
  -I '.ctbuild' '.ctbuild/main.c' '.ctbuild/AtomicFlag.c' '.ctbuild/AtomicInt.c' \
  '.ctbuild/Test.c' '-o' '/tmp/ph22-c11-bin'
# 退出码 0；生成命令仍是 -std=c99，c-std 被忽略
```

用严格 C99 直接编译同一份生成物：

```text
$ clang -std=c99 -pedantic-errors -I .ctbuild \
    .ctbuild/main.c .ctbuild/AtomicInt.c .ctbuild/AtomicFlag.c .ctbuild/Test.c \
    -o /tmp/ph22-strict
.ctbuild/AtomicFlag.shim.h:15:42: error: '_Atomic' is a C11 extension [-Werror,-Wc11-extensions]
   15 | static inline void std_atomic_flag_clear(_Atomic(int) *p)
      |                                          ^
# 退出码 1
```

同一夹具加 `--std=c11` 可以通过：

```text
$ ct build -I . tests/atomic/main.ct -o /tmp/ph22-c11-bin --std=c11
# 退出码 0
```

`ct --version` 输出：

```text
ct v1.3.0
```

## 3. 期望行为

目标项目提供以下任一能力即可：

1. `ct.pkg` 接受 C 标准键（例如 `c-std = c11`），并传给生成的 `cc` 命令行；
2. `ct install` 打印的消费方构建命令包含包声明的标准；
3. 若暂不实现清单键，明确要求包在文档中声明，并由工具链给出可校验的警告或诊断。

期望的机械判据：在清单声明 C11 后，`ct build` 的输出中出现 `-std=c11`（或等价的
标准选择），不需要消费方手工追加。

## 4. 影响范围

- 使用 C11 及以上特性的包无法把构建前提交给 `ct install` / 消费方；
- 默认 `-std=c99` 下，宽松编译器可能静默接受扩展，严格编译器（`-pedantic-errors`、
  `-Werror=c11-extensions` 等）会硬失败；
- 消费方必须逐个记住包文档中的额外编译参数，`ct.lock` / 依赖解析无法表达这项要求；
- 不影响不使用 C11 特性的包。

## 5. 实测版本

| 项 | 值 |
| --- | --- |
| Ct | `v1.3.0`（另在 issue 0014 中记录过 `v1.2.1` 的同类结果） |
| 平台 | macOS arm64，Apple clang |
| 被测包 | std `0.24.0`，提交 `7aea0c7` |
| 夹具 | `tests/atomic/main.ct`，生成物含 `_Atomic(int)` |

## 6. 承诺对应

**无对应承诺条目。** 未在目标项目的公开规范中定位到“C 标准清单键”或“install 传播
C 标准”的已声明承诺；请目标项目维护者确认是否已有对应条款。本提案只陈述现象与期望，
不把提出方的期望写成目标项目的承诺。

## 7. 受理边界

- 是否受理、是否立案、使用什么编号、排入哪个阶段，全部由目标项目决定；
- 提出方不在此提案中预设优先级、编号或排期；
- 提出方不在目标仓创建 issue 或修改其台账；本文件仅作为交接材料。


## 8. 对目标项目受理回复的补充（2026-12-05）

目标项目已回复：受理为缺陷报告 + 设计输入，编号走 `PKG-*`；A 类检测修复可按 patch
（1.3.2），C 类清单/锁 schema 按 minor 排；不把 `c-std` 当唯一解，也不把“固定 c99”当事实。
以下逐条回答其补充问题。

### 8.1 C11 是否只出现在 shim

**不是。** C11 出现在两层：

| 层 | 位置 | 形态 |
| --- | --- | --- |
| 公开结构体 ABI | `std/atomic/AtomicInt.h.ct`、`AtomicFlag.h.ct` 的字段 | `atomic int v;`；Ct 生成 C 时落为 `_Atomic(int)` |
| C 操作 | `std/atomic/AtomicInt.shim.h`、`AtomicFlag.shim.h` | `_Atomic(int) *`、`<stdatomic.h>`、`atomic_*_explicit`、`memory_order_seq_cst` |

全仓扫描 C11 标记（`_Atomic` / `atomic_int` / `stdatomic` / `memory_order`）集中在
`std/atomic`；其他 19 个模块不依赖 C11。**仅给 shim 加 `#if` guard 不足以让 C99 编译通过**：
生成的公开头里仍有 `_Atomic(int)` 字段。

### 8.2 是否接受先加 `#if` guard 止血

分两种，不能混为一谈：

1. **接受：明确报错的 guard**。当 `__STDC_VERSION__ < 201112L` 时直接
   `#error "std::atomic requires C11; build with --std=c11"`，避免消费方看到
   隐式声明或 `_Atomic` 扩展告警。这是诊断止血，不改变 ABI。
2. **不接受：静默降级 guard**。在 C99 下把 `_Atomic(int)` 换成普通 `int` 或锁回退，
   会改变公开结构体的 ABI/语义，且不同编译器（GCC/Clang/MSVC）实现不一致；这应按
   一次设计变更处理，不能塞进 `#if` 分支。

如果目标项目希望 C99 也能构建，可行方向是把字段改为 `int`、操作走
`__atomic_*`（GCC/Clang）并增加平台分支；但这会改变 ABI 契约，需单独的设计记录与
minor 版本，不应作为本次止血。

### 8.3 依赖图冲突样例

单包声明 C11 时，全局 `-std` 还能工作；冲突来自**同一构建命令下的两个包**：

```text
root
├── pkg-a
│   └── depends ct/std@0.24.0   # std::atomic -> 需要 C11
└── pkg-b
    └── b.c                     # 硬性要求恰好 C99
```

`pkg-b` 的 C 文件：

```text
#if !defined(__STDC_VERSION__) || __STDC_VERSION__ != 199901L
#error "pkg-b requires exactly C99"
#endif
```

`pkg-a` 的夹具含 `_Atomic(int)`。若锁/构建只有一个全局标准：

- 选 `-std=c99`：`pkg-a` 报 `_Atomic is a C11 extension`；
- 选 `-std=c11`：`pkg-b` 触发上面的 `#error`；
- 选 `-std=gnu11` / `-std=c17`：`pkg-b` 仍触发 `#error`（它要求恰好 C99）。

这不是“某一个包写错”，而是**一个全局 `-std` 无法表达两个包的差异**。因此需要：

1. 包级/依赖级的标准声明（锁 schema 能承载）；
2. 或工具链定义“取最高标准”的合并规则，并明确告诉 `pkg-b` 这类包不能再要求恰好 C99；
3. 或在 `ct install` 打印的构建命令中至少给出可覆盖的 per-package 选项。

若目标项目决定“全局取最高标准”，则 `pkg-b` 的 `#error` 是其自身不兼容，不是工具链
冲突；但锁 schema 必须让这个规则可预期，而不是由包顺序决定。

### 8.4 目标标准集合

建议目标项目接受以下集合与语义：

| 值 | 语义 | std 的用法 |
| --- | --- | --- |
| `c11` | ISO C11 最低基线 | **std 的最低要求**；`_Atomic` / `<stdatomic.h>` |
| `gnu11` | C11 + GNU 扩展 | 可作为 `c11` 的超集接受；POSIX/GNU 代码需要扩展时使用 |
| `c17` | ISO C17（C11 + DR） | 等价于“不低于 C11”，应接受 |
| `c99` | ISO C99 | std::atomic 不接受；其他 19 个模块可以 |

优先级建议：**先修检测与 build 读取清单，再谈清单键**。具体：

1. patch（1.3.2）：`ct build` 能从清单读取并传递标准；至少能检测到
   `_Atomic` / `<stdatomic.h>` 并给出明确诊断，而不是静默 `-std=c99`；
2. minor（PKG-7 + 锁 schema）：多包/依赖图的标准合并与 per-package 覆盖；
3. 之后再决定 `c-std` 是否作为唯一清单键，或只是检测结果的显式覆盖。

### 8.5 对“固定 c99”表述的回正

原提案的“固定为 `-std=c99`”只描述本次 `ct v1.3.0` 实测路径；目标项目指出自动升 c11
已存在。本补充接受该更正，不再把“固定 c99”作为事实前提；问题改为：
**清单/install 是否能稳定表达并传递所需标准，以及消费方能否预期地覆盖它。**

### 8.6 提案方立场

- 接受 `PKG-*` 编号与“检测/读取优先、清单键随后”的顺序；
- 接受 A 类 patch、C 类 minor 的分级；
- 不要求为了本包在 REF-1 主线开岔；
- 若目标项目需要，std 可提供 `ct build` 的最小复现仓库与两包冲突 fixture，但不会在目标仓
  建 issue 或改其台账。
