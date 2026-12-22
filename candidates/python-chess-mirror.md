Swap checks and pockets in apply_mirror()

`mirror()` swaps the remaining checks of `ThreeCheckBoard` and the pockets of `CrazyhouseBoard`, but the in-place `apply_mirror()` does not, so the two give different positions:

```python
>>> board = chess.variant.ThreeCheckBoard("4k3/8/8/8/8/8/8/4K3 w - - 0 1 +2+0")
>>> board.mirror().remaining_checks[chess.WHITE]
3
>>> board.apply_mirror()
>>> board.remaining_checks[chess.WHITE]
1      # before; 3 after
```

The swap moves from the `mirror()` overrides into `apply_mirror()` overrides; `Board.mirror()` already copies the board and calls `apply_mirror()`, so `mirror()` keeps its behaviour. `test_mirror_checks` and `test_mirror_pockets` now also compare `apply_mirror()` with `mirror()`; both fail without the change to `chess/variant.py` and pass with it.

Checks run on Windows, Python 3.13, on top of main 5206cda: `python -m unittest discover -s tests` 360 tests OK, 25 skipped (engines and tablebases not installed); `ruff check .` and `ruff format --diff .` (0.17.8) clean; `mypy --strict chess` clean with mypy 1.18.2 (pure Python build; mypy 2.4 could not load its compiled `librt` here). pyright and ty were not run.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
