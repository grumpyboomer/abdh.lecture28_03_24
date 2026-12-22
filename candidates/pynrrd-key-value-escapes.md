Escape backslashes and newlines in key/value pairs

Teem writes a backslash and a newline in a key/value pair as `\\` and `\n`, and converts them back when reading (`nrrd__WriteEscaped` in `keyvalue.c`, `airUnescape` in `rnParse_keyvalue`). pynrrd does neither, so:

- a value with a blank line ends the header early, and the data is read from the wrong position without an error;
- a value with a single newline gives a file that cannot be read, or adds header fields;
- keys and values with backslashes or newlines change when files are exchanged with Teem-based software such as ITK.

```python
import io, numpy as np, nrrd

fh = io.BytesIO()
nrrd.write(fh, np.arange(4, dtype=np.uint8), {'note': 'one\n\ntwo', 'encoding': 'raw'})
fh.seek(0)
header = nrrd.read_header(fh)
print(header['note'], nrrd.read_data(header, fh))   # one [116 119 111  10]
```

This PR escapes and unescapes key/value pairs in the same way. Newlines in ordinary fields such as `content` have no escape; Teem replaces them with spaces there, and now pynrrd does too.

**Behaviour change:** files written by earlier pynrrd versions contain unescaped backslashes. In their key/value pairs, `\n` (as in `C:\new`) is now read as a newline and `\\` as one backslash, as Teem already reads them. Other backslashes stay as they are.

Checks (Windows, Python 3.13):

- Test suite passes. The new tests fail without the change, except `test_other_backslashes`, which guards existing behaviour.
- Exchanged `C:\new\data`, `one\ntwo` and `one\n\ntwo` with SimpleITK 2.6.0 in both directions: values and data are equal with this change; without it every value differs or the file cannot be read.
- flake8, isort and pyupgrade are clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
