applies-to: v0.26.0
phase-id: v0-PH-26
version-minor: 26

# v0-PH-26：stdio 收尾与 Ct 术语统一

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-26` |
| version-minor | 26 |
| 目标 | 补齐 `stdio.h` 最后两个真缺口 `fgets` / `fputs`；把 `temp_name` 改为 `mkstemp` 薄封装；统一当前文档的 `Ct` 术语；保持 19 模块、25/25 |
| 规范版本 | 2.0.0 |
| 依赖 | `v0-PH-25` 已收口（`0.25.0` / `v0.25.0`）；`ct >= 1.3.0`；issue 0019 / 0021 已由 ct v1.4.2 验证关闭；D-011 的 CI 当前覆盖 1.3.0 / 1.3.2 |
| 状态 | **closed**（`v0.26.0` 已收口） |
| 开卡授权 | D-014（USER 2026-12-09） |
| 已知风险 | `fgets` 与 `read_line` 语义不同；`temp_name` 仍有 `unlink` 后竞态；`mkstemp` 依赖 POSIX；术语清理不能改 `methodology/` 与 CHANGELOG 历史 |

## 授权

- 正式编号：`v0-PH-26`
- 收口版本：`0.26.0`（`MINOR = n = 26`，D-005 收敛后不再偏移）
- 所有者授权：D-014（USER 2026-12-09）
- 定稿方式：PN-13 三件原子（目录、卡头、账本行）；PN-15 授权来自 D-014
- 本卡开卡并排期；实施交执行方

## 范围

**做**：

- `std/io` 新增 `File.fgets`、`File.fputs`、`Stdout.fputs`；
- `temp_name` 改为 `mkstemp` 薄封装，保持“只返回名字、不留下文件”的语义；
- `putc` / `getc` 只在 README 标明等价于 `write_char` / `read_char`，不新增 API；
- `tests/io/main.ct` 增加 `fgets` / `fputs` / `temp_name` 用例；
- 修正 roadmap 的过期 `stdio.h` 缺口表、`std/io/README` API 表、`docs/iso-c-gap`；
- 模块 README 的「Ct」命名与剩余 33 处单独「CT」清理；
- `0.26.0` 版本、CHANGELOG、roadmap / 账本、annotated tag。

**不做**：

- 不新增第 20 个模块；不重建 `std::stdio`；
- 不改 core / ct-lang；不恢复 `tests/str`；
- 不实现 `stdlib.h` / `string.h` / `time.h` 的其余缺口；
- 不做 shim 精简（`.shim.c` 去留、`static inline` 化）——留给后续 phase；
- 不改 `read_line` 的现有语义；
- 不重写 `methodology/engineering.md` 与 `CHANGELOG.md` 历史条目。

## 交付物清单

- `std/io/File.h.ct`、`std/io/File.shim.h`
- `std/io/Stdout.m.ct`、`std/io/Stdout.shim.h`
- `tests/io/main.ct`
- `std/io/README.md`、`README.md`、`docs/planning/roadmap.md`、`docs/iso-c-gap.md`
- `std/*/README.md` 的 `Ct` 命名、当前文档的 33 处 `CT`
- `ct.pkg`、`CHANGELOG.md`、`docs/planning/phase-id-ledger.md`

## 任务清单

| 任务 | 交付物 | 验收命令 | 回滚方式 | effort | 提交 |
| --- | --- | --- | --- | --- | --- |
| T1 | `File.fgets(char *out, int cap)`：保留换行、最多 `cap-1` 字节、EOF/错误返回 `0`、`cap <= 1` 返回 `0` | `bash tests/run.sh` 25/25；新增用例覆盖换行、长行截断、EOF、`cap <= 1` | 撤回 `File.h.ct` / `File.shim.h` 对应 hunk | S | 单提交 |
| T2 | `File.fputs` 与 `Stdout.fputs`：不追加换行，成功非负、失败 `-1` | `bash tests/run.sh` 25/25；`grep -n "fputs" std/io/Stdout.m.ct std/io/File.h.ct` 各至少 1 处 | 撤回两个 `fputs` 入口 | S | 单提交 |
| T3 | `temp_name`：`mkstemp` → `close` → `unlink` → 写回路径；`$TMPDIR` 缺省 `/tmp` | 测试确认返回路径、调用后文件不存在、`cap` 不足返回 `-1` | 恢复旧 `temp_name` shim | S | 单提交 |
| T4 | `tests/io/main.ct` 增加 `fgets` / `fputs` / `temp_name` 用例 | `bash tests/run.sh` 25/25；`ct pkg check .` | 撤回测试用例 | M | 单提交 |
| T5 | 更新 `std/io/README` API 表、根 README、roadmap 的 `stdio` 缺口表、`iso-c-gap` | `bash tools/check.sh g4`；roadmap 不再把已实现项列为缺口 | 恢复文档 | S | 单提交 |
| T6 | 模块 README 的 `Ct` 命名 + 剩余 33 处单独 `CT` 清理 | `grep -rn "\bCT\b"` 仅剩允许的历史/上游对象；模块 README 无 `CT` | 恢复文档 | M | 单提交 |
| T7 | `0.26.0` 版本、CHANGELOG、roadmap/账本、annotated tag | `ct.pkg` 版本 0.26.0；版本落点一致；`bash tools/check.sh all` 10/10；`git tag -n v0.26.0` 指向收口提交 | 删除未推送 tag；已推送按 PATCH 处理 | S | 单提交 |

## 退出判据

1. `fgets` 的换行保留、`cap-1` 截断、EOF 返回 `0`、`cap <= 1` 返回 `0` 均有测试。
2. `File.fputs` / `Stdout.fputs` 不追加换行，成功非负、失败 `-1`。
3. `temp_name` 使用 `mkstemp` 薄封装，调用后不留下文件；README 标注竞态与 `open_temp_file` 优先。
4. `putc` / `getc` 在 README 有与 `read_char` / `write_char` 的等价说明，未新增 API。
5. `bash tests/run.sh` 25/25；`ct pkg check .` 通过。
6. `bash tools/check.sh all` 10/10；`spec.py selftest` 全绿。
7. `ct.pkg` / roadmap / CHANGELOG / 账本版本一致为 `0.26.0`；annotated tag `v0.26.0` 指向收口提交。
8. 目标提交 CI 在 ct `v1.3.0` 与 `v1.3.2` 上全绿。
9. 模块 README 与当前文档的 `CT` 清理完成；`methodology/` 与 CHANGELOG 历史未改。
10. 任务清单每项可独立验收。

## 收口勘误（2026-12-09）

本卡开卡时把测试基数写成 25/25；PH-25 拆分后实际基数是 **24/24**。本 phase
新增的是 `tests/io/main.ct` 内的用例，不新增夹具目录，实际验收也是 24/24。
任务清单与退出判据原文不改（冻结），以此勘误为准。

## 依赖与边界

- 规范：2.0.0；phase 编号按 PN-1 / PN-2。
- core `Str.from_char_str` / `CharStr.to_str()` 已随 ct v1.4.2 提供；issue 0021
  于 2026-12-09 关闭。本 phase 示例仍用 `ct_str_view(p, p.len())`，下次 PATCH
  再替换，避免把 `requires` 提前抬到 1.4.2。
- core `CharStr` 的 `slice` / `compare` codegen 已随 ct v1.4.2 修复；issue 0019
  于 2026-12-09 关闭，std 不恢复 `tests/str`。
- shim 精简不在本 phase；`c-boundary = allow` 的 deviation 继续有效。
