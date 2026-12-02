## 0. 方法论（跨项目，必须遵守）

- 主规范（2.0.0）：`methodology/engineering.md`（工程份）与 `methodology/ai-engineering.md`（AI 份），随本仓逐字分发。
- 加载顺序：本节 > 两份正文 > 本节生成块 > 本项目其余章节；冲突取更严者。
- 本项目只能加严；放宽必须写 `deviation:` 并由用户签字（日期 + 理由）。
- 受控块由 `python3 tools/spec.py stamp --root .` 维护，不得手改块内任何字符；校验用 `python3 tools/spec.py g0|g9 --root .`。

| 字段 | 值 |
| --- | --- |
| 版本落点 | `v0.21.0` |
| 公共路径 | `std` |
| spec.py 路径 | `tools/spec.py` |
| 验收映射文件 | `docs/acceptance.md` |
| 测试自证文件 | `tools/tests/selftest.sh` |
| 问题目录 | `issues` |

<!-- spec:begin version=2.0.0 sha256=9ed880f9cbaaf796 -->
| 字段 | 值 |
| --- | --- |
| 采用版本 | `2.0.0` |
| 工程份指纹 | `sha256:9ed880f9cbaaf7964e5a4e95e01d9b66d9f72fd20b0d8c107da7e2eac86259d1` |
| AI 份指纹 | `sha256:220081c8a48c2e02a971a65e76fb8f8ddd8b0cc6a0e5d8dc2af21509b1b6ed5e` |
| 工程份路径 | `methodology/engineering.md` |
| AI 份路径 | `methodology/ai-engineering.md` |
| 项目专属要求 | `（无）` |
| 验收映射文件 | `docs/acceptance.md` |
| 测试自证文件 | `tools/tests/selftest.sh` |
| 问题目录 | `issues` |
| 公共路径 | `std` |
| spec.py 路径 | `tools/spec.py` |
<!-- spec:end -->`：块头说明 + 章节索引 + 必做判据摘录（§5.4、§6.4、§6.6、§6.7、§6.7.1、§8.3、§9.8、§9.10、§11.5 L-1…L-7）。**不再放全文** | 见 G0 的 `g0-block`，本节不重述 |
| ② | 全文副本 | `docs/spec/ai-coding-workflow.md`，与主规范逐字相同，不带块标记 | sha256 等于块头 `sha256`（`g0-block` 第③项） |
| ③ | 实例化节 | 1.1 骨架的 0.1 表，8 行非空（含 `版本落点`） | 见 G0 的 `g0-landing` |
| ④ | 话术路由 | 1.1 骨架的 0.2 表，每行三段：触发话术 / 动作 / 产物 | 见 G0 的 `g0-landing` |
| ⑤ | 偏离登记位 | 0.3 节存在；无偏离写"无"；有偏离逐条带 `deviation:` 与用户签字 | 见 G0 的 `g0-landing` |

**块内同名小节一律不算。** `g0-landing` 只扫描 `spec:begin` 之前与 `spec:end` 之后的内容；块内出现的 `0.1 / 0.2 / 0.3` 是 1.1 模板副本，带 `<...>` 占位，忽略。判失败只有两种：块外找不到实参节，或块外出现第二套同名节（`spec:end` 之后再有 `### 0.1`）。不重排小节号：模板与实参保持同名，靠判据侧区分，理由见 1.1 的注。

**L-2 的边界（代价）。** 块内不再有全文，块里没写的细节必须去读 `docs/spec/ai-coding-workflow.md` 或主规范。**"块里没有"不等于"没规定"**：块只保证"每轮必做"在眼前，不保证覆盖全书；块与正文冲突时以主规范正文为准。索引表每版至少核对一次，漏掉的章节等于不可发现（`g0-block` 只校块体逐字，不校索引完整性）。

**L-3 未落库的后果。** 该项目视为**未纳管**：G0 失败，不得开新 phase（G1 对新开卡拦）；已开的 phase 允许收口，但收口后不得再开新的。判据：`g0` 退出码非 0 或 G1 看到无有效块。

