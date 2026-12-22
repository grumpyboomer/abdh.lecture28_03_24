# dbf: keep the cycle times of frames and signals

Cycle times are lost in dbf files, in both directions:

```python
db = CanMatrix()
db.add_frame(Frame("F", arbitration_id=ArbitrationId(1), size=8, cycle_time=100))
f = io.BytesIO()
canmatrix.formats.dump(db, f, "dbf")
canmatrix.formats.loads_flat(f.getvalue(), "dbf").frames[0].cycle_time  # 0
```

- The export writes the definitions of `GenMsgCycleTime` and `GenSigCycleTime`, but not the values.
- The import keeps these attributes, but does not set `cycle_time` from them. Converting a dbf file to a format that uses `cycle_time`, such as xls, loses the times.

Both directions now work as in the dbc format. The two new tests cover a round trip and the import alone, and fail without the change.

I ran the test suite on Windows with Python 3.13: 528 passed, 1 skipped. 50 cases of `test_long_lines_without_semicolon_are_parsed_fast` give an error there with and without this change.

The start value (`GenSigStartValue`) seems to have the same gap in dbf. I left it out, because dbc treats it differently from the cycle times.

AI assistance was used to find, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
