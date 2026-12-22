# Reset PGN exporter state for each game

When a `FileExporter` is used for several games, state from the previous game leaks into the next. If a game starts with black to move, its first move number is missing (`Kd6` instead of `17... Kd6`), and a game without headers gets an extra blank line.

Reset the state in `begin_game()`. The test compares a reused exporter with exporting each game separately.

Ran the full unittest suite with Stockfish, Crafty and Fairy-Stockfish installed (14 skips: Gaviota/libgtb and tablebase files were not all available), plus ruff, `mypy --strict`, pyright and ty, on Python 3.13.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