**L-4 谁、何时、怎么查。**

| 角色 | 时点 | 产物 | 判据 |
| --- | --- | --- | --- |
| 主规范侧 REQ | 每次 bump 后、主规范提交前 | 版本发布 + 本节清单 | 只在本仓内核算并登记清单；不读其他项目工作树、不跑 `--write` / `--check`（9.8 DB-1、DB-3），清单四列以项目侧回报为准 |
| 项目侧 REQ | 纳入时、每次会话启动（S3）、主规范 bump 后 | `AGENTS.md` + `docs/spec/` | 从 `<规范来源>` 只读调用 `bin/sync-agents.sh --write AGENTS.md` 后提交；`g0-block`（三项）+ `g0-landing` 通过；把块头 version/sha 与提交 sha 回报给主规范侧 |
| 项目侧 DEV | 收到新版本时 | 只含 `AGENTS.md` 与 `docs/spec/ai-coding-workflow.md` 的提交 | 提交路径集合 = `{AGENTS.md, docs/spec/ai-coding-workflow.md}`；`g0` 绿 |

**L-5 生成与校验工具。** **规范来源**指 9.8 白名单的只读项 `/Users/samxx/trae-ws/.ai-engineering`；下文写作 `<规范来源>`。脚本在 `bin/sync-agents.sh`，三种模式，幂等，只改标记之间的部分：

```
bash <规范来源>/bin/sync-agents.sh --check  <AGENTS.md>...   # 校验块头、块体与 docs/spec 全文副本；不一致退出码 1
bash <规范来源>/bin/sync-agents.sh --write  <AGENTS.md>...   # 刷新块 + 写全文副本；块外一字不动；缺块则报错
bash <规范来源>/bin/sync-agents.sh --print                    # 只打印应有的块（索引 + 判据摘录），便于人工 diff
AI_ENGINEERING_SPEC=<主规范路径> ...                          # 覆盖默认主规范位置（默认取脚本上级目录的 methodology/）
```

一律用 `bash` 前缀调用：脚本默认以它自己所在的目录取主规范，从规范来源执行时读到的就是同一份正文；可执行位由规范仓库自己的会话设置，项目侧不改它（改它就是写只读项）。脚本对规范来源只读；`--write` 只改目标文件的标记区间，并写 `<AGENTS.md 所在目录>/docs/spec/ai-coding-workflow.md`，写入全部落在本项目（9.8 DB-1 ①）；`--check` 不做任何写入。

手改块内即漂移：`--check` 用逐字 `diff` 抓，不依赖行号或摘要近似；副本用 sha256 抓，不比对行号。

**L-6 发布流程多出的一步。**

| 步 | 动作 | 判据 |
| --- | --- | --- |
| 1 | 改主规范，bump `spec-version` | 头部版本已改 |
| 2 | `shasum -a 256` 取实算摘要 | 摘要为 64 位小写十六进制 |
| 3 | 各项目侧会话从 `<规范来源>` 只读调用 `sync-agents.sh --write`（主规范侧不代跑） | 每个目标块头等于新版本与新摘要；`docs/spec` 副本已生成（以项目侧回报为准） |
| 4 | 各项目侧会话从 `<规范来源>` 只读调用 `sync-agents.sh --check`（主规范侧不代跑） | 全部退出码 0（块逐字 + 副本 sha 都对；以项目侧回报为准） |
| 5 | 各项目单独提交 `AGENTS.md` 与 `docs/spec/ai-coding-workflow.md`；主规范提交 | 提交路径集合符合 L-4 |

第 4 步任一项目未回报通过，该项在清单里记 `pending（未落库）`：主规范版本不回退，也不由主规范侧代跑补绿（9.8）。项目侧会话接入时补齐，补齐后改 `active`。清单里允许长时间挂着 `pending`——那是该项目的欠账，不是主规范可以越界代还的。

**L-7 纳管项目清单（可枚举，唯一一份）。** 新项目纳入时加行；退役标 `retired` 并保留行，不删。`.ai-engineering` 自身是规范仓库，**不是**项目，不进表。


