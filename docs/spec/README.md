applies-to: v0.22.1

# 规范副本说明

现行规范是 2.0.0 的双正文，随仓逐字落在 `methodology/`，由 `AGENTS.md` 受控块指向：

| 文件 | 上游来源 | sha256（前 16 位） |
| --- | --- | --- |
| `methodology/engineering.md` | 规范仓 `methodology/engineering.md`，`spec-version 2.0.0` | `9ed880f9cbaaf796` |
| `methodology/ai-engineering.md` | 规范仓 `methodology/ai-engineering.md`，`spec-version 2.0.0` | `220081c8a48c2e02` |

- 生成块由 `tools/spec.py stamp --root .` 写入，校验用 `tools/spec.py g0|g9`；
  块体与命令输出逐字一致，手改即红。
- 1.17.0 的单文件副本 `docs/spec/ai-coding-workflow.md` 已在 `v0-PH-23` T3 删除。
  需要查旧口径时读 git 历史，而不是把旧副本留在工作树里冒充现行规范。
- 判定逻辑以 `tools/spec.py` 为准；本仓只允许在适配层加严（`AGENTS.md` 0.3 登记偏离）。
