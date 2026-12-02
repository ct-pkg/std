applies-to: v0.21.0

# `std::atomic` — C11 原子标量（`AtomicInt` / `AtomicFlag`）

在 C11 基线上提供两个最小原子类型。**首版只承诺 `memory_order_seq_cst`**，不暴露
`memory_order` 参数；不改现有 19 个模块的 API 与行为。

## 1. 定位与边界

- `AtomicInt`：`init` / `load` / `store` / `fetch_add` / `compare_exchange`。
- `AtomicFlag`：`test_and_set` / `clear`。
- 字段类型是 C11 `atomic int`，编译器生成 `_Atomic(int)`；操作全部转到 C11
  `atomic_*_explicit`，不手写锁。
- **不做**：指针原子、128 位原子、`fence`、信号量、C++ 风格的六种 `memory_order`。
- 本类型是 CT 自有类型，不与 C 的 `atomic_int` / `atomic_flag` 互换：`_Atomic(int)` 是
  4 字节 / 4 对齐，而 C 的 `atomic_flag` 是 1 字节。探针见
  [atomic ABI 记录](../../docs/design/atomic-abi-probe.md)。

## 2. 依赖与安装

入口：`import std::atomic::AtomicInt;` 与 `import std::atomic::AtomicFlag;`。
无第三方依赖；**构建必须带 `--std=c11`**（`ct.pkg` 在 ct 1.2.1 没有 C 标准键，
`cflags` / `c-std` / `std` 都会被忽略）。这是 `v0-PH-22` 的文档化 C11 合同（D-007）；
上游清单键缺口见 [issue 0014](../../issues/0014-ct-pkg-c11-key.md)。

## 3. 快速开始

```text
import std::atomic::AtomicInt;
import std::atomic::AtomicFlag;

int main(void)
{
    AtomicInt n;
    AtomicFlag gate;

    n.init(0);
    n.fetch_add(1);
    n.store(7);
    if (n.load() != 7) return 1;
    if (n.compare_exchange(7, 9) != 1) return 2;

    gate.clear();
    if (gate.test_and_set() != 0) return 3;
    if (gate.test_and_set() != 1) return 4;
    return 0;
}
```

## 4. API

### 4.1 `AtomicInt`

| 方法 | 签名 | 语义 |
| --- | --- | --- |
| `init` | `void init(int x)` | 初始化原子；首次使用前必须调用 |
| `load` | `int load()` | 读当前值，seq_cst |
| `store` | `void store(int x)` | 写值，seq_cst |
| `fetch_add` | `int fetch_add(int x)` | 加 `x`，返回加之前的值 |
| `compare_exchange` | `int compare_exchange(int expected, int desired)` | 强 CAS：旧值等于 `expected` 时换成 `desired`，返回 1；否则返回 0 |

### 4.2 `AtomicFlag`

| 方法 | 签名 | 语义 |
| --- | --- | --- |
| `clear` | `void clear()` | 置 0；也用作初始化 |
| `test_and_set` | `int test_and_set()` | 置 1 并返回旧值（0 表示此前是清的） |

### 4.3 失败与 NULL

所有方法容忍 `NULL` 接收者：`load` / `test_and_set` 返回 0，其余方法什么也不做。
首版没有错误码，也没有出参。

## 5. 教程

```text
import std::atomic::AtomicInt;
import std::test::Test;
import std::thread::Thread;

struct Ctx {
    AtomicInt *counter;
    int rounds;
};

void *bump(void *arg)
{
    struct Ctx *c = (struct Ctx *)arg;
    int i;

    for (i = 0; i < c->rounds; i++) c->counter->fetch_add(1);
    return 0;
}
```

两个线程各加 10000 次，`join` 之后 `load()` 一定是 `20000`——所有操作都是 seq_cst。
完整夹具见 `tests/atomic/main.ct`。

## 6. 限制

- 只有 `int` 一种标量宽度；没有 `long` / 指针 / 128 位原子。
- 只有 seq_cst；没有 acquire/release/relaxed 选择。
- `compare_exchange` 不返回观察到的值；需要时先 `load`，或后续版本再加出参。
- 局部 `AtomicInt` / `AtomicFlag` 不会自动清零：`AtomicInt` 先 `init`，`AtomicFlag` 先 `clear`。
- 头文件里出现的是 `_Atomic(int)`，消费方编译器必须支持 C11。
