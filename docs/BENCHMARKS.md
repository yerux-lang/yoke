# Benchmarks

Measured on 2026-12-11 with Yerux 2.1.2 (C backend) on a 12-thread AMD Ryzen 5 4600H laptop running Linux, one
thread, no sockets. They say how Yoke compares with itself between versions, not with another framework measured
elsewhere.

| Scenario | Requests/s | Each |
|---|---|---|
| plain text | 150,000 | 6.6 us |
| path parameter, JSON answer | 130,000 | 7.7 us |
| a template with one value | 95,000 | 10.5 us |

```sh
cd bench && yerux lock && yerux build src/main.yx -o bench && ./bench
```
