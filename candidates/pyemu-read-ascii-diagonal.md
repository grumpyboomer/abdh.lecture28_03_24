Keep off-diagonal values when reading ASCII matrices and uncertainty files

Reading a covariance matrix from text can silently give a different matrix:

```python
import numpy as np, pyemu

x = np.array([[4, 2, 1], [2, 3, 1], [1, 1, 2]]) * 1e-8
pyemu.Cov(x=x, names=["a", "b", "c"]).to_ascii("small.cov")
pyemu.Cov.from_ascii("small.cov").as_2d   # all covariances are 0

cov = pyemu.Cov(x=np.array([[1.], [2.], [3.]]), names=["a", "b", "c"], isdiagonal=True)
cov.to_uncfile("diag.unc")
pyemu.Cov.from_uncfile("diag.unc").as_2d  # [[1,1,1],[2,2,2],[3,3,3]]
```

**`Matrix.read_ascii()`** took a square matrix as diagonal if the sum of all values and the sum of the diagonal differ by less than 1e-6. That is also true when the off-diagonal values are small, as above, or when they cancel each other (0.5 and -0.5), and they were then dropped. It now checks that every off-diagonal value is zero. This also avoids the n×n copy that the check made.

**`Cov.from_uncfile()`** copied `cov.x[i, :]` into each row of the block. For a diagonal matrix `x` is a single column, so the variance was repeated over the whole row. Only the diagonal is written now. The first problem leads to this one, so small or cancelling covariances were wrong here too.

One change to be aware of: a file with tiny off-diagonal values, which was loaded as diagonal before, is now loaded as a dense matrix.

Tests: the three new cases of `cov_text_roundtrip_test` fail on `develop` (77263bbe). With the fix, `mat_tests`, `la_tests`, `en_tests` and `pst_tests` pass (Python 3.13 on Windows). In `utils_tests`, 84 pass and 2 fail (`test_fake_frun`, `test_pypestworker`), as they do without the change; I do not have the PEST++ executables here. I did not run the other test files or the notebooks. 2000 random covariance matrices written and read both ways: 809 came back wrong before, none now.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
