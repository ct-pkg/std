applies-to: v0.21.1

# D-007：`v0-PH-22` 的 C11 基线按文档化合同验收

| 项 | 值 |
| --- | --- |
| id | D-007 |
| date | 2026-12-02 |
| anchor | `548241b` |
| status | accepted |
| trigger | 用户指令「选择①：接受文档化 C11 合同」 |
| judge | USER |
| seats | REQ |
| scope | `v0-PH-22` 退出判据 2 的验收口径 |
| target | `v0-PH-22` |
| signer | USER |
| sign-date | 2026-12-02 |

## 决定

1. `v0-PH-22` 退出判据 2 由「`ct.pkg` 清单键声明 C11」改为「文档化 C11 合同」：`ct.pkg`
   顶部注释、根 README 与 `std/atomic/README.md` 的 `--std=c11` 说明、`tests/run.sh`
   的 `--std=c11` 构建三者一致；issue 0014 跟踪上游清单键缺口。
2. 这是对已冻结退出判据的修改，按 6.2 / 6.6 T-6 由所有者签字授权；D-006 的「收口前
   g0/g9 必须转绿」不变。
3. issue 0014 继续 `open`，作为上游能力缺口跟踪，不作为本 phase 的收口阻塞。
4. 不改变 `std::atomic` 的 API、ABI、测试与 `0.22.0` 收口版本。
5. 同步卡面「范围」「交付物清单」与 T4 描述中的「`ct.pkg` C11」措辞为「`ct.pkg` C11
   注释 / 文档化合同」；任务内容与验收命令不变。
6. 签字：USER 2026-12-02。
