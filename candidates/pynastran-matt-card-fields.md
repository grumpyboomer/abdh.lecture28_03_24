Fix MATT1, MATT3, MATT5 and MATT9 tables in the wrong fields

Four of the temperature-dependent material cards put table ids in the wrong fields when a deck is read or written. Nothing is reported, the material just uses other tables afterwards.

| Card | Problem on main |
|---|---|
| MATT1 | the blank field 7 is not written, so T(GE), T(ST), T(SC) and T(SS) move one field to the left; T(GE) is lost when the deck is read again |
| MATT3 | T(EZ) is read from the field of T(NUXTH), and T(NUXTH) does not exist; the written fields are shifted; a card with T(GE) is refused (`len(card) <= 16`) |
| MATT5 | field 4 is skipped, so T(KXZ) and all tables after it are read from the wrong field |
| MATT9 | the blank field 30 is not written, so T(GE) is lost when the deck is read again |

Reading and writing these cards, where each table id is the number of its field:

```
in:     MATT1         10       2       3       4       5       6               8
                       9      10      11
before: MATT1         10       2       3       4       5       6       8       9
                      10      11

in:     MATT5         10       2       3       4       5       6       7       8
                              10
before: MATT5         10       2       3       5       6       7       8       0
                               0
```

Now both come out as they went in. The layouts are those of the tables in the docstrings; MATT9 has none, but its reader, the OP2 record and `bdfv` all have T(GE) at 31.

Also:

- `add_matt5(1, kxx_table=2)` and a MATT5 with blank tables from an OP2 raised an `AssertionError` on writing, because blank tables were `None` instead of 0.
- MATT3 has a new `nuxth_table` argument, after `ge_table` so that positional arguments keep their meaning. `nuth_table` and `nuxz_table` were already read from the T(NUTHZ) and T(NUZX) fields, so I kept these names and documented them.

Not changed: `read_matt3` for the OP2 (it passes the words by position, and I have no file with a full MATT3 to check against), and `bdfv/cards/materials_dep.py`, where `MATT3` and `MATT5` read the same wrong fields. I can add the `bdfv` part here if you want it.

Tests: `test_matt_fields` checks every field of MATT1, 2, 3, 4, 5, 8, 9 and 11 through reading and writing with 8 and 16 character fields; it fails for the four cards above without the fix, and so does `test_matt5_no_tables`. I ran the tests in `bdf/cards`, `bdf/bdf_interface`, `bdf/mesh_utils` and `op2/writer`, and most of those in `bdf/test` and `op2/test`, on Windows with Python 3.13. They pass.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
