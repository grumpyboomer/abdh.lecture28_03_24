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

Testing (Windows, Python 3.13, on master 34617ab):
- The new test covers a latin-1 and a UTF-16 name. Both cases fail without the fix and pass with it.
- Full test suite with the fix: 1788 passed, 442 skipped. The skipped tests include ones that need tools that are not available here, so please rely on CI for them.
- `flake8 --ignore=E501,E266` on `pycdlib.py` reports the same single finding with and without the change. mypy could not be run here (a local path-length problem).

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
