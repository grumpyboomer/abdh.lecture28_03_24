Compute box distances correctly for penetrating spheres and capsules

`sphere_box_distance()` and `capsule_box_distance()` report wrong values as soon as the geometry goes into the box:

```python
box = Box(center=np.zeros(3), half_extents=np.ones(3), rotation=None)
collision_distance(Sphere(center=np.zeros(3), radius=0.1), box)
# -0.09999, expected -1.1
collision_distance(Capsule(p1=np.array([-3., 0.5, 0.]), p2=np.array([3., 0.5, 0.]), radius=0.1), box)
# -0.09999, expected -0.6
```

- For points inside the box the result was about `-radius` however deep they were, so the gradient there was zero. The inside branch of `capsule_box_distance()` was never taken, because `sqrt(0 + 1e-10)` is not smaller than `1e-5`.
- `capsule_box_distance()` made a single refinement step to find the closest point of the axis, so it could also report a colliding capsule as free. Of 4000 random capsules, 1269 collide and 67 of these had a positive distance. The largest error was 0.77 (box half extents up to 1).

The signed distance to a box is convex, so its minimum along the capsule axis is at one of a few parameters which can be computed directly (ends, face plane crossings, equal face distances, stationary points outside). This uses no iteration or branching, so it works with numpy and `jax.numpy`, also under `jit`. A single capsule-box call with numpy takes about 0.25 ms here, 0.09 ms before.

Checks on Windows, Python 3.13:

- Against dense sampling of the axis (the 4000 capsules above), the largest difference is now 7e-6, from the existing `1e-10` smoothing.
- With jax 0.12.2 in float64: same values as numpy, and 6000 gradient components match finite differences.
- `tests/skrobot_tests/collision_tests` and `planner_tests/test_swept_sphere.py`: 21 passed, 20 skipped. 4 of the 6 new tests fail without the change. The rest of the test suite was not run.
- `ruff check .` passes, `flake8` is clean on the changed files.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
