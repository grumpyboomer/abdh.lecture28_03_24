# Do not share live arrays through observations and reset poses

`F110Env.step` returns its internal lap arrays, so `lap_times` and `lap_counts` in a stored observation change on later steps. Similarly, `reset` keeps views of the caller's `poses` array, so reusing that buffer moves the start line used for lap detection.

Copy the arrays in both places. The lap state is now updated before the copy, so returned values are the same as before.

Ran the new test, `dynamics_test` and `collision_checks` on Python 3.9 with gym 0.19.0 and NumPy 1.22.0, plus a short two-car run on the bundled Berlin map. `collision_checks.test_fps` misses its speed threshold on my machine with and without this change.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
