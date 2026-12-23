Fix writing a reopened Rock Ridge ISO after adding a long name

Adding a file with a long Rock Ridge name to an ISO that was opened, rather than created, makes the write fail:

```python
import io, pycdlib

iso = pycdlib.PyCdlib()
iso.new(rock_ridge='1.09')
out = io.BytesIO()
iso.write_fp(out)

iso = pycdlib.PyCdlib()
iso.open_fp(out)
iso.add_fp(io.BytesIO(b'foo\n'), 4, '/FOO.;1', rr_name='a'*200)
iso.write_fp(io.BytesIO())
# PyCdlibInternalError: Assigned an extent beyond the ISO (27 > 26)
```

With `udf='2.60'` there is no error, but the ISO that is written cannot be opened again (`PyCdlibInvalidISO: Invalid RR version 0!`).

When an ISO is parsed, the `ER` area of the root directory record is tracked in a Continuation Block, so the Continuation Entry of the new file is placed in the same block. `_reshuffle_extents()` then gives that block one extent, and gives the `ER` area another one that was never added to the space size. The CE record of the root also points to that second extent, while the `ER` data is written to the first. With UDF the space size is recalculated afterwards, which hides the problem.

With this change the `ER` area uses the extent of its block when it has one. ISOs made with `new()` do not track the `ER` area in a block and are laid out as before.

Testing (Windows, Python 3.13):
- The new test covers Rock Ridge 1.09, 1.10 and 1.12, with and without UDF. All 6 cases fail without the fix and pass with it.
- Full test suite, run in parallel: 1778 passed with the fix, 1771 without it. Besides the 6 new cases, one date test had a setup error in the run without the fix; alone it passes with and without it. The same 404 other tests fail or have errors in both runs, and 50 are skipped. Those I looked at need `genisoimage`, which is not available here, or hit Windows limits, so please rely on CI for them.
- flake8 is clean. mypy reports the same single error with and without the change (a Windows-only type in `pycdlib.py`).
- Random add, remove, write and reopen sequences with ISO9660, Rock Ridge, Joliet and UDF hit these two errors often before the change, and not at all in about 8800 sequences after it.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
