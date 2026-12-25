## Description of the changes

`FloatObject` is written with `str()` of a `Decimal`, which uses an exponent for values below 1e-6. PDF numbers can't have one, so the file can't be read again, not even by pyHanko:

```python
from io import BytesIO
from pyhanko.pdf_utils import generic, writer
from pyhanko.pdf_utils.reader import PdfFileReader
from pyhanko_testing_commons.test_data.samples import MINIMAL

w = writer.copy_into_new_writer(PdfFileReader(BytesIO(MINIMAL)))
w.root['/Test'] = generic.ArrayObject([generic.FloatObject('0.0000001')])
out = BytesIO()
w.write(out)
PdfFileReader(out).root['/Test']
# PdfReadError: Unexpected byte 'b'E'' at position ...
```

This also happens with a valid input file: a `/Matrix` with `0.0000001` in it becomes `1E-7` when the file is copied with `copy_into_new_writer`, or when that object is rewritten in an incremental update.

| value | master | this PR |
|---|---|---|
| `0.0000001` | `1E-7` | `0.0000001` |
| `6.123233995736766e-17` (`cos(pi/2)`) | `6.123233995736766E-17` | `0.00000000000000006123233995736766` |
| `1e30` | `decimal.InvalidOperation` | `1` and 30 zeros |

The last row is the other branch of the same method: `quantize()` fails for whole numbers of more than 28 digits.

## Caveats

 - `repr()` of a `FloatObject` changes in the same way, as it is what gets written.
 - Negative zero is now written as `0` instead of `-0`.

## Checklist

 - [x] I have read the project's CoC and contribution guidelines.
 - [x] I understand and agree to the terms in the [Developer Certificate of Origin](https://developercertificate.org/) as applied to this contribution.
 - [x] All new code in this PR has full test coverage.

### For bug fixes (delete if not applicable)

 - [x] My changes do not affect any public API or CLI semantics.
 - [x] My PR adds regression tests (i.e. tests that fail if the bug fix is _not_ applied).
 - [x] All new code in this PR has full test coverage.

## Additional comments

6 of the 8 new test cases fail without the fix. The `pyhanko` tests give 2010 passed, 72 skipped and 4 failed on Windows; the same 4 tests in `test_trusted_list.py` fail without the change (XML validation of `X509SerialNumber`). I also wrote and read back 50000 random values: 6755 came back wrong and 3099 raised an error before, none do now.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
