Keep the geometry when re-rooting URDFs with joints without origin or axis

`<origin>` and `<axis>` of a URDF joint are optional: they default to the identity and to `1 0 0`. `change_urdf_root_link()` does not fill in these defaults:

- A joint **on the path** to the new root without `<origin>`: `AttributeError: 'NoneType' object has no attribute 'get'`.
- A joint **off the path** without `<origin>`, attached to a link whose frame is moved: it is skipped, so its whole branch ends up in the wrong place, without a message.
- A revolute, continuous or prismatic joint on the path without `<axis>`: the axis is not negated, so the joint moves the wrong way for the same joint value.

Now the defaults of these joints are written out before anything is changed. Other joints and URDFs that already have both elements are handled as before.

**Checks** (Windows, Python 3.13)
- I extended `TestGeometricFidelity` with URDFs that lack the origin of one of the three joints, or the axis. All five cases fail without the change.
- I also re-rooted 900 random URDFs with 2 to 7 links and compared the poses of all visuals at random joint values. Before: 300 of 300 correct with all elements present; with 30% of the origins missing 134 crashed and 39 were wrong; with 40% of the axes missing 100 were wrong. Now all 900 are correct.
- `urdf_tests`, `test_module_assembly.py` and `test_console_scripts.py` pass except two tests that fail here without the change, too: `test_real_robot_neutral_poses` (needs the right to create symlinks) and `test_skr_command` (`skr` is not installed here). I did not run the rest of the test suite.
- ruff and flake8 are clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
