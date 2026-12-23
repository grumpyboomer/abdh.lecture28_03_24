Fix removing UDF directories with non-ASCII names

`rm_directory()` cannot remove a UDF directory if its name has a non-ASCII character:

```python
import pycdlib

iso = pycdlib.PyCdlib()
iso.new(udf='2.60')
iso.add_directory('/DIR1', udf_path='/café')
iso.rm_directory('/DIR1', udf_path='/café')
# PyCdlibInvalidInput: Cannot find file to remove
```

The ISO9660 directory has already been removed at that point, so the two trees no longer match.

File Identifier Descriptors are stored under their latin-1 or UTF-16 identifier, but `rm_directory()` looked them up with the UTF-8 name from the path. The two are only equal for ASCII names. It now finds the descriptor with `find_file_ident_desc_by_name()`, which handles the encodings, and removes it by its own identifier, as `rm_hard_link()` already does.

Testing (Windows, Python 3.13):
- The new test covers a latin-1 and a UTF-16 name, before and after reopening the ISO. All 4 cases fail without the fix and pass with it.
- Full test suite with the fix: 1776 passed, 398 failed, 23 errors, 50 skipped. The tests that do not pass also do not pass without the fix, except for one temporary-directory error that moved between two tests that use neither UDF nor `rm_directory()`. Those I looked at need `genisoimage`, which is not available here, or hit Windows limits, so please rely on CI for them.
- flake8 is clean. mypy reports the same single error with and without the change (a Windows-only type in `pycdlib.py`).

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
