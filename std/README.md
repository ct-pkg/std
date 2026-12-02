# `std/` — 命名空间根（导航）

这里是包的命名空间根（`-I` 指向本目录，由 `ct.lock` 自动补），`import std::<mod>::<Unit>` 的根。包级说明（定位、安装、
版本策略、跨模块用法）在[包根 README](../README.md)；本页只做索引，不再复制 API 表。

| 模块 | 入口 import | 文档 |
| --- | --- | --- |
| `std::io` | `std::io::Stdout` / `File` | [io/README.md](io/README.md) |
| `std::fs` | `std::fs::Fs` | [fs/README.md](fs/README.md) |
| `std::utf8` | `std::utf8::Utf8Ops` | [utf8/README.md](utf8/README.md) |
| `std::num` | `std::num::Num` | [num/README.md](num/README.md) |
| `std::math` | `std::math::Real`（`Float` / `Real`） | [math/README.md](math/README.md) |
| `std::search` | `std::search::Search` | [search/README.md](search/README.md) |
| `std::atomic` | `std::atomic::AtomicInt` / `AtomicFlag` | [atomic/README.md](atomic/README.md) |
| `std::arena` | `std::arena::Arena` | [arena/README.md](arena/README.md) |
| `std::test` | `std::test::Test` | [test/README.md](test/README.md) |
| `std::env` | `std::env::Env` | [env/README.md](env/README.md) |
| `std::process` | `std::process::Process` | [process/README.md](process/README.md) |
| `std::errno` | `std::errno::Errno` | [errno/README.md](errno/README.md) |
| `std::locale` | `std::locale::LocaleHandle` | [locale/README.md](locale/README.md) |
| `std::wchar` | `std::wchar::Wchar` | [wchar/README.md](wchar/README.md) |
| `std::time` | `std::time::Time` / `Timer` | [time/README.md](time/README.md) |
| `std::net` | `std::net::Socket`（`FileDesc` 别名） | [net/README.md](net/README.md) |
| `std::mmap` | `std::mmap::Mmap` | 内部模块，不承诺 API |
| `std::poll` | `std::poll::Poll` | 内部模块，不承诺 API |
| `std::posix` | `std::posix::Posix` | 内部模块，不承诺 API |
| `std::thread` | `std::thread::Thread` | 内部模块，不承诺 API |

二十个模块中，十六个有 README 与教程；`mmap` / `poll` / `posix` / `thread` 为**内部模块**：
随包交付、有夹具，但不承诺 API 稳定性，也不提供 README。package 内不再有独立的 `tutorial.md`。

容器不在本包：`core::Vec<T>` / `core::Map<K,V>` / `core::MapEntry<K,V>` 等属编译器内置层（`lib/core/`），
随编译器预解析、不需要 import；std 不重复定义这些类型，也不在 `core::Str` 上加方法层。

两条分工：

- **类型与所有权**：`core::String` / `core::Str` / `core::U16String` / `core::U16Str` 在内建层 `lib/core`；`std::utf8`
  只做 `char *` 的 UTF-8 解码/编码，不定义类型。
- **stdout**：普通打印用 `core::Str.println()`；`std::io::Stdout` 只用于流与文件句柄。
