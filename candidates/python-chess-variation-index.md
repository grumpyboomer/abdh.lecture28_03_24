`GameNode.has_variation()` and the `in` operator also accept a variation index, but raise an exception when there is no such variation:

```python
>>> game = chess.pgn.Game()
>>> game.has_variation(0)
IndexError: list index out of range      # before; False after
```

`__contains__()` only caught the `KeyError` for a missing move or node, not the `IndexError` for a missing index. `game.variation(1)` and `game[1]` still raise `IndexError`.

The new test fails without the change to `chess/pgn.py`. Checks run on Windows, Python 3.13, on top of main ec2abb33: 379 unit tests OK, 25 skipped (engines and tablebases not installed); `ruff check .` and `mypy --strict chess` clean. pyright and ty were not run.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
