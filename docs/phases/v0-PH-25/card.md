applies-to: v0.25.0
phase-id: v0-PH-25
version-minor: 25

# v0-PH-25：把 atomic 拆分到 ct/concurrency

| 项 | 值 |
| --- | --- |
| 编号 | `v0-PH-25` |
| version-minor | 25 |
| 目标 | 将 `std::atomic` 从 `ct/std` 移出，落到同级 `ct/concurrency` 包；std 回到 C99/POSIX 基线，不再因单个 C11 单元承担包级 C11 要求 |
| 规范版本 | 2.0.0 |
| 依赖 | `v0-PH-24` 已收口（`0.24.0` / `v0.24.0`）；`ct/concurrency` 0.1.0 已建包并独立验证；std 分支 `split/atomic` 已移除旧单元 |
| 状态 | 已开卡（待实施） |
| 开卡授权 | D-012（USER 2026-12-06） |
| 已知风险 | std 删除 atomic 是 breaking；两包版本/tag 必须独立；C11 清单键仍是上游缺口，不能把 C11 写成 std 包级要求 |

## 授权

- 正式编号：`v0-PH-25`
- 收口版本：`0.25.0`（`MINOR = n = 25`，D-005 收敛后不再偏移）
- 所有者授权：D-012（USER 2026-12-06）
- 定稿方式：PN-13 三件原子（目录、卡头、账本行）；PN-15 授权来自 D-012

## 范围

**做**：

- 合并 `split/atomic`：删除 `std/atomic`、`tests/atomic`，`std` 模块数 20 → 19；
- 保留 `ct/concurrency` 0.1.0 的 `concurrency::atomic`，不让 std 依赖它；
- std 的测试、README、模块索引、版本记录同步到 19 模块；
- 发布 `ct/std` 0.25.0 与 `ct/concurrency` 0.1.0；
- 完成 ct-lang / ct-pkg-index 交接。

**不做**：

- 不把 `concurrency` 合并进 `ct/process`。
- 不让 CT-lang 依赖 `concurrency`；concurrency 是普通可选包，由消费方按需依赖。`process` 的子进程/exec/pipe 语义与
  `concurrency` 的原子/线程/同步语义不同；合并会混淆职责，并把 C11 带到 POSIX
  process 用户。
- 不把 thread/mutex/condvar 一起迁入；它们留给 concurrency 的 C1/C2 路线图。
- 不改 `std::atomic` 的 ABI；源文件原样迁入新包，只改 namespace/包身份。
- 不把 C11 写成 std 的包级标准。

## 交付物清单

- `std/atomic`、`tests/atomic` 删除（`split/atomic` 分支）
- `ct/concurrency` 0.1.0：`concurrency/atomic`、测试、README、roadmap
- std 的 `README.md` / `std/README.md` / `tests/run.sh` / `tools/sanitizer.sh`
- `CHANGELOG.md`、`docs/planning/roadmap.md`、版本状态文件
- 交接记录：两包 tag、commit、索引/pin 所需信息

## 任务清单

| 任务 | 交付物 | 验收命令 | 回滚方式 | effort | 提交 |
| --- | --- | --- | --- | --- | --- |
| T1 | 合并 `split/atomic`，std 删除 atomic 单元与夹具 | `bash tests/run.sh` -> 24/24；`ls std/atomic` 不存在 | 恢复分支 `split/atomic` 前提交 | M | 单提交 |
| T2 | std 文档与模块索引改为 19 模块，移除 atomic API 当前条目，保留 0.22 历史记录 | `grep -c '^| `std::' std/README.md` = 19；`bash tools/check.sh g1 g4` 绿 | 恢复 README / std README | S | 单提交 |
| T3 | std 0.25.0 版本、CHANGELOG、roadmap、版本文件 | `ct.pkg version = 0.25.0`；`spec.py g8` 无 skip；三份 version 文件一致 | 恢复 0.24.0 版本文件 | S | 单提交 |
| T4 | 发布 std 0.25.0 与 concurrency 0.1.0 | 两包各自 annotated tag 指向收口提交；CI/本地测试绿 | 删除未推送 tag；已推送按 PATCH 处理 | S | 单提交 |
| T5 | `ct-pkg-index` 登记 `concurrency` 0.1.0；std 0.25.0 仅按既有官方 pin 流程交接；**不要求 CT-lang 为 concurrency 改 pin，也不建立 CT-lang → concurrency 依赖** | 索引行含版本/tag/commit/源 sha256；`ct-lang` 无 concurrency 依赖改动 | 撤回索引登记 | S | 单提交 |

## 退出判据

1. `std/atomic` 与 `tests/atomic` 已删除；`std` 模块数为 19；`tests/run.sh` 24/24。
2. `concurrency::atomic` 在 `ct 1.3.0` 与 `ct 1.3.2` 均通过，且不依赖 `ct/std`。
3. std 不再有 C11 包级要求或 `std::atomic` 当前 API 条目；0.22.0 历史记录保留。
4. std 版本 `0.25.0`、concurrency 版本 `0.1.0`；两包版本文件/tag 各自一致。
5. `bash tools/check.sh all` 10/10；目标提交 CI 绿。
6. `ct/concurrency` 通过 `ct-pkg-index` 被发现，CT-lang 不新增 concurrency 内置 pin 或反向依赖。
7. 任务清单每项可独立验收。

## 依赖与边界

- 规范：2.0.0；phase 编号按 PN-1/PN-2。
- `ct/process` 不在本 phase 范围内；它是 POSIX 子进程执行包，不是并发/同步包。
- C11 清单键仍按 issue 0014 / P-001 跟踪；本 phase 不把 C11 变成 std 包级声明。
- 已发布 `v0.24.0` tag 不动；std 0.25.0 由其后的收口提交打 tag。
