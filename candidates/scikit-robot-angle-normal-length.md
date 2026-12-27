Accept normal vectors of any length in the oriented angle functions

`counter_clockwise_angle_between_vectors()` and `clockwise_angle_between_vectors()` return a wrong angle if the given `normal_vector` is not of unit length. The angle is computed as `arctan2(normal · (v1 × v2), v1 · v2)`, so the length of the normal scales only the first argument:

```python
>>> v1, v2 = [1, 0, 0], [np.cos(np.pi / 6), 0.5, 0]     # 30 degrees apart
>>> np.rad2deg(counter_clockwise_angle_between_vectors(v1, v2, [0, 0, 1]))
30.0
>>> np.rad2deg(counter_clockwise_angle_between_vectors(v1, v2, [0, 0, 2]))
49.1
```

There is no error, and the docstring only asks for the "base plane's normal vector", so a normal taken from a cross product gives wrong results silently.

The normal vector is now normalized in both functions, as was already done for the default normal. Results for unit normals do not change.

Tests: a new parametrized test compares both functions with known angles for normals of length 2, 0.1 and 5; its 6 cases fail without the change. `tests/skrobot_tests/coordinates_tests` passes (160 passed, Windows, Python 3.13); the rest of the suite was not run. ruff is clean, and flake8 reports nothing for the two files.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
