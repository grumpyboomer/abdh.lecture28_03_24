fix: fetch GenBank nucleotide accessions with a P in second place

`fetch_seq()` cannot fetch GenBank nucleotide accessions whose second letter is P, such as `CP068277.2`, chromosome 1 of T2T-CHM13v2.0:

```python
>>> fetch_seq("CP068277.2", 0, 30)
RuntimeError: Fetching sequence CP068277.2 with start index 0 and end index 30 failed, invalid sequence or start or end position
```

`_fetch_seq_ncbi()` asks NCBI's protein database for every accession with a P in second place. That is meant for `NP_...`, but `AP......`, `CP......` and the like are nucleotide sequences. All 25 GenBank accessions of `T2T-CHM13v2.0` in `bioutils.assemblies` are affected.

Now only accessions with `P_` there are looked up as proteins. With the change, these calls against NCBI return:

| accession | before | after |
|---|---|---|
| `CP068277.2`, 0 to 30 | RuntimeError | `CACCCTAAACCCTAACCCCTAACCCTAACC`, the same as `NC_060925.1` |
| `AP006221.1`, 0 to 30 | RuntimeError | `CAAGGAAGTTTGGCAGAGGAAGAGGGTATG` |
| `AB012345.1`, `NP_056374.2` | works | unchanged |

The new test checks the requested database without network access; its `CP068277.2` and `AP006221.1` cases fail without the change. `pytest -m "not network"`: 105 passed on Windows with Python 3.13; the two tests marked `network` were not run. `ruff check` reports the same 38 findings on the two files as before.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
