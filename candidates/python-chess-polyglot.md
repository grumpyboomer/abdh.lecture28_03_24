`MemoryMappedReader.__getitem__()` raises `IndexError` past the end of the book, but not before its start. An index below `-len(book)` wraps around and returns an unrelated entry:

```python
>>> book = chess.polyglot.open_reader("data/polyglot/performance.bin")
>>> len(book)
92954
>>> book[-92955] == book[-1]
True      # before; IndexError after
```

`struct.unpack_from()` accepts negative offsets, counted from the end of the buffer, so the `struct.error` that is turned into an `IndexError` did not occur until `-2 * len(book) - 1`.

The new test fails without the change to `chess/polyglot.py`. Checks run on Windows, Python 3.13, on top of main 275b44c6: 380 unit tests OK, 25 skipped (engines and tablebases not installed); `ruff check .` and `mypy --strict chess` clean. pyright and ty were not run.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
