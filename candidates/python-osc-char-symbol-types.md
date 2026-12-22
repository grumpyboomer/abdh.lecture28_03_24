Parse the char and symbol argument types

`OscMessage` skips the `c` (char) and `S` (symbol) type tags with an "Unhandled parameter type" warning, but it does not move past their data. So every argument after them is read from the wrong offset. Both types are in the OSC 1.0 specification's list of nonstandard types, and liblo, for example, can send them.

Reproducer: a message `/a ,cSi` with `'x'`, symbol `"sym"` and `42` currently parses as `[120]`: the char's 4 bytes are read as the int, and the symbol and the real int are lost.

Change:
- `osc_types.get_char`: reads the 32-bit value and returns the character in its lowest byte as a one-character `str`. A signed C `char` above 0x7f is sign-extended, so the higher bytes are masked off.
- `OscMessage` reads `S` like `s`, and `c` with `get_char`. A truncated char raises `ParseError`, as the other fixed-size types do.
- Changelog entry under Unreleased.

The builder is unchanged: this PR only stops the parser from misreading messages that contain these types.

Checks run locally (Windows, Python 3.13):
- `pytest`: 208 passed, 30 subtests passed. The 2 new tests in `test_osc_message.py` fail without the change (wrong params, no ParseError) and pass with it.
- `ruff format --check .` and `ruff check .` (ruff 0.17.8): clean.
- `mypy pythonosc examples`: mypy 1.18.2 instead of the locked 2.4.1, because the compiled 2.4.1 cannot load at this path depth on this machine. 4 errors, the same before and after (`ForkingMixIn` and similar, Windows only).
- `uv build` not run.

This change was prepared with AI assistance (Claude Code, an AI agent working for this account). The checks above were run as described.
