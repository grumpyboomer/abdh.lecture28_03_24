Write integers outside of the 32 bit range in object columns

Writing an object column of integers fails if one of them does not fit in 32 bits:

```python
df = pd.DataFrame({"id": pd.Series([5000000000, None, 1], dtype=object)})
pyreadr.write_rds("ids.Rds", df)
# OverflowError: Python int too large to convert to C long
```

An `int64` or `Int64` column with the same values works, because these are written as numeric. Object columns of integers are always written as R integers. For the same reason -2147483648 in an object column is silently read back as missing: R uses this value for NA.

Now the values decide: if all of them fit, the column is an R integer as before, otherwise it is numeric. As in the other object columns of integers, `None`, `pd.NA` and `NaN` become NA.

Tests, on Windows with Python 3.13, pandas 3.1.2 and the native extension of the 0.5.9 wheel (I cannot compile it here):
- `test_basic.py`: 57 passed. `test_narwhalified.py`: 105 passed and 1 skipped with pandas, 95 passed and 11 skipped with polars. `test_http_integration.py` was not run.
- The new test fails on `dev` with the error above.
- 3509 random data frames with all column types, written as Rds and RData and read back: no difference with the change. On `dev`, those with large integers in object columns fail or lose the value -2147483648.
- I read the files back with pyreadr only, not with R.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
