applies-to: v0.21.0

# Ct 1.2.1 语言特性复核（`v0-PH-21` T9）

所有者 2026-12-02 要求：对 ct 1.2.1 的语言特性逐项重新盘点，能用尽用；此前暂缓的
`ref` / `out`、`T[]` 与泛型、`own` 默认写法也要重新论证；确实不适用或与包边界冲突的，
逐条写清理由。本文是这次复核的记录；探针全部在 ct v1.2.1、macOS arm64 上实跑。

## 1. 结论摘要

| 特性 | 结论 | 落地位置 |
| --- | --- | --- |
| 函子签名糖 `(A, B) => R` | 采纳 | T5：`std::search` 比较器 |
| `own` | 部分采纳：仅语句式使用；捕获方法结果仍用 `defer` | T8 夹具与 README |
| `ref` / `out` | 不采纳（公共 API） | 见 §2.2 |
| `T[]` 切片 | 不采纳（公共 API） | 见 §2.3 |
| 泛型函数 / 泛型 struct | 不采纳（公共 API） | 见 §2.3 |
| `defer` / `errdefer` | `defer` 已在用；`errdefer` 不适用 | 见 §2.4 |
| `Result` / `?` / `return err:` | 不采纳 | 见 §2.4 |
| `String` / `Str` / U16 字符串 | 不采纳（内建层已拥有） | 见 §2.5 |
| `Box<T>` / `new` | 不采纳 | 见 §2.5 |
| ADT / `match` / 模式扩展 | 不采纳 | 见 §2.5 |
| `atomic T` / `ct_atomic_*` | 能力确认，但本 phase 不新增模块 | 见 §2.6 |
| `ct check --types` 跨单元 | 仍不可用 | 见 §2.7 |
| `print` / `println` | 已可用，无新增改造 | 见 §2.7 |
| 常量键折叠 / 接口值下标 / U16 | 本包无对应 API 形态 | 见 §2.5 |

## 2. 逐项论证

### 2.1 函子签名糖

`(const void *, const void *) => int` 可直接作为 `map trait` 方法参数，生成 C 仍是
`int (*)(const void *, const void *)`。已按 T5 落地，调用点不写强转。

证据：`bash tests/run.sh` 25/25；`tests/search/compile-fail/run.sh` 拒绝 2 参 `int` 比较器。

### 2.2 `ref` / `out`

**原生 Ct 函数可用。** 探针 `void get(out int x) { x = 7; }` + `get(n)`（调用点不写 `&`）：

```text
'cc' -std=c99 -I '.ctbuild' '.ctbuild/out_native.c' '-o' 'out_native.bin'
out_native rc=0
```

**`map trait` 仍不可用。** 同一写法放进 `.m.ct` 映射层，调用点生成 `demo_get((n))` 而不是
`demo_get(&n)`，C 编译报错：

```text
error: incompatible integer to pointer conversion passing 'int' to parameter of type 'int *'
    demo_get((n));
             ^~~
```

本包的标量出参只出现在 C 宿主映射模块（`map trait`），公共方法层没有可用的 `out`/`ref`
落点；为个别内部函数新增合成 API 没有收益。故公共 API 不采纳。

### 2.3 `T[]` 与泛型

**普通切片可用。** `int sum(int[] xs)` + `xs.len` + `xs[i]`：

```text
'cc' -std=c99 -I '.ctbuild' '.ctbuild/slice.c' '-o' 'slice.bin'
slice rc=0
```

**泛型函数 + `T[]` 在 1.2.1 上代码生成失败。** 探针 `static void reverse<T>(T[] xs)`
生成 C 后报：

```text
error: use of undeclared identifier 'T'
    int tmp = (*(T *)__ct_slice_at(&(xs), i, sizeof(T)));
```

**约束与边界。** 泛型实参不能进 `map trait`；`T[]` 只能出现在参数 / 局部 / 返回，不能进
字段、接口值、容器或泛型实参。`std::search` 若要改成切片 + 泛型，只能放弃 `qsort` /
`bsearch` 的 C ABI 与 `map trait`，另写一套 Ct 侧算法；这属于新 API 设计，不是本 phase 的
语法对齐。故不采纳。

