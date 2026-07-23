# async_fifo_32x64 最终验证报告（中文）

## 1. 验证结论

本工程完成了 32-bit × 64-entry 异步 FIFO 的基础功能验证：

- 复位后 `empty` 和 `almost_empty` 正确。
- 基本写读顺序正确。
- FIFO 可写满并拉高 `full`。
- FIFO 可读空并拉高 `empty`。
- `almost_full` 与 `almost_empty` 能在阈值附近拉高。
- 满时写请求被阻止。
- 空时读请求被阻止。
- full/empty 释放具有合理 CDC 同步延迟。
- 支持指针 wrap-around。
- 支持读写重叠场景。
- 支持 mid-test reset。
- random stress 无数据错误。

期望功能回归结论：

```text
FUNCTIONAL_COVERAGE: 16 / 16
FUNCTIONAL_COVERAGE_RESULT: PASS
ASYNC_FIFO_REGRESSION_PASS
```

## 2. 关键验证点

### 数据完整性

Scoreboard 以先进先出顺序检查每个 accepted read 的 `rd_data`。所有 accepted write 必须按顺序被读出。

### overflow / underflow protection

- `full=1` 时，`wr_en` 不应导致数据进入 FIFO。
- `empty=1` 时，`rd_en` 不应导致 reference model pop。

### CDC 延迟

由于使用 2FF 同步远端 Gray pointer，`full` 和 `empty` 的释放可能比真实空间/数据可用时刻更晚。这是保守设计，不是错误。

## 3. 代码覆盖与 waiver

Verilator code coverage 用于辅助检查 RTL 行、toggle、branch 等覆盖情况。对于不可达项、防御性参数检查、工具伪覆盖项和模拟层面 metastability 行为，需要通过 `doc/final_coverage_waiver_zh.md` 记录 waiver 理由。

## 4. 建议截图

请参考 `doc/screenshot_checklist_zh.md`。最少需要：

1. Icarus regression PASS。
2. Verilator coverage summary。
3. Reset 后 empty/almost_empty 波形。
4. 写满到 full / almost_full 波形。
5. 读空到 empty / almost_empty 波形。
6. overflow / underflow protection 波形。
7. overlapped read/write 波形。
8. pointer wrap 或 random stress log。
