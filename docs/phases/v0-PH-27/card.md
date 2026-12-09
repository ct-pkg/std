applies-to: v0.27.0
phase-id: v0-PH-27
version-minor: 27

# v0-PH-27：ISO C17 剩余缺口（stdlib / time / math）

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-27` |
| version-minor | 27 |
| 目标 | 补齐 ISO C17 中仍可实现的 `stdlib` / `time` / `math` 缺口，更新缺口表，收口 `0.27.0` |
| 规范版本 | 2.0.0 |
| 依赖 | `v0-PH-26` 已收口（`0.26.0`），`0.26.1` 是 Ct 1.4.2 PATCH；`ct >= 1.4.2` |
| 状态 | **open**（2026-12-09 开卡；待实施） |
| 开卡授权 | D-016（USER 2026-12-09） |
| 已知风险 | `div_t` 等结构在 Ct 侧需要值类型设计；`asctime` / `ctime` 的静态缓冲区不可直接暴露；`erf` / `tgamma` 平台差异 |

## 授权

- 正式编号：`v0-PH-27`
- 收口版本：`0.27.0`（`MINOR = n = 27`，D-005 收敛后不再偏移）
- 所有者授权：D-016（USER 2026-12-09）
- 定稿方式：PN-13 三件原子（目录、卡头、账本行）；PN-15 授权来自 D-016

## 范围

**做**：

- issue 0022：`div` / `ldiv` / `lldiv`、`quick_exit` / `at_quick_exit`；
- issue 0023：`asctime` / `ctime`，并核对 `timespec_get` 命名；
- issue 0024：`erf` / `erfc` / `tgamma` / `lgamma` / `nextafter`；
- 更新 `docs/iso-c-gap.md` 的 stdlib / time / math 行；
- 版本 `0.27.0`、CHANGELOG、roadmap、tag。

**不做**：

- 不做 wchar 宽字符 I/O（issue 0025，候选 v0-PH-28）；
- 不做 `strtok` / `strtok_r`（issue 0028，候选 v0-PH-28）；
- 不做 `write_file_atomic` / `count_columns`（issue 0026/0027，设计候选）；
- 不触碰 `complex` / `uchar` / `threads` 的 language-blocked 项；
- 不重做 shim 精简或宏策略。

## 交付物清单

- `std/num/Stdlib.m.ct` / `Stdlib.shim.h`、`tests/iso_c/stdlib.ct`
- `std/time/Time.m.ct` / `Time.shim.c`、`tests/iso_c/time.ct`
- `std/math/Real.m.ct` / `Real.shim.h`、`tests/iso_c/math.ct`（若无则新建）
- `docs/iso-c-gap.md`、`CHANGELOG.md`、`docs/planning/roadmap.md`
- `ct.pkg`、版本状态文件、annotated tag

## 任务清单

| 任务 | 交付物 | 验收命令 | 回滚方式 | effort | 提交 |
| --- | --- | --- | --- | --- | --- |
| T1 | issue 0022：stdlib `div` 族 + `quick_exit` / `at_quick_exit` | `bash tests/run.sh` 全绿；stdlib 夹具覆盖商/余、回调、退出路径 | 恢复 Stdlib.m.ct / shim / 夹具 | M | 单提交 |
| T2 | issue 0023：`asctime` / `ctime`，核对 `timespec_get` | `bash tests/run.sh` 全绿；固定时间/缓冲区不足夹具 | 恢复 Time 实现 | M | 单提交 |
| T3 | issue 0024：math 五个函数 | `bash tests/run.sh` 全绿；`Float` / `Real` 各有夹具 | 恢复 Real.m.ct / shim | M | 单提交 |
| T4 | 更新 `docs/iso-c-gap.md`，去掉已实现项，标明剩余项 | `bash tools/check.sh g4`；文档与实现一致 | 恢复文档 | S | 单提交 |
| T5 | `0.27.0` 版本、CHANGELOG、roadmap、annotated tag | `ct.pkg` 0.27.0；版本落点一致；`gates 10/10`；tag 指向收口提交 | 删除未推送 tag；已推送按 PATCH 处理 | S | 单提交 |

## 退出判据

1. issue 0022 / 0023 / 0024 均有实现与夹具，`bash tests/run.sh` 全绿。
2. `div` / `ldiv` / `lldiv` 的 Ct 表面有明确类型与失败语义；`quick_exit` / `at_quick_exit` 行为有测试。
3. `asctime` / `ctime` 不向 Ct 暴露不安全的静态缓冲区；`timespec_get` 命名已核对。
4. `erf` / `erfc` / `tgamma` / `lgamma` / `nextafter` 的 `float` / `double` 两层齐全。
5. `docs/iso-c-gap.md` 与实现一致；不再把已实现项列为缺口。
6. `bash tools/check.sh all` 10/10；CI 在 Ct 1.4.2 上全绿。
7. 版本 `0.27.0`、annotated tag `v0.27.0` 指向收口提交。
8. 任务清单每项可独立验收。

## 依赖与边界

- 规范：2.0.0；phase 编号按 PN-1 / PN-2。
- wchar I/O、strtok、设计增强不进入本 phase，另行排期。
- `complex` / `uchar` / `threads` 仍为 language-side / platform blocked。
