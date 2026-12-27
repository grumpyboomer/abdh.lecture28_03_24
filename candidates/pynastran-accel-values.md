Fix ACCEL load factors read from the location fields

`ACCEL.add_card` reads both LOCi and VALi from the field of LOCi, so the load factors of every ACCEL card in a deck are replaced by its locations, without a message:

```
in:     ACCEL        100       0      0.      1.      2.       X
                      1.     1.1      2.     2.1
before: ACCEL        100       0      0.      1.      2.       X
                      1.      1.      2.      2.
```

VALi is now read from the field after LOCi. `test_accel` compares the locations and factors after writing and reading; it fails without the fix. `bdf/cards/test/test_loads.py`: 29 passed on Windows with Python 3.13.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
