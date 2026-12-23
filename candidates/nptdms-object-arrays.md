Write the values of object arrays, not their pointers

Channel data in a numpy array with dtype `object` is written as arbitrary numbers, without an error. The array's memory is copied to the file, and for an object array that memory holds pointers:

```python
import numpy as np
from nptdms import ChannelObject, TdmsFile, TdmsWriter

with TdmsWriter("out.tdms") as w:
    w.write_segment([ChannelObject("group", "channel", np.array([1.5, 2.5], dtype=object))])
print(TdmsFile.read("out.tdms")["group"]["channel"][:])  # e.g. [1.0179e-311 1.0179e-311]
```

pandas gives such arrays easily, for example a numeric column of a frame that was transposed or built from mixed rows. A plain list does it too when numpy cannot find a numeric type: `[0.5, None]`, or a list of `TdmsTimestamp`.

With this change:

- An object array (or list) of numbers is converted to a numeric array first.
- A number followed by something else, such as `[0.5, None]`, raises a `TypeError` in `ChannelObject`, before anything is written. I did not turn `None` into NaN, because that is a choice for the caller.
- Other object arrays with a fixed size type, such as a list of `TdmsTimestamp`, are written value by value.

Arrays of strings and datetimes are written as before. That includes a datetime followed by a number, which is still written without an error; I left that out of this change.

Tests: the 9 new cases fail on master and pass with the change. `pytest` (777 passed) and `pycodestyle --max-line-length=120 nptdms` (clean) were run on Windows with Python 3.13 and numpy 2.5.5; tox and other platforms were not. The suite also passes on Python 3.11 with numpy 2.0.0, there without pandas, h5py and scipy (705 passed, 2 skipped, `test_thermocouples.py` left out). I also wrote and read back 20,000 random object arrays of mixed number types. The values were the same up to the rounding numpy does when it needs float64 for a mix of types. The only errors were `OverflowError`s for Python integers of 2**63 and above together with negative ones.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
