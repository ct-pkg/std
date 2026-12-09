applies-to: v0.28.0

# 测试自证

每条构建命令与门禁的可复现命令与期望结果；都在仓库根执行。命令缺 `ct` 时由
`tools/gates/build-test.sh` 按 `CT_SRC`（默认 `.ct-src`）引导，见
[docs/coding-prerequisites-std.md](coding-prerequisites-std.md)。

| 命令 | 期望结果 |
| --- | --- |
| `bash tools/gates/build-test.sh` | 末行 `std: 24 passed, 0 failed`，且 `ct pkg check` 退出 0 |
| `TEST_CFLAGS="-O2 -Wall -Wextra -D_DEFAULT_SOURCE" bash tests/run.sh` | 末行 `std: 24 passed, 0 failed`；CI 的 O2 host job |
| `bash tools/tests/selftest.sh` | `selftest: 29 negative gates ok` |
| `python3 tools/spec.py selftest --root .` | `selftest(spec): 71 passed, 0 failed` |
| `bash tools/check.sh all` | `gates: 10 ok, 0 failed/blocked; spec.py selftest ok` |
| `python3 tools/spec.py g0 --root .` | 退出码 0，输出含 `ok   g0` |
