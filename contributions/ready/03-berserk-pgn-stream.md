# Do not yield empty games from PGN streams

Lichess sends a single space as a keep-alive on broadcast PGN streams ([source](https://github.com/lichess-org/lila/blob/223de427ffbb8149f31ff91f90f9978897fce391/app/controllers/RelayRound.scala#L243)). If the stream closes after one, `broadcasts.stream_round()` yields an empty string as if it were a game. Additional blank lines between games do the same.

Only yield once there is content. Single blank lines inside a game are preserved.

Ran the full test suite (cassettes replayed offline with host/port matching relaxed because of a local proxy), `ruff format`, pyright and the docs build, on Python 3.13. No live Lichess requests were made.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
