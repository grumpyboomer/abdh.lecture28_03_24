# Do not read the last map cell for points outside of the map

For points outside of the map, `xy_2_rc` returns `(-1, -1)`, which `distance_transform` uses as an index, reading the last cell of the map. If that cell is free space, rays continue outside of the map.

Return a distance of 0, so that rays end there. This makes the map border act as an obstacle. Would you prefer `max_range` instead?

Ran the new test, `dynamics_test` and `collision_checks` on Python 3.9 with gym 0.19.0 and NumPy 1.22.0, plus a short two-car run on the bundled Berlin map. `collision_checks.test_fps` misses its speed threshold on my machine with and without this change.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
