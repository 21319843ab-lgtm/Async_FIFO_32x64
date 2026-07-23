# async_fifo_32x64 Screenshot Checklist (English)

Recommended for the final report or presentation. Minimum: 8 screenshots. Recommended: 10 to 12 screenshots.

## A. Run Result Screenshots

1. **Icarus smoke test**
   - Command: `./run_iverilog.sh`
   - Capture the smoke PASS result.

2. **Icarus regression**
   - Command: `./run_iverilog_regression.sh`
   - Capture:

```text
FUNCTIONAL_COVERAGE: 16 / 16
FUNCTIONAL_COVERAGE_RESULT: PASS
ASYNC_FIFO_REGRESSION_PASS
```

3. **Verilator coverage summary**
   - Command: `./run_verilator_coverage.sh`
   - Capture line/toggle/branch/expr summary or final coverage report.

4. **clean.sh output**
   - Command: `./clean.sh`
   - Capture: `[CLEAN] done.`

## B. Waveform Screenshots

5. **Reset state**
   - Signals: `wr_rst_n`, `rd_rst_n`, `empty`, `almost_empty`, `full`.
   - Purpose: show FIFO is empty after reset.

6. **Basic write/read order**
   - Signals: `wr_en`, `wr_data`, `rd_en`, `rd_data`, scoreboard pass log.
   - Purpose: show FIFO ordering.

7. **Fill to full / almost_full**
   - Signals: `wr_en`, `full`, `almost_full`, write pointer.
   - Purpose: show almost-full and full flags.

8. **Drain to empty / almost_empty**
   - Signals: `rd_en`, `empty`, `almost_empty`, read pointer.
   - Purpose: show almost-empty and empty flags.

9. **Overflow protection**
   - Continue asserting `wr_en=1` while full.
   - Purpose: show no extra write is accepted.

10. **Underflow protection**
    - Continue asserting `rd_en=1` while empty.
    - Purpose: show no extra read is popped.

11. **Pointer wrap-around**
    - More than 64 accepted writes and reads.
    - Purpose: show safe pointer wrap-around.

12. **Overlapped read/write or random stress**
    - Both enables active in overlapping windows; scoreboard has no error.
    - Purpose: show correctness under asynchronous concurrent traffic.

## C. Document Screenshots

13. **Architecture or SPEC page**
    - Capture Gray pointer, 2FF synchronizer, and full/empty equations.

14. **Waiver page**
    - Capture waivable and non-waivable items.
