Fix wrapped negative pixels when reading TY1-compressed OXD images

`decTY1` chooses the type of the decompressed image from its maximum only. If the minimum does not fit that type, the negative pixels wrap around without any warning:

```python
import numpy, fabio
from fabio.OXDimage import OXDimage
OXDimage(data=numpy.array([[1, 2, -200, 4]])).write("neg.img")
print(fabio.open("neg.img").data)
```

On main this prints `[[ 1  2 56  4]]` (int8). Expected, and printed with this change: `[[   1    2 -200    4]]` (int16).

The type is now the smallest signed integer that holds both the minimum and the maximum. Images whose minimum already fitted keep their type.

This is the reading side of the problem; #681 fixed unsigned data in the writer.

Tests, on Windows with Python 3.13, with the Python files of main on top of the compiled 2026.6.0 wheel:
- The new test in `test_oxdimage.py` has 5 cases, 3 of them fail without the fix.
- 20000 random arrays through `compTY1` and `decTY1`: 8900 came back wrong before, none after.
- `ruff check src` passes.
- **Not tested:** the real OXD sample images. The server with the test images dropped my connections, so all tests that need a download failed here, with and without the change. Please rely on the CI for those.

I added a line to the changelog.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
