Keep class names and colors in envi.save_classification

`envi.save_classification` replaces the class names and colors of an ENVI classification image with the defaults. Opening a classification file and saving it again, for example to change the interleave, turns "Corn" into "Class 1" and gives it another color.

## Reproduction

```python
import numpy as np
import spectral as spy

classes = np.array([[0, 1], [2, 1]], dtype=np.uint8)
spy.envi.save_classification('a.hdr', classes,
                             class_names=['Background', 'Corn', 'Soybeans'],
                             class_colors=[(0, 0, 0), (255, 200, 10), (20, 120, 30)])
spy.envi.save_classification('b.hdr', spy.envi.open('a.hdr'))
print(spy.envi.open('b.hdr').metadata['class names'])
```

Expected: `['Background', 'Corn', 'Soybeans']`

Actual on develop (e2a480a): `['Unclassified', 'Class 1', 'Class 2']`, and the colors in `class lookup` are the default ones. The result is the same with `metadata=img.metadata`.

Cause: the function looks for `class_names` and `class_colors` in the metadata, but the ENVI header keys are `class names` and `class lookup`.

There is a second defect in the same lines. The number of classes is the maximum of the data after its bytes were swapped, so it is wrong when `byteorder` is not the native one. The example above as `int16` with `byteorder='big'` is written with 513 classes on a little endian computer. As `int32` it did not finish in 50 seconds, because names for millions of classes are created. A `uint8` image that contains class 255 is written with 0 classes, because the maximum plus one wraps.

## Change

- `class names` and `class lookup` from the metadata are used if the keywords are not given and they cover all classes in the data. Otherwise the defaults are written, as before.
- When the byte order changes, the dtype is swapped together with the bytes, so the array keeps its values and the maximum is right. The bytes written are the same. The maximum is converted to `int` before 1 is added.
- The docstring describes this.

One thing that behaves differently: a `class_names` or `class_colors` key (with underscore) in the `metadata` dict is no longer used for the names and colors. The keyword arguments of that name work as before.

## Validation

- New tests in `test_envi.py` for the names and colors, for metadata with too few classes, for both byte orders, and for class 255 in `uint8`. Four of the six cases fail on develop; the other two cover behavior that stays the same.
- `pytest spectral/tests` with the sample data, on Windows with Python 3.13: 1993 passed, 2 skipped. Develop: 1988 passed, 2 skipped. The class 255 test was added after that; `test_envi.py` alone then gave 28 passed. Older Python versions were not run.
- 88 random images saved with `save_image` (two interleaves, both byte orders, all supported data types): the files are identical to those written by develop.
- 80 random classification images saved, opened and saved again with the other byte order: names, colors, number of classes and data are right in all of them.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