### 2.4 `defer` / `errdefer` / `Result` / `?`

- `defer` 已是资源释放的既有写法，保留。
- `errdefer` 只在 `return err:` 错误出口触发；本包工厂以 `NULL` / `-1` 表示失败，没有
  `Result` 返回，故 `errdefer` 无可挂载的错误出口。
- `Result` / `?` 会把公共 API 从 C ABI 的错误码改成 Ct 专有返回类型，破坏 `.m.ct` 与
  C 消费者的契约；不采纳。

### 2.5 `String` / `Str` / `Box` / ADT / 字符串扩展

- `String` / `Str` / `U16String` / `U16Str` 由编译器内建层拥有；本包的公共 API 是
  `char *` + 调用方缓冲区，换成拥有型字符串会改变 ABI 与所有权边界。
- `Box<T>` / `new` 面向堆单对象；本包的资源句柄是 C 指针 + `use Drop` + 双工厂，改成
  `Box` 会丢失 C ABI，且 `Box` 跨单元仍有边界。
- ADT / `match` / 模式扩展、常量键折叠、接口值下标都要求本包新增用户 struct / trait 形态；
  当前公共面是 C 宿主映射与状态码，没有对应落点。
- `print` / `println` 已通过 `core::CharStr` 可用；本包文档已使用，不需要额外改造。

### 2.6 `atomic T`

探针 `atomic int x = 0; x = 1;`：

```text
'cc' -std=c11 -I '.ctbuild' '.ctbuild/atomic.c' '-o' 'atomic.bin'
atomic rc=0
```
这解除了 `docs/iso-c-gap.md` 中 `stdatomic.h` 的“Ct 无泛型原子类型”阻塞。

但新增 `std::atomic` 会把模块数从 19 推到 20，并需要独立的 API 设计、夹具与文档；它超出
`v0-PH-21`「删 `std::str` + 语法对齐」的范围。登记为 `v0-PH-22` 候选，本 phase 不实现。

### 2.7 `ct check --types` 与 `print` / `println`

`ct check --types` 仍不能解析跨单元 import：

```text
$ ct check --types tests/io/main.ct
ctc: cannot resolve import 'std/io/File'
io rc=1
$ ct check --types tests/search/main.ct
ctc: cannot resolve import 'std/search/Search'
search rc=1
```

整包验证继续用 `tests/run.sh`。`print` / `println` 已可用，无新增工作。

## 3. `own` 的专门结论

`own` 在 1.2.1 上仍只适用于**语句式**使用。探针（捕获方法结果）：

```text
{
    own File *owned = std::io::open_file("/tmp/ct12probe/owncap2.txt", "w");
    if (!owned) return 1;
    int w = owned->write("abc", 3);   /* 方法结果被局部捕获 */
}
```

生成的 C（`.ctbuild/own_capture2.c`）里，块尾只有空指针分支的释放，没有正常落出时的 Drop：

```text
26:        struct std_io_File * owned = std_io_open_file("...", "w");
28:            if (owned) { std_io_File_Drop_drop(owned); free(owned); owned = 0; }
31:        int w = std_io_File_write(owned, "abc", 3);
```

对照语句式夹具 `tests/io/own.ct`，块尾确实生成 Drop：

```text
43:        if (owned) { std_io_File_Drop_drop(owned); free(owned); owned = 0; }
```

捕获探针的进程退出码是 0（`own_capture2 rc=0`），但那是 stdio 在进程退出时冲刷的结果，
**不能**当作 Drop 已执行的证据——生成的 C 里没有对应的释放调用。这与
`docs/design/decision-resource-ownership.md` 的 F-5 一致。

因此本轮把 `own` 定为**语句式默认写法**：夹具与示例优先写 `own`，但一旦捕获方法返回值、
把句柄赋给别的变量或传给函数，必须退回 `defer { delete h; }`。

`Socket` 是 `FileDesc` 别名，`own Socket *` 不满足字面 struct 名检查；所有者 2026-12-02 裁定
写作 `own FileDesc *s = std::net::connect("host:port")`（或 `open_datagram` /
`accept_connection`），由 `tests/net/own.ct` 覆盖。
