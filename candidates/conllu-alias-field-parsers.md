Use field parsers given for xpostag

The README says that `xpos`/`upos` and `xpostag`/`upostag` can be used interchangeably, but a field parser for `xpostag` is silently ignored:

```python
lower = lambda line, i: line[i].lower()

parse(data, field_parsers={"upostag": lower})  # works
parse(data, field_parsers={"xpostag": lower})  # xpos is not changed
```

`xpos` is the only one of the two fields with a default parser. The defaults are merged with the given parsers, so both `xpos` (default) and `xpostag` (given) are present, and the default one is used for the `xpos` column. Now a default parser is left out if a parser is given for its alias.

`parse_line()` also added the aliases to the dictionary it was given, which could be the caller's own or even `DEFAULT_FIELD_PARSERS`. It now looks up the alias (with the existing `Token.MAPPING`) and changes nothing.

**Checks** (Windows, Python 3.13)
- Both new tests fail without the change.
- pytest: 176 passed, 1 failed. `test_readme` fails without the change too (a temporary file is still in use on Windows).
- flake8, isort and mypy are clean; coverage is still 100%.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
