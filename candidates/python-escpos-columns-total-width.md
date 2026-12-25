fix: keep software_columns() within the total width

### Description

With a single total width, `software_columns()` rounds the column size to the nearest integer. When that rounds up, the row gets wider than the paper and the printer wraps every line:

```python
p.software_columns(["Item", "Qty", "Price"], widths=32, align="right")  # 3 * 11 = 33 characters
```

This happens with column counts from the printer profiles: 3 columns on 32 or 44 characters per line, 5 columns on 48, 4 columns on 54. The examples pass `p.profile.get_columns(font)` in the same way.

The column size is now rounded down. All columns still have the same size, and widths that divide evenly give the same output as before. A total width smaller than the number of columns now raises the `ValueError` of `textwrap` in all cases; before, some of them (such as 2 characters for 3 columns) printed a row that was too wide.

The second commit adds me to `AUTHORS`, as `CONTRIBUTING.rst` asks. I added the line by hand, in the order of the script.

### Tested with

No printer, only the `Dummy` printer on Windows with Python 3.13. The new test has 4 cases; the two where the old code rounded up (32/3 and 48/5) fail without the fix. The rest of the suite gives the same result with and without the change: 5 CLI tests fail because I ran from the source tree without installing the command, and the 9 `Win32Raw` tests stop with an error here. `ruff check` passes for `src`.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
