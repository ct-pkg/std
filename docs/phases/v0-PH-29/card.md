applies-to: v0.29.0
phase-id: v0-PH-29
version-minor: 29

# v0-PH-29：ct 1.5.0 迁移与 C shim 前缀收口

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-29` |
| version-minor | 29 |
| 目标 | 下限与 CI 迁到 ct 1.5.0；shim 导出迁到 `stdpkg_*`；不改 Ct 公共 API；收口 `0.29.0` |
| 规范版本 | 2.0.0 |
| 依赖 | `v0-PH-28` 已收口（`0.28.0`）；`ct 1.5.0` |
| 状态 | **closed**（`v0.29.0` 已收口） |
| 开卡授权 | D-018 |
| 已知风险 | 生成 tag 误改；1.4.2 支持终止；CI bootstrap v1.5.0 |

## 授权

- 正式编号：`v0-PH-29`
- 收口版本：`0.29.0`
- 所有者授权：D-018（USER 2026-12-09）

## 范围

**做**：

- shim `std_*` → `stdpkg_*`，保留 Ct 生成 tag 与 `ct_std_*`；
- `requires = ct >= 1.5.0`；
- CI 三个 host job 切到 `v1.5.0`；
- 文档、D-015 后继注、`0.29.0` 收口。

**不做**：

- 静态方法 `Type.name` → `Type::name`（无命中）；
- `complex` / `uchar` / `threads`；
- `c-boundary = allow` 改 strict；
- `strtok` / `strtok_r`；
- shim 精简 / 宏策略重写；
- 1.4.2 双版本常驻支持。

## 任务清单

| 任务 | 交付物 | 验收命令 | 回滚方式 | effort | 提交 |
| --- | --- | --- | --- | --- | --- |
| T0 | D-018、本卡、ledger、roadmap、session-map | `g0` / `g1` / `g6` | revert 文档 | S | 文档 |
| T1 | `baseline.md`：ct 1.5.0、24/24、生成 tag 白名单、1.4.2 最后 CI | 文档入库；`std/` 无改动 | 删除证据 | S | 文档 |
| T2a | net / process / time / io / fs / locale shim 改名 | 1.4.2 CI 与 1.5.0 本机 24/24；生成 tag 保留 | `git revert` | M/L | refactor |
| T2b | 其余 shim 改名 + N-4 前缀负例检查 | 24/24；临时 `std_foo` 定义判红 | `git revert` | M | refactor/test |
| T3 | `requires >= 1.5.0`；三个 CI host job 1.5.0 | 三个 host job 全绿；`ct pkg check` | 回退包/CI | S | build/ci |
| T4 | README / dependencies / testing / D-015 后继注 | `g4` / `g0` | revert 文档 | S | docs |
| T5 | `0.29.0`、CHANGELOG、tag、index 元数据 | `gates 10/10`、CI 绿、tag 指向收口提交 | 未推送删 tag；已推送按 V-7 | S | release |

## 退出判据

1. shim 定义中不再有 `std_*` 导出名；`stdpkg_*` 覆盖全部原函数。
2. `std_io_File` / `std_io_FileDesc` / `std_fs_Dir` / `std_locale_LocaleHandle` / `std_time_Timer` 与 `ct_std_*` 未被误改。
3. `bash tests/run.sh` 24/24；`ct pkg check .` ok。
4. `requires = ct >= 1.5.0`；三个 CI host job 全绿。
5. `docs/planning/dependencies.md`、README、D-015 后继注与 1.5.0 一致。
6. `bash tools/check.sh all` 10/10；CI 绿；`v0.29.0` 指向收口提交。
7. 任务清单每项可独立验收。

## 依赖与边界

- T2 先在 1.4.2 CI 验证，T3 再切 1.5.0。
- shim 符号改名只针对 shim 自有标识符；Ct 生成 tag 和 `ct_std_*` 保留。
- 本 phase 不改 `allow`、不改宏层、不重开 strtok。
