Exclude voxels outside the mask in `porosity`

`porosity(im, mask=mask)` counts the voxels outside of the mask as solid, although the docstring says that they are excluded and that a mask has the same effect as labelling them with 2. `im` is multiplied by the mask, which turns the outside into 0, the value of the solid phase.

```python
import numpy as np
import porespy as ps

im = np.ones((100, 100), bool)
im[:, ::2] = False  # half of the voxels are void
mask = ps.generators.cylindrical_plug([100, 100]).astype(bool)
ps.metrics.porosity(im, mask=mask)  # 0.393, now 0.502

labelled = im.astype(int)
labelled[~mask] = 2
ps.metrics.porosity(labelled)  # 0.502 before and after
```

#1025, which asked for the argument, defines the result as `(im == 1).sum()/mask.sum()`; it is now that value.

`fill_closed` and `fill_surface` also failed for every image that is not boolean, and for boolean images with a mask (the mask makes them integer). The arrays of pores to fill were integers then, so they selected rows by number instead of voxels, and NumPy raised `ValueError: object too deep for desired array` in `find_surface_pores`. The function now works on boolean images of the void and solid voxels inside the domain.

**Results that change:** only those with a `mask`, and calls that raised before. Boolean and integer images without a mask give the same porosity as before.

One choice to check: the pores are still found from their connections to the faces of the image, as documented, so a pore that is only open to the outside of a cylindrical core counts as closed. I added a sentence about it to the notes.

### Tests

- Two new tests (7 cases): a mask against the definition above and against labelling with 2, for `bool`, `int` and `uint8`; and filling with a mask or with labels. All 7 fail without the change.
- 3000 small random 2D and 3D images compared with a separate implementation based on `scipy.ndimage.label`: the 399 without mask and filling agree before and after, the 285 with a mask only were all wrong before, and all 3000 agree now.
- `test/unit` on Windows with Python 3.13: 1559 passed, 22 skipped. The modules that need OpenPNM were run separately. Without the change only the new cases fail (the OpenPNM modules were not repeated there). The example notebooks were not run.
- `ruff check` reports nothing for the two changed files.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
