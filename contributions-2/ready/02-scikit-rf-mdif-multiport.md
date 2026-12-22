# Read back MDIF files of networks with more than two ports

## Docs preview

none

## Description

Follow-up of #1249. `NetworkSet.from_mdif()` cannot read what `NetworkSet.write_mdif()` writes for networks with three or more ports:

```python
ns = NetworkSet([ntwk_3port])
ns.write_mdif("a.mdf")
NetworkSet.from_mdif("a.mdf")  # ValueError: could not convert string to float: 'n21x'
```

The writer puts the header on several lines with the `%` on the first one only, and the reader took the other lines for data. #1430 solved this for files exported by AWR, where these lines start with a tab. The file in #1249 was written by scikit-rf, without tabs.

This changes only the reader, so existing files become readable and the written format stays the same. It also accepts the `n1_1x` names that are written for more than 9 ports.

The new test writes and reads 1 to 10 ports in the three number formats, and fails without the change. The tests in `skrf/io`, `skrf/tests` and `skrf/media` pass on Python 3.13, and so does `ruff check`.

AI assistance was used to find, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

