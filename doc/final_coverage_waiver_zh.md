# async_fifo_32x64 覆盖率与 Waiver 说明（中文）

## 1. “waive 后 100%”的含义

“waive 后 100%”不是指所有语法分支都被仿真强行执行，而是指：

```text
有效覆盖率 = covered_items / (total_items - waived_items)
```

所有属于当前 32x64 FIFO 规格的有效功能必须覆盖；不属于当前规格、不可达、防御性代码、工具伪覆盖项或模拟层面无法验证的行为，可以在 review 后 waiver。

## 2. 可 waiver 项

| ID | 项目 | 原因 |
|---|---|---|
| WV-FIFO-001 | 参数合法性 `$fatal` 分支 | 当前配置固定合法，非法参数属于 elaboration/configuration error。 |
| WV-FIFO-002 | metastability 模拟行为 | RTL 仿真无法真实模拟模拟层亚稳态。 |
| WV-FIFO-003 | 非默认参数组合 | 当前实习交付固定 32-bit × 64-entry，不要求 parameter sweep。 |
| WV-FIFO-004 | TB failure path | `check()` fail branch 只在测试失败时执行，不属于 DUT 功能。 |
| WV-FIFO-005 | 工具伪覆盖项 | coverage 工具可能产生无实际运行意义的 bin，需要 annotated report review。 |

## 3. 不可 waiver 项

- reset 行为。
- 基本写读顺序。
- fill to full。
- drain to empty。
- `almost_full`。
- `almost_empty`。
- full 写阻止。
- empty 读阻止。
- full release。
- empty release。
- pointer wrap。
- overlapped read/write。
- random stress。
- scoreboard data integrity。

## 4. 最终声明模板

```text
Manual functional coverage: 16/16 = 100%.
Raw code coverage: see Verilator report.
Uncovered required legal-behavior items: none.
Waived items: parameter assertion fatal branches, analog metastability behavior, out-of-configuration parameter alternatives, TB failure paths, and reviewed tool artifacts.
Effective code coverage after waiver: 100%.
```
