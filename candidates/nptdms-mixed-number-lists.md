Keep decimals when writing lists that start with an int

If channel data is a Python list and its first value is an `int`, the whole list is written with an integer type. The decimals of the other values are lost without an error:

```python
from nptdms import ChannelObject, TdmsFile, TdmsWriter

with TdmsWriter("out.tdms") as w:
    w.write_segment([ChannelObject("group", "channel", [0, 0.1, 0.2])])
print(TdmsFile.read("out.tdms")["group"]["channel"][:])  # [0 0 0], int8
```

`[0.1, 0, 0.2]` is written correctly as float64, and so is the equivalent numpy array.

`_infer_dtype` only looks at the first value to decide that a list holds integers. With this change it uses float64 when the list also has other real numbers. Lists of only integers (or booleans) get the same type as before, and lists that raise a `TypeError` today, such as `[1, None]`, still do.

The new test has five lists and fails on master for each. `pytest` (773 passed) and `pycodestyle --max-line-length=120 nptdms` (clean) were run on Windows with Python 3.13 and numpy 2.5.5; tox and other platforms were not.

#394 changes the integer branches of the same function and does not cover this. If it is merged first, I will rebase.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
