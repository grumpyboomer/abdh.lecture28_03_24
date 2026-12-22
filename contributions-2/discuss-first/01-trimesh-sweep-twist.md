# Add minimize_twist to sweep_polygon

Fixes #2448 with an opt-in keyword, so default output is unchanged. The roll between slices is closed-form and vectorized; on closed paths the leftover is spread evenly. `test_no_twist` checks it.

AI assistance was used.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
