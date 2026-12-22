# Use each agent's own size for collision checks

`update_params(params, agent_idx)` can resize one agent, but `check_collision` uses the simulator's initial dimensions for all of them.

Use the dimensions of the agent being checked. This only concerns collisions between agents; the opponent shape used for scans is unchanged.

Ran the new test, `dynamics_test` and `collision_checks` on Python 3.9 with gym 0.19.0 and NumPy 1.22.0, plus a short two-car run on the bundled Berlin map. `collision_checks.test_fps` misses its speed threshold on my machine with and without this change.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
