Fix image masks of float type masking too many vectors

A 0/1 image mask of a float type masks many vectors that are not inside it. With a 100x100 pixel mask as `static_mask`, `windef.piv` on the bundled `test1` images and default settings masks this many of the 2790 vectors:

| mask dtype | before | after |
|---|---|---|
| bool, uint8 | 144 | 144 |
| float32 | 571 | 144 |
| float64 | 2790 | 144 |

With float64, `u` is 0 everywhere in the saved file, and there is no warning.

`map_coordinates` interpolates with cubic splines by default. For float input, the result next to an edge of the mask, and in small amounts far from it, is not exactly 0, and `.astype(bool)` turns all of that into `True`. For bool and integer masks, the result is rounded to the input type first, which hides this.

This uses `order=0`, the nearest pixel, in `prepare_mask_on_grid` and in the three places in `windef.py` that do the same. The comment on `static_mask` asks for a boolean matrix, but the docstring of `prepare_mask_on_grid` also allows 1.

Existing results can change slightly for boolean masks as well: when the window centres lie between two pixels (odd window sizes), vectors at the edge of the mask can now be masked that were not before.

`openpiv/test`, after merging the current master: 394 passed, 4 skipped on Windows with Python 3.13. `test_package_version_matches_metadata` fails with and without this change, because I ran the tests without installing the package. Three of the four new cases (bool, float32 and float64) fail without the change; the bool case fails because of the edge effect described above.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
