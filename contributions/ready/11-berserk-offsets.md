# Respect UTC offsets when parsing timestamps

`datetime_from_str` replaces the timezone of the parsed value, so `2026-01-01T01:30:00+02:00` becomes 01:30 UTC instead of 23:30 UTC on the previous day.

Convert values with an offset, and keep assuming UTC for those without. Timestamps ending in `Z` are unaffected, so this matters only if an offset is ever given; I have not seen Lichess send one.

Ran the full test suite (cassettes replayed offline with host/port matching relaxed because of a local proxy), `ruff format`, pyright and the docs build, on Python 3.13. No live Lichess requests were made.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
