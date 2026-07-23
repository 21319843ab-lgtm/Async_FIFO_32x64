# async_fifo_32x64 Coverage and Waiver Notes (English)

## 1. Meaning of "100% after waiver"

"100% after waiver" does not mean every syntactic branch is forced by simulation. It means:

```text
effective coverage = covered_items / (total_items - waived_items)
```

All meaningful features in the current 32x64 FIFO specification must be covered. Items that are out of scope, unreachable, defensive, tool artifacts, or not realistically modeled in RTL simulation can be waived after review.

## 2. Waivable Items

| ID | Item | Reason |
|---|---|---|
| WV-FIFO-001 | Parameter legality `$fatal` branches | Current configuration is legal; illegal parameters are elaboration/configuration errors. |
| WV-FIFO-002 | Metastability modeling | RTL simulation cannot model analog metastability. |
| WV-FIFO-003 | Non-default parameter combinations | Current delivery fixes 32-bit × 64-entry; no parameter sweep is required. |
| WV-FIFO-004 | Testbench failure paths | `check()` fail branches run only when tests fail; they are not DUT functionality. |
| WV-FIFO-005 | Tool artifacts | Coverage tools may generate bins with no meaningful runtime behavior; annotated reports should be reviewed. |

## 3. Items That Must Not Be Waived

- Reset behavior.
- Basic write/read ordering.
- Fill to full.
- Drain to empty.
- `almost_full`.
- `almost_empty`.
- Write blocked by full.
- Read blocked by empty.
- Full release.
- Empty release.
- Pointer wrap-around.
- Overlapped read/write.
- Random stress.
- Scoreboard data integrity.

## 4. Final Statement Template

```text
Manual functional coverage: 16/16 = 100%.
Raw code coverage: see Verilator report.
Uncovered required legal-behavior items: none.
Waived items: parameter assertion fatal branches, analog metastability behavior, out-of-configuration parameter alternatives, TB failure paths, and reviewed tool artifacts.
Effective code coverage after waiver: 100%.
```
