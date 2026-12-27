Fix orientation and area of closed polylines

Several methods of closed polylines give wrong results:

- `is_clockwise()` only looks at the first segment as seen from the mean of the points. For concave polylines that can be the wrong way round, and the answer depends on which point comes first.
- `is_convex()` stores an `is_clockwise` value that ignores the handedness of the crs. With a `northing easting` crs, calling `is_convex()` first therefore reverses the result of `is_clockwise()`.
- `segment_normal()` relies on these, so its "outward" normals point inwards in the same cases, and for every convex polyline in a `northing easting` crs if `is_convex()` was not called before.
- `area()` of a convex polyline includes differences in z, although it is documented as the area in the xy plane.

`tri.voronoi()` is affected too. With a `northing easting` crs and a clockwise area of interest, it either returned cells that do not fill the area, or failed its `is_clockwise()` assertion if `is_convex()` had been called.

All of these now use the signed area in the xy plane. `voronoi()` works on the xy values, so it needs their order rather than the order seen from above; it now accepts both directions and reverses a copy where needed, instead of asserting.

Two things to know when reviewing:

- An `is_clockwise` value already stored in the extra metadata of a saved model is still trusted by default, as before.
- The approximate area of concave polylines is unchanged.

Tests: the full suite on Windows with Python 3.13 gives 1298 passed, 1 skipped and 8 failed. The same 8 fail on master (6 in `test_wellspec_keywords.py`, 2 resampling tests in `test_surface.py`). 34 of the new or extended test cases fail without the change. I also compared 3234 random simple polygons, in both axis orders, with their signed area: before, the direction was wrong for 77 of the 974 concave ones, now it is right for all. yapf and ruff are clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
