## 0. 方法论（跨项目，必须遵守）

- 主规范（2.0.0）：`methodology/engineering.md`（工程份）与 `methodology/ai-engineering.md`（AI 份），随本仓逐字分发。
- 加载顺序：本节 > 两份正文 > 本节生成块 > 本项目其余章节；冲突取更严者。
- 本项目只能加严；放宽必须写 `deviation:` 并由用户签字（日期 + 理由）。
- 受控块由 `python3 tools/spec.py stamp --root .` 维护，不得手改块内任何字符；校验用 `python3 tools/spec.py g0|g9 --root .`。

| 字段 | 值 |
| --- | --- |
| 版本落点 | `v0.29.0` |
| 公共路径 | `std` |
| spec.py 路径 | `tools/spec.py` |
| 验收映射文件 | `docs/acceptance.md` |
| 测试自证文件 | `docs/testing.md` |
| 构建测试命令 | `bash tools/gates/build-test.sh` |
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
| 测试自证文件 | `docs/testing.md` |
| 问题目录 | `issues` |
| 公共路径 | `std` |
| spec.py 路径 | `tools/spec.py` |
<!-- spec:end -->

### 0.1 本项目实例化

| 项 | 值 |
| --- | --- |
| 对话清单 | 常驻：`lead`（EDITOR/协调）、`verify`（VERIFY）、`review`（REVIEW）；phase 对话：`v0-PH-<n>-dev` / `-verify` / `-review` |
| 任务-对话映射 | `docs/session-map.md` |
| 门禁入口 | `bash tools/check.sh all`（g0–g9；PH-8 逐项实现） |
| 文档 snippet | `docs/snippets/`（PH-8 T4 起使用） |
| Issue 台账 | `issues/<id>.md`；存量 4 份按 D-001 豁免 front-matter，新 issue 按 5.4 |
| 决策记录 | `docs/decisions/D-001`–`D-018`（见目录；含 D-005 版本收敛、D-010 g8 本地实现、D-011 CI 版本覆盖、D-013 取消内置 std pin、D-015 Ct 1.4.2 下限、D-016 ISO C17 排期、D-017 PH-28 宽字符/原子写/列宽、D-018 Ct 1.5.0 迁移）；另见 `docs/design/decision-resource-ownership.md` |
| 版本落点说明 | `ct.pkg` 的 `version =`；`README.md` 的 `ct.pkg` 代码块、当前发布状态、版本表；`docs/planning/roadmap.md` 的「当前版本」 |
| 偏离项 | 见 0.3：存量豁免、版本偏移已收敛（D-005） |

### 0.2 话术路由

| 触发话术 | 动作 | 产物 |
| --- | --- | --- |
| “开个新 phase” / “开始 v0-PH-n” | 先出卡再开工：目标、范围、任务清单、退出判据、`version-minor`；派发任务时给三要素 | `docs/phases/v0-PH-<n>/card.md`、`docs/session-map.md` |
| “收口” / “发版” | 跑 `tools/check.sh all`，核退出判据，更新 roadmap/CHANGELOG，打 annotated tag 并推送；按 §0.2.1 发布包索引元数据 | 收口对照表、`CHANGELOG.md`、`v<版本>` tag、索引行 |
| “修这个 issue” | 先复现并立红证（`baseline: <sha>` + 原始输出），再修复、再回归 | `issues/<id>.md`、`test(...) 红` 与实现提交 |
| “评审” / “battle” | 三席隔离、证据 E1–E5、判决落 `docs/decisions/D-<n>.md` | `battle/<id>/`、`D-<n>` |
| “跑门禁” | `bash tools/check.sh all`；失败按门禁编号回到对应角色 | 门禁输出 |

### 0.2.1 收口发布（2026-12-06 起，D-013）

std 收口除 tag 外，只发布**包索引元数据**：

1. 向 `ct-pkg-index` 提供：包名、版本、annotated tag 名、tag 指向提交、源 `sha256`；
2. 索引维护者登记后，`ct get std` / `ct get concurrency` 从索引与 lock 解析。

**ct-lang 不再保存内置官方 std/concurrency 版本 pin，也不因包发版修改
`bootstrap/ct-ast/Pkg.c` / `selfhost/ct-ast/tool/pkg/Pkg.h.ct`。** 编译器不依赖任何
标准库包；消费项目按 `ct.pkg` 声明依赖，这是正常方向（consumer → package），不是
package → compiler 的交接。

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
  - 收敛记录: 2026-12-02 独立复核 `spec.py g0/g9`、`g4`、`selftest`、`check.sh all` 全绿；issue 0012 `fixed`；本条失效
  - 签字: USER 2026-12-02
- deviation: vendored `spec.py` 的块边界按行精确解析（issue 0015）
  - 生效日期: 2026-12-02
  - 范围: `tools/spec.py` 的 `stamp` / `stamp --check` / `verify` / `g0` / `g4` 块边界判定
  - 理由: 上游用首次子串定位 `spec:end`，行内示例会被误认；B1 迁移曾因此留下旧块残留
  - 放宽: 允许 vendored 副本要求标记独占一行、恰好一对、顺序正确；与上游此点不同
  - 负例: `tools/tests/selftest.sh` 覆盖行内 `spec:end`、第二个 `spec:end`、块篡改、缺正文、版本落点非 tag；`python3 tools/spec.py selftest --root .` 71 passed
  - 上游提案: 规范仓 `spec.py` 改用行匹配并校验恰好一对；本仓只改 vendored 副本，不写上游（issue 0015 §6）
  - 收敛: 上游合入同等判定且本仓重新 vendor、`stamp --check` 与负例全绿后复核；复核通过即失效
  - 签字: USER 2026-12-02
