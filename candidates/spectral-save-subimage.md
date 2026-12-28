Save SubImage objects with envi.save_image

`envi.save_image()` and `envi.save_classification()` crash on a `SubImage`, including the tiles returned by `tile_image`:

```python
img = envi.open('image.hdr')
envi.save_image('tile.hdr', SubImage(img, (0, 2), (1, 3)))
# AttributeError: 'SubImage' object has no attribute 'using_memmap'
```

`SubImage` is a `SpyFile` subclass but has no memmap of its own, and its `load()` does not support `scale=False`. The data are now taken from the parent image (through nested sub-images), so that, as for a whole image, they are saved unscaled in the original data type with the reflectance scale factor in the header. With a memmap only the selected region is read; without one the parent is loaded first.

Since the sub-image starts at another pixel, the reference pixel in `map info` is moved by the row and column offsets; otherwise the saved file would be georeferenced at the parent's corner. `geo points`, `x start` and `y start` are copied unchanged.

The new test (with and without a memmap, nested sub-image) fails without the fix. I also saved every tile of BIL, BSQ and BIP files in both byte orders and compared them with the tiles. Tested on Windows, Python 3.13, with the sample data: 2021 passed, 3 skipped, 3 failed. The three failures are in `test_graphics.py` (Pillow) and also occur without this change. flake8 (the CI's error selection) is clean on the two files.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
