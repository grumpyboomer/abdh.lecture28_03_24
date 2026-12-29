`scale_urdf()` (`scale-urdf`) scales origins and geometry, but the values of a prismatic joint are lengths too and stay as they were. With `--scale 0.5`, a gripper with `<limit lower="0" upper="0.04"/>` still travels 0.04 m, twice as far as the halved geometry allows.

This scales, for prismatic joints:
- `<limit lower upper>` and the soft limits of `<safety_controller>`
- the `<mimic offset>` when the following joint is prismatic
- the `<mimic multiplier>` when exactly one of the two joints is prismatic (a revolute joint keeps its angle for the scaled travel)

`velocity` and `effort` limits are left as they are, since they describe the actuator; if you want the velocity of prismatic joints scaled too, I can add it.

Checks, on Windows with Python 3.13:
- the new test fails without the change and passes with it
- `tests/skrobot_tests/urdf_tests`, `test_transform_urdf.py` and `test_console_scripts.py`: 314 passed, 19 skipped, 3 failed; the same 3 fail without the change
- `ruff check` and `flake8` on the two files are clean
- the rest of the test suite was not run

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
