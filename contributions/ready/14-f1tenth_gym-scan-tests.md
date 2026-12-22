# Fix map paths in scan_sim tests

All three tests in `scan_sim.py` fail with `FileNotFoundError`, because they look for the maps outside of the package. Point them to `envs/maps`. They pass from the `unittest` directory with `MPLBACKEND=agg`.

Ran `dynamics_test` and `collision_checks` on Python 3.9 with gym 0.19.0 and NumPy 1.22.0, plus a short two-car run on the bundled Berlin map. `collision_checks.test_fps` misses its speed threshold on my machine with and without this change.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
