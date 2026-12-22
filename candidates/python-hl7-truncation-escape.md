fix(util): unescape the truncation character \P\

HL7 v2.7 adds a fifth encoding character to MSH-2, the truncation character, and the `\P\` escape sequence for it. `unescape()` did not know `\P\`: it removed the sequence and logged an error, so the accessors read `A\P\B` as `AB`.

```python
>>> m = hl7.parse("MSH|^~\\&#|SENDER|||||ADT^A01|1|P|2.7\rPID|1||A\\P\\B\r")
>>> m["PID.3"]
'AB'     # before (and "Error decoding value [P]" in the log)
'A#B'    # after
```

`\P\` is now replaced with `#`, the recommended truncation character. Like `\H\` and `\N\`, an `app_map` can map it to another character (`{"P": "%"}`) for an application that declares one. It does not read the character declared in MSH-2: the separators each container keeps do not include it, so that would need a new value in every container. I can do that instead if you prefer it. Messages before v2.7 never contain `\P\`, so nothing changes for them. `escape()` is unchanged: python-hl7 does not split on the truncation character, so `#` in data still round-trips.

Tests: `test_unescape_truncation_character` fails without the change (`'' != '#'`) and passes with it. `python -m unittest discover -t . -s tests`: 225 tests OK (Windows, Python 3.13 only; tox for the other versions was not run). Sphinx doctest (`sphinx-build -b doctest docs`): 132 tests, 0 failures. The `Message.unescape()` docstring got the same note as `hl7.util.unescape()`. `ruff check hl7 tests` and `ruff format --check hl7 tests` (0.17.6, the locked version): clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
