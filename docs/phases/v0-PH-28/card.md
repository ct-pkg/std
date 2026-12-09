applies-to: v0.28.0
phase-id: v0-PH-28
version-minor: 28

# v0-PH-28：宽字符 I/O、原子写与 UTF-8 列宽

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-28` |
| version-minor | 28 |
| 目标 | 在 `std` 内补齐宽字符流 I/O、`write_file_atomic` 与 `count_columns`，收口 `0.28.0` |
| 规范版本 | 2.0.0 |
| 依赖 | `v0-PH-27` 已收口（`0.27.0`）；`ct >= 1.4.2` |
| 状态 | **closed**（`v0.28.0` 已收口） |
| 开卡授权 | D-017（USER 2026-12-09） |
| 已知风险 | 宽字符宽度仍是平台假设（`wchar_t == int`）；`count_columns` 是 East Asian Width 近似；`write_atomic` 需要同目录可写 |

## 授权

- 正式编号：`v0-PH-28`
- 收口版本：`0.28.0`
- 所有者授权：D-017（USER 2026-12-09）

## 范围

**做**：

- issue 0025：`File` 的宽字符流 I/O（`fwide` / `fgetwc` / `fputwc` / `fgetws` / `fputws`）；
- issue 0026：`Fs.write_atomic`（同目录临时文件 + `rename`）；
- issue 0027：`Utf8Ops.count_columns`；
- 文档与 `0.28.0` 收口。

**不做**：

- 不重开 `strtok` / `strtok_r`（issue 0028；core 拥有 `char *` 方法，std 无 `std::str`）；
- 不做变参 `wprintf` / `wscanf`；
- 不做完整 Unicode 字素簇/规范化，只做列宽近似；
- 不改 concurrency。

## 任务清单

| 任务 | 交付物 | 验收命令 | 回滚方式 | effort | 提交 |
| --- | --- | --- | --- | --- | --- |
| T1 | issue 0025：File 宽字符流 I/O | `bash tests/run.sh` 全绿；wide.ct 覆盖写入/读取/EOF/短缓冲 | 恢复 File.h.ct / shim / 夹具 | M | 单提交 |
| T2 | issue 0026：`Fs.write_atomic` | `bash tests/run.sh` 全绿；成功与缺失父目录夹具 | 恢复 Fs.m.ct / shim / 夹具 | M | 单提交 |
| T3 | issue 0027：`Utf8Ops.count_columns` | `bash tests/run.sh` 全绿；ASCII/CJK/组合符夹具 | 恢复 Utf8Ops | S | 单提交 |
| T4 | 文档、`0.28.0`、CHANGELOG、roadmap、tag | `gates 10/10`、CI 绿、tag 指向收口提交 | 删除未推送 tag；已推送按 PATCH 处理 | S | 单提交 |

## 退出判据

1. `File` 的宽字符方法有可运行夹具，且 `wchar_t == int` 假设有静态检查。
2. `Fs.write_atomic` 成功替换、失败保留旧文件/不产生半截文件。
3. `Utf8Ops.count_columns` 对 ASCII、CJK、组合符有夹具，非法 UTF-8 返回 -1。
4. `docs/iso-c-gap.md` 与实现一致。
5. `bash tools/check.sh all` 10/10；CI 在 Ct 1.4.2 上全绿。
6. `0.28.0`、annotated tag `v0.28.0` 指向收口提交。
7. 任务清单每项可独立验收。

## 依赖与边界

- `strtok` / `strtok_r` 仍归 core 的 `char *` 方法；std 不新建 `std::str` 模块。
- `complex` / `uchar` / `threads` 继续 blocked。
