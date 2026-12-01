applies-to: v0.21.0

# ct v1.2.1 适配方案（v0.21.0 / v0-PH-21）

| 项 | 值 |
| --- | --- |
| 触发 | 2026-12-02 所有者确认：ct v1.2.1 已发布，ct v1.2.0 从未发布 |
| 范围 | 依赖声明、构建说明、文档、CI pin、phase 卡片与 issue 记录 |
| 结论 | 全仓 `1.2.0` 引用改为 `1.2.1`；`1.2.0` 视为不存在 |
| 版本 | 不动 `0.21.0`，不升 PATCH；随 `v0-PH-21` 收口 |
| 状态 | 已提交并推送；收口后的状态见 §7 |

## 1. 背景与事实

- 本仓 `0.21.0` 依赖编译器内建层 `lib/core/CharStr.m.ct`（`char *` 方法、零 import）。
- 该内建层随 1.2 发行线提供，但 1.2.0 从未发布；首个正式 tag 是 `v1.2.1`。
- 本机 `ct --version` 返回 `ct v1.2.1`；远端 `ct-lang` 只有 `v1.2.1`，没有 `v1.2.0`。
- 当时 `0.21.0` 尚未发布（`v0-PH-21` 进行中），因此本次属于 phase 内的事实更正，
  不是已发布版本的缺陷修复。收口事实见 §7。

## 2. 处置原则

1. **不改版本号**：`v0-PH-21` 的 `version-minor` 仍是 21，收口版本仍是 `0.21.0`。
   若升 `0.21.1`，会与 phase 的 MINOR 对应关系和未发布状态冲突（V-1、V-3）。
2. **不新开 phase、不新开 issue**：改动是文档与包清单的版本前提更正，随
   [v0-PH-21 卡片](../phases/v0-PH-21/card.md) 收口；卡片新增一行「版本前提更正」记录依据。
3. **历史证据不改写**：issue 0009 的原始命令输出保留 `ct v1.2.0`（发布前版本字符串），
   另加版本号说明；正文与后续结论按 `1.2.1` 记。
4. **生成块不动**：`AGENTS.md` 的规范生成块与 `docs/spec/ai-coding-workflow.md` 未手改。

## 3. 变更清单

除本方案外，共修改 25 个文件。

| 类别 | 文件 | 改动 |
| --- | --- | --- |
| 包清单 | [ct.pkg](../../ct.pkg) | `requires = ct >= 1.2.1`；注释说明 1.2.0 未发布、在 1.2.1 上复测 |
| CI | [.github/workflows/test.yml](../../.github/workflows/test.yml) | `CT_REF` 由固定 sha 改为 `v1.2.1`；注释同步 |
| 主文档 | [README.md](../../README.md) | 安装清单、当前发布状态、下限说明、版本表、版本策略共 16 处 |
| 模块文档 | `std/{arena,env,errno,fs,io,locale,math,net,num,process,test,time,utf8,wchar}/README.md` | `requires` 下限与实测版本共 41 处 |
| 规划/需求 | [dependencies.md](dependencies.md)、[scope.md](../requirements/scope.md) | 依赖清单与约束改为 `>= 1.2.1` |
| 实例化 | [AGENTS.md](../../AGENTS.md) | 1.2 本机实测、1.3 包定义位置改为 1.2.1 |
| 变更记录 | [CHANGELOG.md](../../CHANGELOG.md) | 0.21.0 与 0.20.2 条目中的编译器版本改为 1.2.1 |
| phase 卡 | [v0-PH-21/card.md](../phases/v0-PH-21/card.md) | 目标、依赖、任务、退出判据、探针标题改为 1.2.1；新增版本前提更正行 |
| issue | [0004](../../issues/0004-str-unit-name-charstr.md)、[0010](../../issues/0010-charstr-print.md) | 状态更新中的迁移版本改为 1.2.1 |
| issue | [0009](../../issues/0009-ct-1-2-compat.md) | 标题、类型、正文与消费方结论改为 1.2.1；新增 §11 版本号更正；原始输出保留 |

## 4. 历史证据的处理

- issue 0009 §2、§8、§9 的 `ct v1.2.0` 是命令当时的真实输出，按证据原样保留。
- 在该条正文顶部与 §11 明确：1.2.0 从未发布，原始输出中的版本字符串属于发布前的开发树，
  最终以 `v1.2.1` 发行；不得据此认为存在 1.2.0 发行版。
- 这样既不篡改红证，也不会让读者把 1.2.0 当成可用依赖。

## 5. 验证结果

| 命令 | 结果 |
| --- | --- |
| `ct --version` | `ct v1.2.1` |
| `bash tests/run.sh` | `std: 25 passed, 0 failed` |
| `ct pkg check .` | `ok: 4 criteria` |
| `bash tools/check.sh all` | `gates: 7 ok, 3 failed/blocked`（与改动前基线一致） |

全门禁的 3 项失败均为既有环境/阶段状态，与本次改动无关：

- `g0` / `g9`：规范来源 `/Users/samxx/trae-ws/.ai-engineering/bin/sync-agents.sh` 不存在。
- `g8`：当时 `v0.21.0` 尚未收口打 tag（收口后已通过，见 §7）。

`g1`–`g7`（含新增 issue 记录与文档链接检查）全部通过。

## 6. 边界与后续

- 已提交并推送；收口后 `origin/main` 与本地一致（见 §7）。
- 未改 `docs/spec/ai-coding-workflow.md`、未手改 `AGENTS.md` 生成块。
- 后续收口 `v0-PH-21` 时，退出判据中的编译器下限按本方案为 `ct >= 1.2.1`，实测环境为
  `ct v1.2.1`；发布消费方条件只剩 `std 0.21.0` 发布（`v1.2.1` 已可得）。

## 7. 收口后更新（2026-12-02）

本节只记事实，不改写上文当时的口径。

- `v0-PH-21` 已收口于 `0.21.0`，annotated tag `v0.21.0` 已建；`g8` 通过。
- 收口后复跑 `tools/check.sh all` 发现测试夹具共享 `.ctbuild` 的假红，已按
  [issue 0011](../../issues/0011-test-harness-shared-ctbuild.md) 修复，版本 `0.21.1`（PATCH，无 tag）。
- 当前 `ct.pkg` 版本为 `0.21.1`；本地 `HEAD` 与 `origin/main` 一致（`85fff73`）。
- `g0` / `g9` 仍红：规范仓把 `bin/sync-agents.sh` 换成了 `spec.py`，本仓门禁接线未跟改；
  该迁移单列为 [issue 0012](../../issues/0012-spec-script-migration.md)，不在本方案内处理。
