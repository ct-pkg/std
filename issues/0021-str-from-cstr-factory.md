---
id: 0021
status: fix_verified
---

# Issue 0021：core 缺少 `Str` 的 C 字符串工厂与 `CharStr.to_str()`

| 项 | 值 |
| --- | --- |
| 编号 | 0021 |
| 状态 | **fix_verified**（ct v1.4.2；2026-12-09） |
| 类型 | core API 易用性缺口 |
| 版本落点 | 无（std 不改 core；等待 ct-lang） |
| 提出日期 | 2026-12-07 |
| 来源 | `v0-PH-26` 准备；`std::io` 的 `fgets` 消费端示例 |
| 关联 | issue 0019（core `CharStr` codegen）、`lib/core/Str.h.ct` |

## 1. 现象

core 目前只提供自由函数：

```text
pub Str ct_str_view(const char *p, int len)
```

没有 `Str` 的静态工厂，也没有 `CharStr` 到 `Str` 的成员方法。消费方从
`fgets` / C API 拿到 `char *` 后，只能写：

```ct
Str s = ct_str_view(p, p.len());
```

这把长度处理和 C 风格自由函数暴露给了调用方，不符合 Ct 的类型化写法。

## 2. 期望

ct-lang 任选其一或全部提供：

1. `Str` 的静态工厂：从 NUL 结尾的 `const char *` 构造 `Str`，内部用
   `ct_str_len` 求长度；`NULL` 返回空视图（`ptr` 为空、`len` 为 0）；
2. `CharStr` 的 `to_str()` 成员方法：`s.to_str()` 等价于
   `ct_str_view(s, ct_str_len(s))`；
3. 可选：显式长度的 `Str.from_bytes(const char *, int)`。

具体 Ct 语法（`pub static` / 关联函数 / 成员方法）由 ct-lang 定，std 只依赖
“从 `char *` 一行得到 `Str`”这个能力。

## 3. 验收

- `"hello".to_str().len()` = 5；
- `Str.from_cstr("hello").len()` = 5（若提供静态工厂）；
- `Str.from_cstr(0)` 返回空视图，不崩溃；
- 以上在 ct-lang 的 core 测试中覆盖，Linux/GCC 与 macOS/clang 各跑一次。

## 4. 临时规避

ct-lang 补齐前，std 文档示例继续写 `ct_str_view(p, p.len())`，并在
`v0-PH-26` 卡中标注“core 工厂就绪后替换”。

## 5. 关闭记录（2026-12-09）

ct v1.4.2 已提供：

- `Str.from_char_str(const char *)`：NUL 结尾，`NULL` 返回空视图；
- `Str.from_bytes(const char *, int)`：显式长度，`NULL` 或负长度返回空视图；
- `CharStr.to_str()`：`"hello".to_str()` 得到借用视图。

最小探针结果：

```text
Str.from_char_str("hello").len() == 5
Str.from_bytes("hello", 5).len() == 5
"hello".to_str().len() == 5
Str.from_char_str(0).len() == 0
probe rc=0
```

std 文档示例可以在下一次 PATCH 中从 `ct_str_view(p, p.len())` 换成新工厂；
`requires` 是否同步提到 `ct >= 1.4.2` 另行决定。

## 台账字段

| 字段 | 值 |
| --- | --- |
| 编号 | 0021 |
| 状态 | fix_verified |
| 写者角色 | DEV |
| 落点 | 外部（ct-lang） |


## 5. 复核（2026-12-09）

Ct v1.4.2 的 core 已提供本 issue 允许的替代能力：

```text
CharStr.to_str()                -> ct_Str_from_char_str
Str.from_char_str(const char *) -> 扫描到第一个 NUL
Str.from_bytes(const char *, int)
```

没有精确名为 `Str.from_cstr` 的工厂；`from_char_str` 是等价的 C 字符串工厂。
按 §2“任选其一或全部”的验收口径，能力已具备。

探针：

```console
$ ct build -I . /tmp/issue21-tostr.ct -o /tmp/issue21-tostr
# 退出码 0；运行 “hello”.to_str().len() == 5
$ ct build -I . /tmp/issue21-from.ct -o /tmp/issue21-from
# 退出码 0；from_char_str / from_bytes / NULL 为空视图
```

若后续要求精确名字 `from_cstr`，另开小 issue；本 issue 按“任选其一”关闭。
