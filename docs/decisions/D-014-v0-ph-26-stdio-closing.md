applies-to: v0.26.0

# D-014：`v0-PH-26` 范围与实现口径

| 项 | 值 |
| --- | --- |
| id | D-014 |
| date | 2026-12-09 |
| anchor | `83bbef9` |
| status | accepted |
| trigger | USER 2026-12-09 逐条确认 `v0-PH-26` 的范围、API 与清理口径 |
| judge | USER |
| signer | USER |
| seats | REQ / DEV |
| scope | `v0-PH-26` 卡、`std/io`、`tests/io`、当前文档术语 |
| target | `v0-PH-26` |
| version | `0.26.0` |

## 决定

1. `0.26.0` 只做 `stdio.h` 收尾：新增 `fgets` / `fputs`，`temp_name` 改为
   `mkstemp` 薄封装；`putc` / `getc` 只写与 `read_char` / `write_char` 的等价说明，
   不新增 API。
2. `fgets` / `fputs` 采用 C 语义：

   - `File.fgets(char *out, int cap)` 返回 `char *`；成功返回 `out`，EOF/错误返回
     `0`；保留换行，最多读 `cap-1` 字节；`cap <= 1` 返回 `0`；
   - `File.fputs` / `Stdout.fputs` 返回 `int`；成功非负，失败 `-1`；不追加换行。

3. `temp_name` 保持“只返回名字”的语义：内部用 `mkstemp` 创建、`close`、`unlink`，
   再把路径写回 `out`；不留下文件，但仍有 `unlink` 后的竞态，README 继续标“不安全，
   优先 `open_temp_file`”。
4. 测试扩展 `tests/io/main.ct`，不新增夹具目录；测试总数保持 24/24（PH-25 拆分后的基数；卡面 25 为开卡笔误，见卡内勘误）。
5. `0.26.0` 同时完成模块 README 的「Ct」命名和剩余 33 处单独「CT」清理；
   `methodology/` 逐字副本、`CHANGELOG.md` 历史条目不重写，历史清单只加注记。
6. issue 0014 已在 std 侧 `superseded` 并转 `ct/concurrency`；issue 0019、0021
   已由 ct v1.4.2 修复并验证关闭（2026-12-09），不再阻塞 std。
7. shim 精简不放进 `0.26.0`，留到后续 phase。

## 签字

- USER 2026-12-09（会话逐条确认：A / A / A / A / B1 / A / B / A）