> L-7 的纳管清单表见主规范 §11.5（可枚举、唯一一份），块内不重复。
<!-- spec:end -->

### 0.1 本项目实例化

| 项 | 值 |
| --- | --- |
| 对话清单 | 常驻：`lead`（EDITOR/协调）、`verify`（VERIFY）、`review`（REVIEW）；phase 对话：`v0-PH-<n>-dev` / `-verify` / `-review` |
| 任务-对话映射 | `docs/session-map.md` |
| 门禁入口 | `bash tools/check.sh all`（g0–g9；PH-8 逐项实现） |
| 文档 snippet | `docs/snippets/`（PH-8 T4 起使用） |
| Issue 台账 | `issues/<id>.md`；存量 4 份按 D-001 豁免 front-matter，新 issue 按 5.4 |
| 决策记录 | `docs/decisions/D-001-spec-adoption-legacy-exemption.md`、`D-002-scope-iso-c-posix.md`、`D-003-charstr-phase-16.md`、`D-004-019-identity-release-exception.md`、`D-005-phase-version-convergence.md`、`docs/design/decision-resource-ownership.md` |
| 版本落点说明 | `ct.pkg` 的 `version =`；`README.md` 的 `ct.pkg` 代码块、当前发布状态、版本表；`docs/planning/roadmap.md` 的「当前版本」 |
| 偏离项 | 见 0.3：存量豁免、版本偏移已收敛（D-005） |

### 0.2 话术路由

| 触发话术 | 动作 | 产物 |
| --- | --- | --- |
| “开个新 phase” / “开始 v0-PH-n” | 先出卡再开工：目标、范围、任务清单、退出判据、`version-minor`；派发任务时给三要素 | `docs/phases/v0-PH-<n>/card.md`、`docs/session-map.md` |
| “收口” / “发版” | 跑 `tools/check.sh all`，核退出判据，更新 roadmap/CHANGELOG，打 annotated tag 并推送 | 收口对照表、`CHANGELOG.md`、`v<版本>` tag |
| “修这个 issue” | 先复现并立红证（`baseline: <sha>` + 原始输出），再修复、再回归 | `issues/<id>.md`、`test(...) 红` 与实现提交 |
| “评审” / “battle” | 三席隔离、证据 E1–E5、判决落 `docs/decisions/D-<n>.md` | `battle/<id>/`、`D-<n>` |
| “跑门禁” | `bash tools/check.sh all`；失败按门禁编号回到对应角色 | 门禁输出 |

### 0.3 偏离项

- deviation: 存量文档 / issue / 历史提交豁免（D-001）
  - 生效日期: 2026-11-19
  - 范围: `v0.11.0`（`8689082`）及之前已存在的 README、`docs/**`、`std/*/README.md`、`issues/*.md`、`P0`–`P7` 历史提交
  - 放宽: G4 的 300 行 / snippet / `applies-to`；5.4 的 issue front-matter；G8 的 T-7 红绿提交与一提交一事
  - 收敛: 新文档、新 issue、`v0-PH-8` 起的新任务全部按规范；存量被实质性改动（新增章节或重写 >30%）时转为适用
  - 签字: USER 2026-11-19（会话指令“存量豁免”）
- deviation: 版本号永久偏移 `d = -4`（D-001）
  - 生效日期: 2026-11-19
  - 范围: `v0-PH-8` 及之后的新 phase
  - 理由: 历史 `P0`–`P7` 对应 `0.4.0`–`0.11.0`，与 `v0-PH-<n>` 的 `MINOR == n` 错位；已发布 tag 不可回改
  - 规则: `MINOR = n − d = n + 4`；`v0-PH-8` → `0.12.0`；`v0-PH-9` → `0.13.0`；`v0-PH-10` → `0.14.0`；`v0-PH-11` → `0.15.0`；`v0-PH-12` → `0.16.0`；`v0-PH-13` → `0.17.0`；`v0-PH-14` → `0.18.0`；`v0-PH-16` → `0.20.0`
  - 收敛: 自 `v0-PH-21` 起废止偏移（D-005），此后 `MINOR == n`；`v0-PH-17`–`20` 记永久空号；已发 tag 不回改
  - 签字: USER 2026-11-19（会话指令“工程规范要遵守，正规化吧”）
