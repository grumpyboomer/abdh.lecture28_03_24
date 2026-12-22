Fix strings with a backslash before a quote

A string that ends in a backslash, such as a Windows directory, is written without a closing quote, and f90nml cannot read the file back:

```python
import sys, f90nml
f90nml.write({"g": {"s": "C:\\data\\"}}, sys.stdout)   # s = 'C:\data\''
```

A backslash before a quote inside a string adds quotes: `say \"hi\"` is read back as `say \""hi\""`.

`_f90str` replaced the escape sequences of `repr()` one after the other, so the second half of an escaped backslash plus the next quote was taken for an escaped quote. They are now replaced in a single pass. Other escape sequences, such as `\n`, are written as before.

20,000 random strings of backslashes, quotes and other characters were written and read back: 2382 failed before the change, none after.

`tests/test_f90nml.py`: 161 passed on Windows with Python 3.13; the new test fails without the change. `pycodestyle f90nml` reports the same 7 existing lines before and after.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
