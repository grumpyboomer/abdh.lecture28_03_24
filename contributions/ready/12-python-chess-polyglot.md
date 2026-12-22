# Raise IndexError for negative polyglot indexes out of range

`book[-len(book) - 1]` returns an entry from the end of the book, because the still negative offset wraps around a second time in `unpack_from()`.

Raise `IndexError`, as for positive indexes out of range.

Ran the full unittest suite with Stockfish, Crafty and Fairy-Stockfish installed (14 skips: Gaviota/libgtb and tablebase files were not all available), plus ruff, `mypy --strict`, pyright and ty, on Python 3.13.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
