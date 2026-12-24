Group rows by columns that do not hold text

`group_rows_by_column` fails if the column holds anything other than text:

```python
import pyexcel as p

sheet = p.Sheet([["year", "sales"], [2025, 1], [2026, 2], [2025, 3]], name_columns_by_row=0)
sheet.group_rows_by_column("year")
# AttributeError: 'int' object has no attribute 'replace'
```

The values become the sheet names of the new book without being converted to text. Floats and booleans fail the same way, and dates raise a `TypeError`.

They are now converted with `str()`, so the sheets above are called "2025" and "2026". The cells keep their type. Equal values such as `1` and `1.0` still share one group, and it gets the name of the first one. The number `1` and the text "1" end up in one group too, because their sheets would have the same name. Nothing changes for text.

Tested on Windows with Python 3.13: the four new tests pass with the change and fail without it. 57 other tests fail here with and without the change, all with a `PermissionError` because Windows cannot delete a file that is still open, so please go by the CI run. flake8 and black are clean.

`changelog.yml` can't be parsed on `dev` right now, because `version` and `date` stand between `changes:` and its list in the 0.7.7 entry. I only added my line and left that as it is.

- [x] Has test cases written?
- [x] Has all code lines tested?
- [ ] Has `make format` been run? (only black on the two changed files)
- [x] Please update CHANGELOG.yml(not CHANGELOG.rst)
- [x] Has fair amount of documentation if your change is complex (not needed)
- [ ] Agree on NEW BSD License for your contribution

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
