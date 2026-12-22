Keep array indices in sorted output

`write(..., sort=True)` drops array indices, so the values end up in other elements:

```python
import sys, f90nml
nml = f90nml.reads("&g\n b(3:5) = 1, 2, 3\n t(2)%x = 7\n a = 0\n/\n")
f90nml.write(nml, sys.stdout, sort=True)
```

This writes `b = 1, 2, 3` and `t(1)%x = 7`. Without `sort`, it writes `b(3:5) = 1, 2, 3` and `t(2)%x = 7`.

To sort, `_write_nmlgrp` made a new `Namelist` from the items, and that one does not have the `start_index`, `positional` and `sliced_attrs` of the original. Now only the items are sorted, and the original group is still used for the indices.

`tests/test_f90nml.py`: 161 passed on Windows with Python 3.13; the new test fails without the change. `pycodestyle f90nml` reports the same 7 existing lines before and after.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
