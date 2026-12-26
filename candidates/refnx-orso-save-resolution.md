BUG: don't modify ORSO data when loading an OrsoDataset

`OrsoDataset` converts the resolution from SD to FWHM (and Q from 1/nm to 1/angstrom) when it is loaded. This is done in-place on `self.orso[0].data[:, :4].T`, which is a view, so the values held by the ORSO dataset are changed as well. `OrsoDataset.save` then writes the converted numbers under the original column description.

As a result the `sQz` column grows by a factor of 2.3548 each time a file is loaded and saved, e.g. after `update_model`. With `Ni_example.ort` from refnx-testdata:

```python
ds = OrsoDataset("Ni_example.ort")
ds.save("resaved.ort")
OrsoDataset("resaved.ort").x_err / ds.x_err   # 2.3548 everywhere, should be 1
```

For a file in 1/nm, Q is also divided by 10 on each load/save. In addition, making an `OrsoDataset` twice from the same orsopy object gives two different resolutions.

The fix does the conversion on a copy. The new test checks for both Q units that the orsopy object is unchanged, and that `x`, `x_err` and the file contents survive saving and reloading. It fails without the fix.

Files that have already been re-saved with a previous version keep the wrong resolution.

Tests (Windows, Python 3.13, compiled modules from the 0.1.68 wheel): 368 passed, 19 skipped (optional packages such as jax are not installed here); the Qt app tests were not run. `ruff check` and `black --check` are clean for `refnx/dataset`.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
