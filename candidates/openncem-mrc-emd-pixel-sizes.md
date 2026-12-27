Fix mrc2emd with NumPy 2 and the pixel sizes of both MRC/EMD converters

`ncempy.io.mrc.mrc2emd()` always fails, because it uses `np.string_`, which was removed in NumPy 2 (required by `setup.py`). With that replaced, the pixel sizes were wrong in both directions:

- `mrc2emd()` built the axis vectors as `linspace(0, voxel * num - 1, num)`, so the step was not the voxel size: a 4 x 5 x 6 volume with voxels of 3, 2 and 0.5 Å got steps of 3.67, 2.25 and 0.4. The comment there says nanometers, but the values were not converted and the units were empty. The step is now the voxel size in nm, with the unit written, which is also what `emd2mrc()` expects.
- The names of the first and last dimension were swapped (the data is ordered z, y, x).
- `emd2mrc()` swapped the pixel sizes along x and y, visible for non-square pixels: 2 Å in y and 0.5 Å in x came out as 0.5 and 2.

Two choices to check:

- For files with the legacy FEI extended header, `fileMRC` sets the first voxel size to 1 as a placeholder for the tilt angles. There I write the image index without a unit, not 0.1 nm.
- `emd2mrc()` still writes 1 Å for the first dimension, as before, because it can be a tilt angle.

`mrc2emd()` now also accepts a `pathlib.Path`, like `mrcReader()`.

### Tests

I added three tests to `test_io_mrc.py`; all three fail without the fix. The whole suite passes on Windows with Python 3.13 and NumPy 2.5 (99 passed, 96 before). `python_titan/` and `tools/RingDiff/gui_ringdiff.py` use `np.string_` too; I left them alone, because I could not test them.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
