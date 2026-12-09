applies-to: v0.29.0

# v0-PH-29 T1 基线

| 项 | 值 |
| --- | --- |
| 日期 | 2026-12-09 |
| std 版本 | `0.28.0` |
| 本机 ct | `ct v1.5.0` |
| ct-lang tag | `v1.5.0` / `0198df0e9652d34329e9facac89b9c97c0534668` |
| 测试 | `bash tests/run.sh`：24 passed, 0 failed |
| 包检查 | `ct pkg check .`：ok: 4 criteria |
| 门禁 | `bash tools/check.sh all`：10 ok, 0 failed/blocked |
| 最后 1.4.2 CI | 0.28.0 发布 run 48267913038：ubuntu O0/O2、macOS O0 全绿 |

## 迁移规模

| 项 | 数量 |
| --- | --- |
| `.shim.h` | 30 |
| `.shim.c` | 3 |
| shim 内 `std_*` 引用 | 632 |
| Ct 内 `std_*` 引用 | 395 |
| shim 函数名（临时探针统计） | 376 |

## 必须保留的生成名

```text
std_io_File
std_io_FileDesc
std_fs_Dir
std_locale_LocaleHandle
std_time_Timer
ct_std_*
```

## 迁移原则

- 只改 shim 自有函数/变量/typedef；
- 不做全文件 `std_` 盲替换；
- 先 T2a（高风险模块）在 1.4.2 CI 验证，再 T2b；
- T3 才切 `requires = ct >= 1.5.0` 与 CI 1.5.0；
- `c-boundary = allow`、宏策略、strtok 不在本 phase。

## 证据命令

```text
ct --version
ct pkg check .
bash tests/run.sh
grep -RIn --include='*.shim.h' --include='*.shim.c' '\bstd_[a-zA-Z0-9_]*' std
```
