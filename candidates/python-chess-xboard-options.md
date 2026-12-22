Parse XBoard options with spaces in names and values

XBoard option features are split on whitespace, so names and values containing spaces are misread. Fairy-Stockfish 11.1 announces several such options in XBoard mode: `Clear Hash -button` currently becomes an option `Clear` of type `ash`, and

```python
engine = chess.engine.SimpleEngine.popen_xboard("fairy-stockfish")
engine.configure({"Skill Level": 3})
```

raises `EngineError: unsupported xboard option or command: Skill Level`.

Split at the first ` -type` token instead, and split combo choices at `///`. Defaults of existing single-word options are unchanged. Besides the mock test, I checked that configuring `Skill Level`, `Analysis Contempt` and `Clear Hash` on Fairy-Stockfish 11.1 works with this change.

Before rebasing onto the current main, I ran the full unittest suite with Stockfish, Crafty and Fairy-Stockfish installed (14 skips: Gaviota/libgtb and tablebase files were not all available), plus ruff, `mypy --strict`, pyright and ty, on Python 3.13.

After rebasing onto main 478506f (Windows, Python 3.13, no engines installed): `pytest tests` 335 passed, 25 skipped; `ruff check chess` clean; `test_xboard_options` fails without the `engine.py` change (`KeyError: 'Opening Book'`) and passes with it.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
