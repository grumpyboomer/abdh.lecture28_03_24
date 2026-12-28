Read big-endian ERDAS/Lan data in the file's byte order

`erdas.open()` detects a big-endian Lan file from its header, but then chooses the byte order of the pixel data from the machine (`if spy.byte_order != 0`) rather than from the file. On a little-endian machine, every 16-bit pixel of a big-endian file is read byte-swapped, without any warning:

```python
img = erdas.open('big_endian.lan')   # file holds 0, 1, 2, 3
img.read_pixel(0, 0)                 # [0, 256, 512, 768]
```

The dtype is now swapped when the file's byte order differs from the machine's, as `envi.gen_params` does.

`test_byte_order_guess_retry` wrote a big-endian header followed by native (little-endian) data, so it passed with the old code. The test helper now writes the data in the same byte order as the header, and the test also checks `load()`. It fails without the fix.

Tested on Windows, Python 3.13, with the sample data: 2019 passed, 3 skipped, 3 failed. The three failures are in `test_graphics.py` (saving/reading images with Pillow) and also occur without this change. flake8 (the CI's error selection) is clean on the two files. I had no real big-endian Lan file, only synthetic ones.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
