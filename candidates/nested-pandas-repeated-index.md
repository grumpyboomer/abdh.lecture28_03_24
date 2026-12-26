NOT to be submitted by an agent: notes for the user

The maintainers do not accept unsolicited agent-generated PRs (hombit on lincc-frameworks/nested-pandas#591). They ask people to comment on an issue first and agree the approach. If you want this fixed, describe it to them in your own words; the patch next to this file shows one tested solution.

What is wrong (main b5bc9ec): if the index of a frame has repeated values, the nested rows of the rows that share a value are merged, without an error.

- `NestedFrame.fillna(...)`: index [0, 0, 1] with nested values [[1, 2], [3, 4], [5, 6]] gives [[1, 2, 3, 4], [1, 2, 3, 4], [5, 6]].
- `nf["nested"].nest[mask]`: the same.
- `nf["nested"].nest.query(...)`: merges neighbours with the same index, and raises "The index of the input dataframe must be sorted" for an unsorted index.

`NestedFrame.query`, `dropna` and `sort_values` do it right, by packing on the row number. The patch does the same in the three places.

Checked: 2190 tests pass, 91 skipped, 125 expected failures; ruff clean; mypy could not run here (path too long). In 238 random frames with repeated indexes, main was wrong in up to 157, the patch in none; with unique, sorted indexes nothing changes. Found, written and tested with AI assistance (Claude Code).
