Write AC raw files that can be read back

With the default settings, AC data written with `RawWrite` is read back mixed up:

```python
import numpy as np
from spicelib import RawRead, RawWrite, Trace

freq = np.array([1, 10, 100, 1000], dtype=complex)
raw = RawWrite(numtype='complex', plot_name='AC Analysis')
raw.add_trace(Trace('frequency', freq, numerical_type='complex'))
raw.add_trace(Trace('V(out)', freq * (1 + 2j), numerical_type='complex'))
raw.save('ac.raw')
print(RawRead('ac.raw').get_axis())  # 1, 1+2j, 10, 10+20j instead of 1, 10, 100, 1000
```

`save()` never writes complex data in fast access order, but the header still got the `fastaccess` flag, which is on by default. The flag is now only written if the data really is in that order.

Without `plot_name` the same example raised `TypeError: argument of type 'NoneType' is not iterable`, before it could set the name to "AC Analysis". This is fixed as well.

`PI_filter_rewritten_fast.raw` had the wrong flag, so I regenerated it.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
