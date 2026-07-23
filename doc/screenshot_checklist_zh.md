# async_fifo_32x64 需要截图的内容清单（中文）

建议截图用于最终报告或答辩 PPT。最少 8 张，推荐 10~12 张。

## A. 运行结果截图

1. **Icarus smoke test**
   - 命令：`./run_iverilog.sh`
   - 需要截到 smoke PASS 结论。

2. **Icarus regression**
   - 命令：`./run_iverilog_regression.sh`
   - 需要截到：

```text
FUNCTIONAL_COVERAGE: 16 / 16
FUNCTIONAL_COVERAGE_RESULT: PASS
ASYNC_FIFO_REGRESSION_PASS
```

3. **Verilator coverage summary**
   - 命令：`./run_verilator_coverage.sh`
   - 需要截到 line/toggle/branch/expr summary 或最终 coverage report。

4. **clean.sh 清理脚本**
   - 命令：`./clean.sh`
   - 需要截到：`[CLEAN] done.`

## B. 波形截图

5. **Reset 状态**
   - 信号：`wr_rst_n`、`rd_rst_n`、`empty`、`almost_empty`、`full`。
   - 目的：证明复位后 FIFO 为空。

6. **Basic write/read order**
   - 信号：`wr_en`、`wr_data`、`rd_en`、`rd_data`、scoreboard pass log。
   - 目的：证明 FIFO 顺序正确。

7. **Fill to full / almost_full**
   - 信号：`wr_en`、`full`、`almost_full`、写指针。
   - 目的：证明接近满和满标志。

8. **Drain to empty / almost_empty**
   - 信号：`rd_en`、`empty`、`almost_empty`、读指针。
   - 目的：证明接近空和空标志。

9. **Overflow protection**
   - 满后继续 `wr_en=1`。
   - 目的：证明满时不接受额外写。

10. **Underflow protection**
    - 空后继续 `rd_en=1`。
    - 目的：证明空时不弹出额外数据。

11. **Pointer wrap-around**
    - 超过 64 次 accepted write/read。
    - 目的：证明指针回绕安全。

12. **Overlapped read/write 或 random stress**
    - 信号：两侧 enable 同时活跃、scoreboard 无错误。
    - 目的：证明异步并发场景正确。

## C. 文档截图

13. **架构图或 SPEC 页面**
    - 截 Gray pointer、2FF synchronizer、full/empty 判断公式。

14. **Waiver 页面**
    - 截不可 waive 项和可 waive 项说明。
