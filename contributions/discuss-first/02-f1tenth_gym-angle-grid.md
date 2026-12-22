# Trace scan beams at the nearest precomputed angle

The angle table contains both 0 and 2*pi, so its spacing does not match the index computation, and indexes are truncated. Together the traced angle is off by up to 0.175 degrees.

Drop the duplicate endpoint and round to the nearest index. For the default table the maximum error is 0.085 degrees. Mean squared error against the legacy C++ scans improves slightly (Berlin 0.8621 to 0.8601, Skirk 1.7048 to 1.7025).

This changes simulated scans slightly, so recorded baselines may need updating.

Ran the new test, `dynamics_test` and `collision_checks` on Python 3.9 with gym 0.19.0 and NumPy 1.22.0, plus a short two-car run on the bundled Berlin map. `collision_checks.test_fps` misses its speed threshold on my machine with and without this change.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
