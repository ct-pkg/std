---
id: 0014
status: superseded
---

# Issue 0014：`ct.pkg` 不能声明 C11，`std::atomic` 消费方需手工 `--std=c11`

| 项 | 值 |
| --- | --- |
| 编号 | 0014 |
| 状态 | **superseded**（已转 `ct/concurrency`；2026-12-07） |
| 类型 | 上游能力缺口（包清单 / 消费方构建） |
| 版本落点 | 无版本变更（仅登记依赖；修复前由文档说明） |
| 提出日期 | 2026-12-02 |
| 来源 | `v0-PH-22` T4 与 `docs/design/atomic-abi-probe.md` §5 |
| 关联 | `v0-PH-22`、issue 0012 |

## 1. 现象

`std::atomic` 的生成的 C 使用 C11 `_Atomic(int)`，但 Ct 1.2.1 的 `ct.pkg` 没有可用的 C 标准键。
把 `cflags` / `c-std` / `std` / `c-standard` 写进清单后，`ct build` 生成的 `cc` 行仍是
`-std=c99`；这些键被当作未知键跳过。

实测默认构建在 Apple clang 上仍返回 0，但编译命令是 `-std=c99`；严格 C99 会失败：

```console
$ ct build -I . /tmp/ph22_c11_probe.ct -o /tmp/ph22_probe_default
'cc' -std=c99 ... -o /tmp/ph22_probe_default
$ echo $?
0

$ clang -std=c99 -pedantic-errors -I .ctbuild \
    .ctbuild/ph22_c11_probe.c .ctbuild/AtomicInt.c -o /tmp/ph22_strict_c99
.ctbuild/AtomicInt.shim.h:15:40: error: '_Atomic' is a C11 extension [-Wc11-extensions]
...
```

带 `--std=c11` 时同一探针通过。

## 2. 影响

- `std::atomic` 事实上要求 C11，但包清单不能把这个要求传给 `ct install` / 消费方；
- 消费方按默认 `-std=c99` 构建时，宽松编译器可能静默接受扩展，严格编译器（如
  `-pedantic-errors`）会硬失败；
- 这是“可用性”问题，不是 `std::atomic` 实现错误：`tests/run.sh` 已统一带 `--std=c11`，
  本仓测试全绿。

## 3. 期望

上游提供任一能力：

1. `ct.pkg` 支持 C 标准键（例如 `c-std = c11`）并传给生成命令；或
2. `ct install` 打印的构建命令带上包声明的标准；或
3. 明确要求包在文档中声明，且工具链提供可校验的警告。

在能力落地前，本包只能维持“注释 + README + `tests/run.sh --std=c11`”的文档约定。

## 4. 处置

- 本仓不改 `ct.pkg` 的未知键，不伪造 C11 声明；
- `std/atomic/README.md`、根 README、`docs/planning/dependencies.md` 写明消费方必须带
  `--std=c11`；
- 2026-12-02 USER 选择①：接受文档化 C11 合同（D-007）；issue 0014 继续跟踪上游清单键，
  不作为 `v0-PH-22` 的收口阻塞。

## 5. 处置（2026-12-07）

- 2026-12-07 USER 选 A：`std::atomic` 已随 `v0-PH-25` 移到 `ct/concurrency`，std 不再需要 C11 清单键；
- 本 issue 在 std 侧标记 `superseded`，跟踪转交 `ct/concurrency`；
- 转交内容：`ct.pkg` 支持 C11 标准键（`c-std = c11` 或等价），`ct install` 传播；复现与期望见 §1–§3。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0014 |
| 状态 | superseded |
| 写者角色 | DEV |
| 落点 | 无（已转 `ct/concurrency`） |
