applies-to: v0.26.1

# 依赖清单

| 依赖 | 版本 | 说明 |
| --- | --- | --- |
| ct | `>= 1.5.0` | 唯一编译器依赖 |
| libc / libm | 宿主 | macOS libSystem；Linux glibc + libm |
| Podman | `localhost/ct-ci:24.04` | 仅验证用，不进入包 |
