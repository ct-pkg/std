applies-to: v0.24.0

# P-002：`CharStr.slice` / `compare` 的 codegen 符号与 core 声明不一致

| 项 | 值 |
| --- | --- |
| 提案编号 | P-002 |
| 提出日期 | 2026-12-06 |
| 提出方 | std 项目会话 |
| 目标项目 | Ct 工具链（ct-lang） |
| 关联本仓条目 | issue 0019；相邻 issue 0017 §8 |
| 性质 | 跨项目提案；受理、编号与排期由目标项目决定 |

## 1. 现象

使用内置 `CharStr` 的 `slice` / `compare` 方法时，ct 1.3.2 生成的 C 调用：

```text
ct_str_slice(...)
ct_str_compare(...)
```

但 core 实际声明的是：

```text
ct_str_slice_copy(...)
ct_str_compare_n(...)
```

编译器因此报 implicit declaration，方法不可用。`std/str` 已在 v0-PH-21 删除，
该测试/声明归 core；std 的 `tests/str` 已删除，不把该缺陷计入 std 发布阻塞。

## 2. 最小复现命令与原始输出

环境：macOS arm64，`ct v1.3.2`。

```text
$ cat /tmp/p002-charstr.ct
import std::test::Test;

int main(void)
{
    Test t;
    Test *tp = &t;
    char buf[16];
    char *s = "abc";
    tp->init();
    tp->check_eq_int(s.slice(1, 2, buf, 16), 0, "slice");
    tp->check_eq_int(s.compare("abd"), -1, "compare");
    return tp->report();
}

$ ct build -I . /tmp/p002-charstr.ct -o /tmp/p002-charstr --cflags "-Wall -Wextra"
'cc' -std=c99 ... '.ctbuild/p002-charstr.c' ...
p002-charstr.ct:17:51: error: call to undeclared function 'ct_str_slice'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
   17 |     tp->...check_eq_int(tp, ct_str_slice((s), (1), (2), (buf), (16)), 0, "slice");
      |                                                   ^
p002-charstr.ct:17:51: note: did you mean 'ct_str_write'?
p002-charstr.ct:18:51: error: call to undeclared function 'ct_str_compare'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
   18 |     tp->...check_eq_int(tp, ct_str_compare((s), ("abd")), (-1), "compare");
      |                                                   ^
p002-charstr.ct:18:51: note: did you mean 'ct_str_compare_n'?
# 退出码 1
```

core 声明（`lib/core/Str.shim.h`）实际为：

```text
ct_str_slice_copy(...)
ct_str_compare_n(const char *a, int alen, const char *b, int blen)
```

## 3. 期望行为

以下任一即可：

1. codegen 把 `slice` 映射到 `ct_str_slice_copy`、`compare` 映射到
   `ct_str_compare_n`（参数顺序/长度按 core 声明调整）；或
2. core 补齐与 codegen 一致的 `ct_str_slice` / `ct_str_compare` 声明与实现；或
3. 如果这两个名字是有意保留的旧接口，在 core 与 codegen 两侧同时给出迁移说明。

期望的机械判据：上面的最小 `.ct` 文件在 ct 目标版本上构建退出 0，且
`slice` / `compare` 的行为与 core 文档一致。

## 4. 影响范围

- 内置 `CharStr` 的 `slice` / `compare` 对所有消费者不可用；
- std 已把 `tests/str` 移出本仓，问题不影响 std 的 25 个模块测试，但会阻塞
  core 自己的 CharStr 夹具；
- 其他依赖 `slice` / `compare` 的包会遇到同一 implicit declaration；
- 不是 std shim 问题：std 不重新引入 `ct_str_*` shim，也不修改 core 声明。

## 5. 实测版本

| 项 | 值 |
| --- | --- |
| Ct | `v1.3.2` |
| 平台 | macOS arm64，Apple clang |
| std | `0.24.0`，提交 `7aea0c7`（复现不依赖 std 的 `std/str`） |
| 复现文件 | `/tmp/p002-charstr.ct`（仅 import `std::test::Test`，使用 core `CharStr`） |

## 6. 承诺对应

**无对应承诺条目。** 未在目标项目公开规范中定位到 `CharStr` codegen 符号命名的
已声明承诺；`CharStr` 的公开方法本身是已声明 API，但具体生成名未在可读规范中钉死。
请目标项目维护者确认应归 codegen 还是 core 声明。

## 7. 受理边界

- 是否受理、编号、排期由目标项目决定；
- 提出方不在目标仓创建 issue、不修改其台账；
- 修复后 std 只复测自身 25 个模块，不重新引入 `tests/str`。
