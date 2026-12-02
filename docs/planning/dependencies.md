applies-to: v0.22.1

# 依赖清单

| 依赖 | 版本 | 说明 |
| --- | --- | --- |
| ct | `>= 1.2.1` | 唯一编译器依赖 |
| C11 标准模式 | `--std=c11` | `std::atomic` 依赖；CT 1.2.1 的 `ct.pkg` 无 C 标准键，消费方需显式传入；按 D-007 文档化合同验收（issue 0014） |
| libc / libm | 宿主 | macOS libSystem；Linux glibc + libm |
| Podman | `localhost/ct-ci:24.04` | 仅验证用，不进入包 |
