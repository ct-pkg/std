applies-to: v0.22.1

# `std::atomic` 的 API/ABI 探针（`v0-PH-22` T1）

> **2026-12-07 状态**：`std::atomic` 已随 `v0-PH-25` 移到 `ct/concurrency`，本文保留为历史探针；
> std 不再交付该模块。

探针环境：`ct v1.2.1`、macOS arm64、`cc` 为 Apple clang、`-std=c11`。

## 1. 结论摘要

| 项 | 结论 |
| --- | --- |
| `atomic int` 作结构体字段 | 可用；生成的 C 是 `_Atomic(int) v;`，不依赖 `<stdatomic.h>` 的 typedef |
| 对齐与大小 | `_Atomic(int)` 与 `int` 同为 4 字节 / 4 对齐（本机实测） |
| 方法层实现 | `.h.ct` 的固有 `impl` 调用同名 `.shim.h` 里的 `static inline` 包装；包装内直接调 C11 `atomic_*_explicit` |
| 可见性 | 固有 `impl` 的方法必须写 `pub`，否则调用点报 `method is private to its unit` |
| `AtomicFlag` 的表示 | 用 `_Atomic(int)`（4 字节），不是 C 的 `atomic_flag`（1 字节） |
| C 标准基线 | `ct.pkg` 在 1.2.1 没有 C 标准键；C11 只能在构建命令上传 `--std=c11` |

## 2. 结构体字段与生成代码

探针声明：

```text
pub struct AtomicInt { atomic int v; };
```

生成的 `.ctbuild/AtomicInt.h` 里字段是：

```text
struct probe_atomic_AtomicInt {
    _Atomic(int) v;
};
```

`ct build --std=c11` 编译并运行通过（退出码 0）。`_Atomic(int)` 是 C11 关键字写法，不需要
`#include <stdatomic.h>` 就能出现在头文件里；`atomic_*` 函数只在 shim 里用到，所以 shim 引入
`<stdatomic.h>` 即可。

## 3. 对齐与 ABI

C 侧探针输出：

```text
sizeof_int=4 sizeof_atomic_int=4 align_int=4 align_atomic_int=4
sizeof_atomic_flag=1 align_atomic_flag=1
```

结论：

- `_Atomic(int)` 与 `int` 同宽同对齐，`AtomicInt` 可以按值嵌入其他结构体，不引入填充差异；
- C 的 `atomic_flag` 只有 1 字节，与 `_Atomic(int)` **不同宽**，因此 `AtomicFlag` 不能用
  `atomic_flag` 的 ABI，也不能把 `AtomicFlag *` 传给期望 `atomic_flag *` 的 C API；
- 本模块的类型是 Ct 自有类型，只承诺 Ct 侧方法，不与 C 的 `atomic_flag` 互换。

## 4. 方法生成

`.h.ct` 的固有实现直接调 shim：

```text
impl AtomicInt {
    pub int load() { return std_atomic_int_load(&self->v); }
}
```

shim 里是：

```text
static inline int std_atomic_int_load(_Atomic(int) *p)
{
    return atomic_load_explicit(p, memory_order_seq_cst);
}
```

首版所有操作固定 `memory_order_seq_cst`，不暴露 `memory_order` 参数。`compare_exchange`
用 `atomic_compare_exchange_strong_explicit`，返回 1 表示交换成功；失败时把实际值留给调用方
（首版接口只返回状态码，不做出参）。

## 5. C 标准基线的声明方式

`ct.pkg` 在 ct 1.2.1 上**没有**可用的 C 标准键。实测把 `cflags`、`c-std`、`std`、
`c-standard` 写进清单后，`ct build` 生成的 `cc` 行仍是 `-std=c99`，这些键被当作未知键跳过。

因此本包的 C11 基线用两处落地：

1. `ct.pkg` 顶部的注释写明「C11 基线，构建需 `--std=c11`」；
2. `tests/run.sh` 统一以 `--std=c11` 构建全部夹具，旧 19 个模块在 C11 下复跑。

消费方构建本包时同样需要传 `--std=c11`；这一点写进根 README 与 `std/atomic/README.md`。

## 6. 未采纳

| 项 | 原因 |
| --- | --- |
| 暴露 `memory_order` 参数 | 首版只承诺 seq_cst，避免把 C11 的六种序搬成公共表面 |
| 指针原子 / 128 位原子 | 需要额外探针与 API，超出本 phase 范围 |
| `fence` / 信号量 | 同上 |
| 与 C 的 `atomic_flag` 互换 | 宽度不同（§3），换过去会破坏布局假设 |
