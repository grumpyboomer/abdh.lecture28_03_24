The errors of `NXdata` are not propagated when only one of two groups has them. With `a` = [100 ± 10, 200 ± 20] and `b` = [10, 10] without errors:

| | signal | errors before | errors now |
|---|---|---|---|
| `a / 10` | [10, 20] | [1, 2] | [1, 2] |
| `a / b` | [10, 20] | **[10, 20]** | [1, 2] |
| `a * b` | [1000, 2000] | **[10, 20]** | [100, 200] |
| `b * a` | [1000, 2000] | **none** | [100, 200] |
| `b + a` | [110, 210] | **none** | [10, 20] |

So data that are normalized by a group without errors, for example, kept the errors they had before the normalization.

A group without errors is now treated as exact, like a number or array already is. If only one group has errors, `*` and `/` scale them with the other signal, and `+` and `-` keep them, whichever group comes first. The formulas for two groups with errors are unchanged.

I also take the absolute value when errors are scaled: `data * -1`, or dividing by a group with a negative signal, gave negative errors.

Weights are not changed here.

Tests: 4 of the 5 new test cases fail without the change. The full test suite passes (204, on Windows with Python 3.13) and `ruff check` is clean. I also compared 1200 random operations with `np.hypot` of the expected terms: 542 had wrong or missing errors before, none now.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
