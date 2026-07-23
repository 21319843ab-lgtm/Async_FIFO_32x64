# async_fifo_32x64 最终验证计划（中文）

## 1. 验证范围

DUT：`async_fifo`

固定配置：

- 数据位宽：32 bit。
- FIFO 深度：64 entries。
- 写时钟：`wr_clk`。
- 读时钟：`rd_clk`。
- 状态标志：`full`、`empty`、`almost_full`、`almost_empty`。
- `almost_full` 默认阈值：used entries >= 60。
- `almost_empty` 默认阈值：used entries <= 4。

验证环境为 SystemVerilog direct testbench，不使用 UVM。

## 2. 验证脚本

```bash
cd sim
./clean.sh
./run_iverilog.sh
./run_iverilog_regression.sh
./run_verilator_coverage.sh
```

## 3. Scoreboard 策略

TB 内部维护 reference FIFO model：

- 当 `wr_en && !full` 时，将 `wr_data` push 到 reference model。
- 当 `rd_en && !empty` 时，从 reference model pop 最早数据，并与 `rd_data` 比较。
- 当 `full=1` 时继续写，reference model 不应变化。
- 当 `empty=1` 时继续读，reference model 不应 pop。
- 最终检查数据顺序、overflow protection、underflow protection、最终 drain 状态。

## 4. 测试用例

| ID | 测试 | 目的 | 预期 |
|---|---|---|---|
| T00 | Initial reset | 验证复位后状态 | `empty=1`，`almost_empty=1`，`full=0`。 |
| T01 | Basic order | 写 16 个数据再读 16 个数据 | 顺序保持。 |
| T02 | Fill to full | 连续写满 64 entries | `full=1`。 |
| T03 | Overflow protection | 满后继续写 | 不接受额外数据。 |
| T04 | Almost full | 接近满阈值 | `almost_full=1`。 |
| T05 | Full release | 从 full 状态读出若干数据 | `full` 在同步延迟后释放。 |
| T06 | Drain to empty | 读空 FIFO | `empty=1`。 |
| T07 | Underflow protection | 空后继续读 | 不弹出额外数据。 |
| T08 | Almost empty | 接近空阈值 | `almost_empty=1`。 |
| T09 | Overlapped read/write | 读写时间重叠 | 数据顺序正确，无误判。 |
| T10 | Pointer wrap | 超过 64 次读写 | 指针安全回绕。 |
| T11 | Mid-test reset | 运行中复位 | FIFO 回到空状态，旧数据丢弃。 |
| T12 | Random stress | 随机读写 | 无数据错误，最终可 drain。 |

## 5. 功能覆盖点

手工覆盖点共 16 个：

1. initial reset。
2. mid reset。
3. basic order。
4. full assert。
5. empty assert。
6. almost full assert。
7. almost empty assert。
8. write blocked by full。
9. read blocked by empty。
10. full release after read。
11. empty release after write。
12. write pointer wrap。
13. read pointer wrap。
14. overlapped read/write enable。
15. random stress。
16. data integrity。

期望输出：

```text
FUNCTIONAL_COVERAGE: 16 / 16
FUNCTIONAL_COVERAGE_RESULT: PASS
ASYNC_FIFO_REGRESSION_PASS
```
