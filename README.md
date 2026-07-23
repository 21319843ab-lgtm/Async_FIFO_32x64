# 32-bit × 64-entry Asynchronous FIFO

本项目实现一个可综合的 **32-bit 数据宽度、64-entry 深度异步 FIFO**。写侧与读侧使用独立时钟，本地使用二进制指针完成 RAM 寻址和容量计算，跨时钟域传递 Gray 指针，并使用两级同步器降低亚稳态传播风险。

## Features

- Independent `wr_clk` and `rd_clk`
- 32-bit data width, 64-entry depth
- Local binary pointers and CDC Gray pointers
- Two-flop pointer synchronizers
- `full`, `empty`, `almost_full`, `almost_empty`
- Overflow and underflow protection
- Pointer wrap-around
- Overlapped asynchronous read/write
- Mid-test reset and random stress verification

## Structure

```text
async_fifo_32x64/
├── rtl/    # synthesizable FIFO RTL
├── tb/     # smoke and scoreboard regression testbenches
├── sim/    # Icarus/Verilator scripts
└── doc/    # bilingual final specification and verification documents
```

Top module:

```text
async_fifo
```

## Run

```bash
cd sim
./clean.sh
./run_iverilog.sh
./run_iverilog_regression.sh
./run_verilator_lint.sh
./run_verilator_coverage.sh
```

Expected regression ending:

```text
FUNCTIONAL_COVERAGE: 16 / 16
FUNCTIONAL_COVERAGE_RESULT: PASS
ASYNC_FIFO_REGRESSION_PASS
```

## Documentation

中文：

- `doc/final_spec_zh.md`
- `doc/final_testplan_zh.md`
- `doc/final_verification_report_zh.md`
- `doc/final_coverage_waiver_zh.md`

English:

- `doc/final_spec_en.md`
- `doc/final_testplan_en.md`
- `doc/final_verification_report_en.md`
- `doc/final_coverage_waiver_en.md`

## Scope Note

RTL仿真验证数据顺序、空满状态、阈值、非法请求保护、指针环回和异步读写。真实模拟层亚稳态概率不由RTL仿真建模，应通过CDC结构审查、同步器约束和实现阶段检查关闭。
