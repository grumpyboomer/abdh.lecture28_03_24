# Add division parameter to game exports

Adds the `division` part of #79. `accuracy` was added in 3d074f9, and this follows the same pattern for the same four methods. The parameter is documented in the API specs for all four endpoints. It is added last, so positional arguments keep their order.

The tests check that the value is forwarded when set and omitted by default.

Ran the full test suite (cassettes replayed offline with host/port matching relaxed because of a local proxy), `ruff format`, pyright and the docs build, on Python 3.13. No live Lichess requests were made.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
