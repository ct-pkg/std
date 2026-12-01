---
id: 0012
status: open
---

# Issue 0012：规范仓换成 `spec.py` 后，`g0` / `g9` 接线失效

| 项 | 值 |
| --- | --- |
| 编号 | 0012 |
| 状态 | **open**（待 DEV；门禁接线缺陷） |
| 类型 | 门禁缺陷（外部规范来源迁移） |
| 版本落点 | 待定（门禁接线变更，先按 issue 跟踪） |
| 提出日期 | 2026-12-02 |
| 来源 | `v0-PH-21` 收口后复跑 `tools/check.sh all` |

## 1. 现象

`g0` 与 `g9` 每轮固定红，失败原因不是本仓内容，而是规范来源路径不存在：

```console
$ bash tools/check.sh all
== g0: spec landing ==
  FAIL  AGENTS.md block: /bin/bash: /Users/samxx/trae-ws/.ai-engineering/bin/sync-agents.sh: No such file or directory
== g9: spec pin ==
  FAIL  spec pin: /bin/bash: /Users/samxx/trae-ws/.ai-engineering/bin/sync-agents.sh: No such file or directory
gates: 7 ok, 3 failed/blocked
```

## 2. 根因

规范仓已把 `bin/sync-agents.sh` 移除，改为仓库根的单脚本 `spec.py`：

```console
$ ls /Users/samxx/trae-ws/.ai-engineering
AGENTS.md  CHANGELOG.md  attic  docs  issues  methodology  proposals  README.md  reviews  spec.py
```

`spec.py` 的文件头写明入口是 `dispatch`，用法为
`python3 spec.py g0|g1|…|g9 [--root <项目根>]`，并要求「项目侧照抄到 tools/，
在 tools/check.sh 的对应子命令里调用」。

本仓 `tools/check.sh` 的 `g0` / `g9` 仍按旧路径调用：

```bash
SPEC_SRC="${AI_ENGINEERING_HOME:-/Users/samxx/trae-ws/.ai-engineering}"
if bash "$SPEC_SRC/bin/sync-agents.sh" --check AGENTS.md ...
```

`bin/` 目录已不存在，于是两条门禁恒红。

## 3. 直接切到 `spec.py` 的障碍

在本仓直接跑规范仓的 `spec.py g0|g9` 仍失败，因为它按自己的仓布局找正文：

```console
$ python3 /Users/samxx/trae-ws/.ai-engineering/spec.py g9 --root .
g9: 规范锚定 = 受控小节 vs 正文指纹；节号引用可解析
FAIL verify: 两份正文不存在
$ python3 /Users/samxx/trae-ws/.ai-engineering/spec.py g0 --root .
FAIL g0
  缺正文: methodology/engineering.md
  缺正文: methodology/ai-engineering.md
```

即 `spec.py` 默认在 `--root` 指定的项目里找 `methodology/`，而本仓只有
`docs/spec/ai-coding-workflow.md` 一份副本。`spec.py` 允许「只改从哪读文件的适配层」，
但适配层属于接线改动，不能直接裸接。

## 4. 影响

- `tools/check.sh all` 长期 `7 ok, 3 failed/blocked`；`g0` / `g9` 的恒红会掩盖真正的
  规范漂移（块头 sha、章节引用变化都没人看）。
- 收口与发布判定继续依赖人工声明「环境例外」，不符合 G5「门禁可稳定复跑」。
- 不影响 `tests/run.sh`、包构建与运行语义。

## 5. 处置建议（择一，需评审）

| 方案 | 做法 | 代价 |
| --- | --- | --- |
| A | 把 `spec.py` 照抄到 `tools/spec.py`，只改读取路径的适配层（正文指向 `docs/spec/`），`g0`/`g9` 改调 `python3 tools/spec.py g0\|g9 --root .` | 新增一份规范脚本副本，需随规范仓版本更新 |
| B | 保留外部调用，但改为 `python3 "$SPEC_SRC/spec.py" g0 --root . --methodology "$SPEC_SRC/methodology"` 之类的显式参数（若 `spec.py` 支持） | 依赖规范仓提供参数；未支持前不可行 |
| C | 继续把 `g0`/`g9` 记为环境例外 | 恒红长期存在，不建议 |

方案 A 需要按 G8「门禁变更带负例」补一个负例用例；这也是本条不宜直接动手、
需要单独立项评审的原因。

## 6. 证据

- 红证：`bash tools/check.sh all` 的 `g0` / `g9` 输出（§1），基线 `85fff73`。
- 规范仓现状：`ls /Users/samxx/trae-ws/.ai-engineering`（§2）。
- 直接调用 `spec.py` 的输出见 §3。

## 7. 裁定（2026-12-02，执行方内部复核）

**本轮不做方案 A，issue 保持 open。** 复核发现这不是「换个脚本路径」，而是规范升版：

- 规范仓 `methodology/engineering.md` 头部 `spec-version` 为 `2.0.0`，正文采用
  `methodology/engineering.md` + `methodology/ai-engineering.md` 双正文模型；
  本仓 `AGENTS.md` 的生成块仍 pin 在 `1.17.0`、只有 `docs/spec/ai-coding-workflow.md` 一份副本。
- 照抄 `spec.py` 并「只改读取路径」实际上等于采纳 2.0.0 的判据集（受控小节 stamp、E/A 节号），
  属规范迁移，不是接线修复；按 `0.21.2` PATCH 记账会掩盖真实的规范漂移。
- `spec.py` 仍在迁移期，快照与负例容易立刻过期。

因此建议单独立项做「采纳 spec 2.0.0」：两份正文落位、跑 `stamp`、由 `spec.py` 重新生成
`AGENTS.md` 块、`g0`/`g9` 改调 `python3 tools/spec.py g0|g9 --root .`，并补
「篡改受控小节 / 删正文必红」两条负例；只改读取路径，不改判定逻辑。

在 `g0` 变绿之前，按规范不新开 phase（`v0-PH-22` 候选继续不排期、不派工）。
