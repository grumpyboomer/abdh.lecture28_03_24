Fix surface points of a moved UnionSDF and the bounds of GridSDF

## Problem

**1. `UnionSDF.surface_points()` loses points after the union was moved.** `_surface_points()` collects points in the frame of the union and passes them to `on_surface()`, which expects world coordinates. The pose of the union is then applied a second time, so most or all of the points are dropped:

```python
box = BoxSDF([0.2, 0.2, 0.2])
sphere = SphereSDF(0.1)
sphere.translate([0.5, 0, 0])
u = UnionSDF([box, sphere])
len(u.surface_points(1000)[0])   # 1000
u.translate([1.0, 0, 0])
len(u.surface_points(1000)[0])   # 0, expected 1000
```

After moving it by only 0.05 m, 279 points were left, and their returned distances were wrong by up to 0.0019.

**2. `GridSDF.is_out_of_bounds()` accepts points up to one cell outside of the grid.** It compares with the number of grid points `n`, but `n` points span `n - 1` cells. For a grid from -0.5 to 0.5 with a resolution of 0.1, `z = 0.55` is reported as in bounds, although the signed distance there is `inf`.

## Change

- `UnionSDF._surface_points()` evaluates the distances in its own frame.
- `GridSDF.is_out_of_bounds()` uses the last grid point as the upper bound, like the interpolator does.

A union that was not moved gives the same results as before.

## Tests

Two new tests, both fail without the change: the surface points of a moved and rotated union, and `is_out_of_bounds()` compared with the signed distance on both sides of all six faces of a grid.

On Windows with Python 3.13: `test_sdf.py` 26 passed, `collision_tests` 10 passed and 20 skipped, `planner_tests` 60 passed and 36 skipped. `ruff check .` is clean, and `flake8` for the two changed files. I did not run the rest of the test suite.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
