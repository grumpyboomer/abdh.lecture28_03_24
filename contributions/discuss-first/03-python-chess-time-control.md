# Reject invalid parts in TimeControl.pgn()

`TimeControl.pgn()` already raises `ValueError` for some time controls that PGN cannot represent, but formats others to strings that `from_pgn()` rejects, such as a negative time or an infinite delay.

Also reject non-positive move counts, negative times, and negative or non-finite increments and delays.

Ran the full unittest suite with Stockfish, Crafty and Fairy-Stockfish installed (14 skips: Gaviota/libgtb and tablebase files were not all available), plus ruff, `mypy --strict`, pyright and ty, on Python 3.13.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
