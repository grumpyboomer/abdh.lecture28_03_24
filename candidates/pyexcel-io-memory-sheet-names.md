Read sheet names with commas or quotes from a CSV stream

A CSV or TSV stream with several sheets can be written but not read again if a sheet name contains the delimiter, a quote or a line break:

```python
from io import StringIO
from pyexcel_io import get_data, save_data

stream = StringIO()
save_data(stream, {"Sales, 2026": [[1]], "Costs": [[2]]})
get_data(stream, multiple_sheets=True)
# AttributeError: 'NoneType' object has no attribute 'group'
```

The writer sends the `---pyexcel:name---` row through `csv.writer`, which quotes such names, but the reader matches the raw line. It now parses that row as CSV with the same format options.

The reader also split every sheet at `\r\n` and joined it with `\n`, so a CRLF inside a cell came back as `\n`. The text after the name row is now passed on unchanged. A custom `lineterminator` that does not end in `\n` is still converted, because `csv.reader` needs real line breaks.

Tested on Windows with Python 3.13: 318 tests pass, including the 14 new cases, of which 8 fail without the change. `test_write_xlsx_data` fails here with and without it, because no plugin that reads xlsx was installed. I also wrote and read 20000 random books with commas, quotes, tabs and line breaks in names and cells: 15656 crashed or came back different before, none do now. flake8 is clean.

- [x] Has test cases written?
- [x] Has all code lines tested?
- [ ] Has `make format` been run? (only black and isort on the changed module)
- [x] Please update CHANGELOG.yml(not CHANGELOG.rst)
- [x] Has fair amount of documentation if your change is complex (`memory.md` updated)
- [ ] Agree on NEW BSD License for your contribution

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
