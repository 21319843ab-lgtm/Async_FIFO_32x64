# async_fifo_32x64 Final Verification Test Plan (English)

## 1. Verification Scope

DUT: `async_fifo`

Fixed configuration:

- Data width: 32 bits.
- FIFO depth: 64 entries.
- Write clock: `wr_clk`.
- Read clock: `rd_clk`.
- Status flags: `full`, `empty`, `almost_full`, `almost_empty`.
- Default `almost_full`: used entries >= 60.
- Default `almost_empty`: used entries <= 4.

The verification environment is a SystemVerilog direct testbench, not UVM.

## 2. Run Scripts

```bash
cd sim
./clean.sh
./run_iverilog.sh
./run_iverilog_regression.sh
./run_verilator_coverage.sh
```

## 3. Scoreboard Strategy

The testbench maintains a reference FIFO model:

- On `wr_en && !full`, push `wr_data` into the reference model.
- On `rd_en && !empty`, pop the oldest reference item and compare it with `rd_data`.
- While `full=1`, further writes must not change the reference model.
- While `empty=1`, further reads must not pop the reference model.
- The final checks cover data order, overflow protection, underflow protection, and final drain behavior.

## 4. Test Cases

| ID | Test | Purpose | Expected Result |
|---|---|---|---|
| T00 | Initial reset | Check reset flag state | `empty=1`, `almost_empty=1`, `full=0`. |
| T01 | Basic order | Write 16 words and read 16 words | FIFO order is preserved. |
| T02 | Fill to full | Write until 64 entries are occupied | `full=1`. |
| T03 | Overflow protection | Continue writing while full | No extra data is accepted. |
| T04 | Almost full | Approach full threshold | `almost_full=1`. |
| T05 | Full release | Read several words from full FIFO | `full` releases after synchronization latency. |
| T06 | Drain to empty | Read all stored words | `empty=1`. |
| T07 | Underflow protection | Continue reading while empty | No extra data is popped. |
| T08 | Almost empty | Approach empty threshold | `almost_empty=1`. |
| T09 | Overlapped read/write | Overlap read and write windows | Data order remains correct. |
| T10 | Pointer wrap | More than 64 accepted writes/reads | Pointers wrap safely. |
| T11 | Mid-test reset | Reset while traffic is active | FIFO returns to empty and old data is discarded. |
| T12 | Random stress | Random write/read enables | No mismatch; final drain succeeds. |

## 5. Functional Coverage Points

There are 16 manual coverage points:

1. initial reset.
2. mid reset.
3. basic order.
4. full assert.
5. empty assert.
6. almost full assert.
7. almost empty assert.
8. write blocked by full.
9. read blocked by empty.
10. full release after read.
11. empty release after write.
12. write pointer wrap.
13. read pointer wrap.
14. overlapped read/write enable.
15. random stress.
16. data integrity.

Expected output:

```text
FUNCTIONAL_COVERAGE: 16 / 16
FUNCTIONAL_COVERAGE_RESULT: PASS
ASYNC_FIFO_REGRESSION_PASS
```
