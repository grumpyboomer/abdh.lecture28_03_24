Show one folding profile row per step of the pH window

`--window MIN MAX STEP` prints the wrong rows of the folding profile unless the step is 1. The rows are chosen with `ph % step < 0.05 or ph % step > 0.95`, and the second limit only makes sense for a step of 1. For example `propka3 -w 0 14 2 1HPX.pdb`:

```
  0.00     -1.18
  1.00     -1.39
  1.10     -1.45
  ...
  1.90     -2.60
  2.00     -2.87
  3.00     -7.10
  3.10     -7.61
```

Three related cases were also wrong:

- `-g 0 14 0.01` printed about ten rows around each step, because the limits assume a grid step of 0.1.
- `-w 1 7 2` counted the steps from pH 0 instead of from the start of the window.
- `-w 0.1 0.4 0.1` left out pH 0.1, because a rounded `Decimal` was compared with a float.

Now one row is shown for each step, counted from the start of the window: the grid point nearest to it.

**Checks**

- New `tests/test_folding_profile_window.py`: 4 of its 8 cases fail without the change, the other 4 record behaviour that stays the same.
- Full test suite: 79 passed (Windows, Python 3.13). mypy and the flake8 error check are clean.
- 1500 random windows and grids agree with an independent calculation (1407 differed before).
- With the default options the `.pka` files of 1HPX, 4DFR, 3SGB, 1FTJ-Chain-A and conf-alt-AB are identical before and after.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