- deviation: `0.19.0` 官方身份发行不占 phase 号（D-004）
  - 生效日期: 2026-11-21
  - 范围: `0.19.0` / `v0-PH-15`
  - 放宽: V-1 的 MINOR 与 phase 一一对应
  - 理由: 官方包身份归一发行，无 phase 交付物；`v0.19.0` 已发布，tag 不可回改
  - 规则: `0.19.0` 不占 phase 号；`v0-PH-15` 永久空号；`v0-PH-16` → `0.20.0`；后续 `v0-PH-21` → `0.21.0`（D-005 收敛）
  - 收敛: 永久例外，不追溯开卡、不重编号、不回填 tag
  - 签字: USER 2026-11-21（会话指令“A。A。”）
- deviation: G0/G9 红不阻断 `v0-PH-22` 开卡（D-006）
  - 生效日期: 2026-12-02
  - 范围: `v0-PH-22` 开卡
  - 理由: 规范来源迁到 2.0.0，`bin/sync-agents.sh` 缺失；迁移由 issue 0012 跟踪
  - 放宽: G0/G9 红不阻断新 phase 开卡
  - 收敛: issue 0012 接通且 g0/g9 转绿后复核；复核通过即失效
  - 签字: USER 2026-12-02

## 1. 本仓事实

### 1.1 目录与模块

- 仓库根就是包根，`std/` 是命名空间根（`import std::<mod>::<Unit>`）。
- `std/` 下 19 个模块目录：`arena`、`env`、`errno`、`fs`、`io`、`locale`、`math`、`mmap`、`net`、`num`、`poll`、`posix`、`process`、`search`、`test`、`thread`、`time`、`utf8`、`wchar`。
- `tests/` 与模块一一对应（另有 `tests/all/`），`tests/run.sh` 是测试门。
- `docs/`：`planning/`、`phases/`、`requirements/`、`decisions/`、`snippets/`、`design/`、`review/`、`backlog.md`、`coding-prerequisites-std.md`、`libc-inventory.md`、`roadmap.md`（历史）。
- `tools/`：`bootstrap-ct.sh`、`migrate-from-ct.sh`、`check.sh`（G0–G9 全实现）。
- `issues/`：Issue 台账。

### 1.2 构建与测试

- 包根内构建：`ct build -I . <file>.ct -o <out> --cflags "-Wall -Wextra"`。
- 消费者安装：`ct get ct/std@<range>` → `ct verify` → `ct install`；`ct install` 打印构建命令；include 根由 lock 自动补，无需手写 `-I`。
- 测试门：`bash tests/run.sh`；可用 `CT=<ct 路径>`、`CC=<C 编译器>` 覆盖。
- 本机实测：`ct v1.2.1`（`ct.pkg` 的 `requires` 为 `ct >= 1.2.1`；`char *` 方法由内置层 `lib/core` 提供）。

### 1.3 包定义位置

- 包定义文件是仓库根的 `ct.pkg`；`name = std`、`publisher = ct`、`ns-root = .`、`version = 0.21.0`、`licence = MIT`、`requires = ct >= 1.2.1`、`c-boundary = strict`、`leaks = warn`、`ldflags = -lm`。

### 1.4 `docs/` 下现有文档

- `docs/backlog.md`
- `docs/coding-prerequisites-std.md`
- `docs/libc-inventory.md`
- `docs/roadmap.md`
- `docs/design/decision-resource-ownership.md`
- `docs/design/resource-template.md`
- `docs/design/std-math-full-names-draft.md`
- `docs/design/std-open-items-review-and-staging.md`
- `docs/design/std-scope-and-presentation.md`
- `docs/design/str-removal-inventory.md`
- `docs/design/str-removal-work-order.md`
- `docs/review/std-scope-con-argument.md`
