# Use the LiDAR position when scanning opponents

#144 moved the origin of map rays to the LiDAR position, but `ray_cast_agents` still casts from the vehicle's reference point. With `lidar_dist=0.4`, a car whose near edge is 4 m from the reference point is reported at 4 m instead of 3.6 m.

Use one helper for the sensor pose in both places. Nothing changes for the default `lidar_dist=0`. The test covers a zero offset and an offset at two headings.

Ran the new test, `dynamics_test` and `collision_checks` on Python 3.9 with gym 0.19.0 and NumPy 1.22.0, plus a short two-car run on the bundled Berlin map. `collision_checks.test_fps` misses its speed threshold on my machine with and without this change.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
