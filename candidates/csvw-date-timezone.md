Keep the timezone of dates when reading and writing with a format

A `date` with a timezone marker in its format loses its offset:

```python
>>> from csvw import Datatype
>>> dt = Datatype.fromvalue({'base': 'date', 'format': 'yyyy-MM-ddXXX'})
>>> dt.formatted(dt.read('2024-03-01+05:30'))
'2024-03-01Z'
>>> dt = Datatype.fromvalue({'base': 'date', 'format': 'yyyy-MM-ddX'})
>>> dt.read('2024-03-01-08')
datetime.datetime(2024, 3, 1, 8, 0)
```

- Writing used babel's `format_date`, which drops the timezone, so every offset became UTC. Values with a timezone now go through `format_datetime`, as for `datetime`.
- Reading only knew offsets like `+05:30`. The short forms of `X`, `XX`, `x` and `xx` were ignored or read as a time of day. They are now recognised if the format has a timezone marker.

Dates without a timezone are read and written as before.

Tests (rebased on master aff16c6): the full suite with the W3C test files gives 892 passed, 16 xfailed, 1 failed on Windows with Python 3.13. The failure is `test_csvwdescribe`, which needs the `frictionless` command, not installed here, and fails without the change too. 5 of the 6 new cases fail without the change. flake8 is clean on `src`. Of 20,000 random dates, offsets and formats, 19,827 did not survive writing and reading before, and all do now.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
