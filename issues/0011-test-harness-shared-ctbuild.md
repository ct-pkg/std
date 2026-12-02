---
id: 0011
status: fix_verified
---

# Issue 0011：`tests/run.sh` 共享 `.ctbuild` 导致单测假红

| 项 | 值 |
| --- | --- |
| 编号 | 0011 |
| 状态 | **verified**（修复已复跑；`fixed` 见 §7） |
| 类型 | 缺陷（测试基础设施） |
| 版本落点 | `0.21.1`（PATCH；`v0-PH-21` 已收口于 `0.21.0`） |
| 提出日期 | 2026-12-02 |
| 来源 | `v0-PH-21` 收口后复跑 `tools/check.sh all` 发现 |

## 1. 现象

`bash tests/run.sh` 偶发在 `thread` 夹具上报链接失败，错误符号全部来自 `std::locale`：

```console
$ bash tests/run.sh
...
  FAIL  thread:
    main does not build:     'cc' -std=c99 '-Wall' '-Wextra' -I './std/thread' -I './std/io' -I './std/num' -I '.ctbuild' '.ctbuild/main.c' '.ctbuild/Test.c' '-lm' '-o' '.../thread-main.bin'
    Undefined symbols for architecture arm64:
      "_std_locale_LocaleHandle_Drop_drop", referenced from:
          _main in main-d928a9.o
      "_std_locale_LocaleHandle_name_to_str", referenced from:
          _main in main-d928a9.o
      "_std_locale_current_locale", referenced from:
          _main in main-d928a9.o
      ...
std: 24 passed, 1 failed
```

同一提交上连续复跑，失败数在 1–2 个之间变化；`thread` 的源文件本身不 import `std::locale`。

## 2. 最小复现

```console
$ git rev-parse HEAD
0362412...
$ bash tests/run.sh; echo rc=$?
std: 24 passed, 1 failed
rc=1
$ bash tests/run.sh; echo rc=$?
std: 23 passed, 2 failed
rc=1
```

`baseline: 0362412`

## 3. 根因

`tests/run.sh` 只在整轮开始时清空一次 `$root/.ctbuild`，之后所有夹具都用同一个 `.ctbuild`
和同一份生成的 `.ctbuild/main.c`。`ct build` 在输出文件比源文件新时会复用已有生成物；
`tests/thread/main.ct` 是旧文件，链接阶段于是拿到上一个夹具（`tests/locale`）留下的
`main.c`，导致 `thread` 的二进制引用 `locale` 符号却没有 `locale` 对象。

已观察到的现场：`.ctbuild/main.c` 头部标注来自 `tests/fs/main.ct`，但 `thread` 的链接仍成功，
说明复用发生在夹具之间，而不是 `thread` 自己的生成物。

## 4. 期望

每个夹具使用独立的生成目录，夹具之间不共享 `.ctbuild`；同一份代码连续复跑结果稳定。

## 5. 影响

- `tools/check.sh all` 的 g3 会假红，阻塞收口与发布判定；
- 失败随机，容易被误判为环境问题；
- 不改变包 API 或运行时行为，属测试门禁缺陷。

## 6. 承诺对应

- `AGENTS.md` §6.4 G3「构建与单测」：构建零警告、单元测试全绿、退出码 0；
- `AGENTS.md` §6.4 G5「测试自证」：门禁断言必须可稳定复跑。

## 7. 处置

- `tests/run.sh` 的每次 `ct build` 增加 `--outdir "$out/ctbuild-$base"`，按夹具隔离生成物；
- 不再依赖整轮开头的一次性 `.ctbuild` 清理；
- 版本按一次 fix 处理：`0.21.1`（V-3），`v0.21.0` phase tag 保持不动。

## 8. 证据

- 红证：`baseline: 0362412`，命令与输出见 §1–§2；
- 绿证：修复提交后连续两次 `bash tests/run.sh`：

```console
$ bash tests/run.sh; echo rc=$?
std: 25 passed, 0 failed
rc=0
$ bash tests/run.sh; echo rc=$?
std: 25 passed, 0 failed
rc=0
```

- 修复位置：`tests/run.sh` 的 `ct build` 增加 `--outdir "$out/ctbuild-$base"`。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0011 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | `0.21.1` |
