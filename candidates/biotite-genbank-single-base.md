Fix lost `>` of single base locations in GenBank files

`genbank.set_annotation()` drops the `>` of a location that covers a single base. So a feature that is cut off at the last base of a sequence becomes a complete one, when its annotation is read and written again:

| read | written before | written now |
|---|---|---|
| `300..>300` | `300` | `300..>300` |
| `<1..>1` | `<1` | `<1..>1` |
| `join(5..100,300..>300)` | `join(5..100,300)` | `join(5..100,300..>300)` |
| `complement(300..>300)` | `complement(300)` | `complement(300..>300)` |

If the first and last position are equal, `_convert_to_loc_string()` writes only the first one, and `>` is put in front of the last one. Such a location is now written as a range if it has `BEYOND_RIGHT`. `300` and `<300` are written as before.

I found this by writing random annotations and reading them again. The new test fails without the change. I ran the GenBank, GFF, annotation and general sequence IO tests on Windows with Python 3.13, with the changed file in an installed Biotite 2.0.0, not in a build of `main`.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
