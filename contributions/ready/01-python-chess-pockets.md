# Keep Crazyhouse history independent of restored pockets

`_CrazyhouseBoardState.restore()` hands the saved pocket objects to the board. Later moves then mutate the saved state, which can also be shared with copies of the board.

```python
board = chess.variant.CrazyhouseBoard("4k3/8/8/8/8/8/8/4K3[N] w - - 0 1")
board.push_san("N@c3")
board.root().push_san("N@f3")
board.pop()
board.fen()  # 4k3/8/8/8/8/8/8/4K3[] w - - 0 1  (the knight is gone)
```

Copy the pockets when restoring, as is already done when saving. The tests cover `root()` and a rewound copy.

Ran the full unittest suite with Stockfish, Crafty and Fairy-Stockfish installed (14 skips: Gaviota/libgtb and tablebase files were not all available), plus ruff, `mypy --strict`, pyright and ty, on Python 3.13.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
