applies-to: v0.22.1

# 语言仓模块清单（`v0-PH-22` T4）

用途：向语言仓回报本包最终交付的 20 个模块，只出内容、不写对方仓。
公开性按根 `README.md` 与 `std/README.md` 的模块表：`mmap` / `poll` / `posix` / `thread`
是内部模块（随包交付、有夹具，但不承诺 API 稳定性）；其余 15 个为公开模块。

| # | 模块 | 入口 import | 公开或内部 |
| --- | --- | --- | --- |
| 1 | `std::io` | `std::io::File`、`std::io::FileDesc`、`std::io::Path`、`std::io::Stdout` | 公开 |
| 2 | `std::fs` | `std::fs::Fs`、`std::fs::Dir`、`std::fs::DirFactory`、`std::fs::Stat` | 公开 |
| 3 | `std::utf8` | `std::utf8::Utf8Ops` | 公开 |
| 4 | `std::num` | `std::num::Num`、`std::num::Stdlib` | 公开 |
| 5 | `std::math` | `std::math::Real`、`std::math::Fenv` | 公开 |
| 6 | `std::search` | `std::search::Search` | 公开 |
| 7 | `std::arena` | `std::arena::Arena` | 公开 |
| 8 | `std::test` | `std::test::Test` | 公开 |
| 9 | `std::env` | `std::env::Env` | 公开 |
| 10 | `std::process` | `std::process::Process` | 公开 |
| 11 | `std::errno` | `std::errno::Errno` | 公开 |
| 12 | `std::locale` | `std::locale::LocaleFactory`、`std::locale::LocaleHandle` | 公开 |
| 13 | `std::wchar` | `std::wchar::Wchar` | 公开 |
| 14 | `std::time` | `std::time::Time`、`std::time::Timer`、`std::time::TimerFactory` | 公开 |
| 15 | `std::net` | `std::net::Net`、`std::net::Socket` | 公开 |
| 16 | `std::mmap` | `std::mmap::Mmap` | 内部 |
| 17 | `std::poll` | `std::poll::Poll` | 内部 |
| 18 | `std::posix` | `std::posix::Posix` | 内部 |
| 19 | `std::thread` | `std::thread::Thread` | 内部 |
| 20 | `std::atomic` | `std::atomic::AtomicInt`、`std::atomic::AtomicFlag` | 公开 |

## 说明

- 行数与仓库目录一致：`ls -d std/*/ | wc -l` = 20。
- `std::str` 已在 `v0-PH-21` 移除；`char *` 的方法由编译器内建层 `core::CharStr` 提供。
- `std::atomic` 在 `v0-PH-22` 新增，要求 C11 构建（`--std=c11`）。
- `std::net::Socket` 是 `pub type Socket = FileDesc`，入口单元仍是 `std/net/Socket.h.ct`。
- `std::test` 虽为公开模块，仅用于夹具与使用方自测，不是运行时依赖。
- 本清单不含编译器内建层（`core::Vec` / `core::Map` / `core::Str` / `core::CharStr` 等），
  它们不由本包交付。
