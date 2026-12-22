# Return False from has_variation() for missing indexes

`has_variation()` accepts a variation index, but raises `IndexError` instead of returning `False` if there is no such variation.

Direct access with `variation()` still raises.

Ran the full unittest suite with Stockfish, Crafty and Fairy-Stockfish installed (14 skips: Gaviota/libgtb and tablebase files were not all available), plus ruff, `mypy --strict`, pyright and ty, on Python 3.13.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
