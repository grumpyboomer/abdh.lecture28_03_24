# Send broadcast players in the format expected by Lichess

`BroadcastPlayer` is serialized with semicolons in dictionary order. Lichess [splits on slashes](https://github.com/lichess-org/lila/blob/223de427ffbb8149f31ff91f90f9978897fce391/modules/relay/src/main/RelayPlayerEnrich.scala#L59-L74) and reads `name / FIDE ID / title / rating / new name`, so these lines are ignored.

The [API docs](https://github.com/lichess-org/api/blob/master/doc/specs/schemas/BroadcastForm.yaml) give a different order (`name / rating / title / new name`). Read by the server code, that would treat the rating as a FIDE ID. This change follows the server code. Could you confirm which one is intended? Not tested against a live broadcast.

Ran the full test suite (cassettes replayed offline with host/port matching relaxed because of a local proxy), `ruff format`, pyright and the docs build, on Python 3.13. No live Lichess requests were made.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
