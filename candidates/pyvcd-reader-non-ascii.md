fix: read non-ASCII text and string values

The reader stops with `UnicodeDecodeError` at any non-ASCII character in a comment, date, version, attribute or string value, although `VCDWriter` accepts them:

```python
import io
from vcd import VCDWriter
from vcd.reader import tokenize

out = io.StringIO()
with VCDWriter(out, date="", comment="5 µs pulse") as writer:
    var = writer.register_var("top", "msg", "string")
    writer.change(var, 1, "café")
list(tokenize(io.BytesIO(out.getvalue().encode())))
# UnicodeDecodeError: 'ascii' codec can't decode byte 0xc2 in position 2
```

Files of other tools are affected in the same way, for example by a localized `$date` or a `®` in `$version`, and because `tokenize()` is a generator, nothing after that point can be read.

This text is now decoded as UTF-8. The format does not name an encoding, so bytes that are not valid UTF-8 (a Latin-1 file, for instance) do not raise either. They are kept as `\xNN`, the escape form that string values already use. An invalid real value with such characters now raises the intended `VCDParseError`. Names and identifier codes are unchanged: they still have to be printable ASCII.

11 new test cases, which all fail on `fd91125`. With the fix all 751 tests pass (Python 3.13 on Windows), and ruff, basedpyright and mypy (for the Linux platform) are clean. I did not check output of a particular simulator.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
