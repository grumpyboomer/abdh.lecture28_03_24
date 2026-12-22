# Swap checks and pockets in apply_mirror()

`mirror()` swaps the remaining checks of `ThreeCheckBoard` and the pockets of `CrazyhouseBoard`, but the in-place `apply_mirror()` does not, so the two give different positions.

Move the swap to `apply_mirror()`, which `mirror()` already calls.

Ran the full unittest suite with Stockfish, Crafty and Fairy-Stockfish installed (14 skips: Gaviota/libgtb and tablebase files were not all available), plus ruff, `mypy --strict`, pyright and ty, on Python 3.13.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