- deviation: `v0.22.1` fix tag 破例（issue 0016）
  - 生效日期: 2026-12-02
  - 范围: `v0.22.1` PATCH（Linux/GCC POSIX shim 修复）
  - 理由: `v0.22.0` tag 早于 `c4dfd34` 的 glibc 修复；V-7 默认 fix 不打 tag，不 tag 则内置 pin 无法指向修复
  - 放宽: 允许 `v0.22.1` 打一次 annotated fix tag 并推送，指向 fix 收口提交
  - 收敛: 下一 phase tag 覆盖 0.22.1 后，或 V-7 规则修订后复核；复核通过即失效
  - 收敛记录: 2026-12-02 `v0.23.0` tag 指向 `v0-PH-23` 收口提交并覆盖 `0.22.1`；复核通过，本条失效
  - 签字: USER 2026-12-02
- deviation: 底层库改用宽松 C 边界 `c-boundary = allow`
  - 生效日期: 2026-12-04
  - 范围: `ct.pkg` 的 `c-boundary`；后续 `.h.ct` / `.m.ct` 的 C 互操作
  - 放宽: 取消 strict 对 `.h.ct` 直接 `#include` 与直接 C 调用的限制
  - 理由: std 是底层库，需要直接 include 系统头、直接调用 libc，减少无谓 shim 层
  - 收敛: shim 精简方案（含 `.shim.c` 去留）落地并复核后重评，届时决定是否恢复 strict
  - 签字: USER 2026-12-04（会话指令“作为底层的库……用宽松的模式吧”）
- deviation: `v0.23.1` fix tag 破例（issue 0017）
  - 生效日期: 2026-12-04
  - 范围: `v0.23.1` PATCH（ct 1.3.0 生成符号、`tests/str` 归属、`fs` errno 快照）
  - 理由: `v0.23.0` 之后需要把 1.3.0 兼容修复与 0018 一起交给消费方；V-7 默认 fix 不打 tag，不 tag 则内置 pin 无法指向修复
  - 放宽: 允许 `v0.23.1` 打一次 annotated fix tag 并推送
  - 收敛: 下一 phase tag 覆盖 0.23.1 后复核；复核通过即失效
  - 收敛记录: 2026-12-07 `v0.24.0` / `v0.25.0` 均已发布且指向更晚的收口提交，覆盖 `0.23.1`；复核通过，本条失效
  - 签字: USER 2026-12-04（issue 0017 §7.5 记录的所有者决定）
- deviation: g4 对 D-001 legacy 对象的适配层差异（PH-24 B4）
  - 生效日期: 2026-12-04
  - 范围: `tools/check.sh` 的 `g4` / `tools/gate_checks.py` 的 `g4`
  - 依据: D-001（USER 2026-11-19）已授权存量文档豁免 G4 的 300 行 / snippet / `applies-to`
  - 差异: 适配层对 `tools/legacy-docs.txt` 中的对象跳过 `g4-size` / `g4-anchors`；非 legacy 对象与 `spec.py g4` 同判据
  - 量化: `spec.py g4` 当前 143 条（含 4 条 size 与 139 条 anchors）
  - 收敛: 存量对象被实质改动（新增章节/重写 >30%）或 D-001 撤销时复核
  - 签字: USER 2026-12-04（会话指令“我们现在解决这两个前置问题吧”）

### 0.4 发布纪律（加严，D-008）

打 tag 前必须**同时**满足，任一条不满足即不许发布：

1. `bash tools/check.sh all` 末行是 `gates: 10 ok, 0 failed/blocked; spec.py selftest ok`；
2. `python3 tools/spec.py selftest --root .` 全绿；
3. 目标提交已推到 `main`，且该提交的 CI（`.github/workflows/test.yml`）为绿
   （`gh run list --branch main -L 1` 看结论，`gh run view <id>` 看两个 host job）；
4. tag 指向的提交就是核对过的 `main` HEAD：`git rev-parse HEAD` 与 `git rev-parse v0.<MINOR>.0` 相等。

教训（`v0.22.0`）：`v0.22.0`（`ed3c751`）打在 `c4dfd34` 的 glibc / POSIX shim 修复之前，
发布当时远端 CI 是红的。此后 tag 只允许打在本仓 CI 绿的提交上；CI 红期间不发布。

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
- 本机实测：`ct v1.5.0`（`ct.pkg` 的 `requires` 为 `ct >= 1.5.0`；`char *` 方法由内置层 `lib/core` 提供）。

### 1.3 包定义位置

- 包定义文件是仓库根的 `ct.pkg`；`name = std`、`publisher = ct`、`ns-root = .`、`version = 0.29.0`、`licence = MIT`、`requires = ct >= 1.5.0`、`c-boundary = allow`、`leaks = warn`、`ldflags = -lm`。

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
