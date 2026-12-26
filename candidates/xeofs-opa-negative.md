`OPA` solves its symmetric eigenvalue problem with an SVD, which returns the absolute values of the eigenvalues. A pattern with a negative decorrelation time (lag correlations up to `tau_max` that sum to less than zero, as an oscillation can have) is therefore reported with a positive one and sorted among the most persistent patterns.

Example with an oscillation of period 14, an AR(1) process (coefficient 0.6, theoretical decorrelation time 2) and white noise:

```python
import numpy as np
import xarray as xr
from xeofs.single import OPA

rng = np.random.default_rng(1)
time = np.arange(1000)
noise = rng.normal(size=(1000, 2))
red_noise = np.zeros(1000)
for i in range(1, 1000):
    red_noise[i] = 0.6 * red_noise[i - 1] + noise[i, 0]
oscillation = np.cos(2 * np.pi * time / 14)

data = xr.DataArray(
    np.stack([oscillation, red_noise, noise[:, 1]], axis=1),
    dims=("time", "x"),
    coords={"time": time},
)
model = OPA(n_modes=3, tau_max=10, n_pca_modes=3).fit(data, "time")
print(model.decorrelation_time().values.round(2))
for score in model.scores().transpose("mode", "time").values:
    print([round(abs(np.corrcoef(score, x)[0, 1]), 2) for x in data.values.T])
```

The rows are the modes, the columns the correlation with oscillation, red noise and white noise:

```
before                       after
[2.14 2.13 0.33]             [ 2.13  0.33 -2.14]
[1.0, 0.07, 0.01]            [0.0, 0.99, 0.06]
[0.0, 0.99, 0.06]            [0.0, 0.1, 1.0]
[0.0, 0.1, 1.0]              [1.0, 0.07, 0.01]
```

With `n_modes=1`, the oscillation was the only pattern returned.

The problem is now solved with `np.linalg.eigh` and sorted from the largest to the smallest eigenvalue. Dask input stays lazy with `compute=False`. When all eigenvalues are positive the results are the same as before, except that the (arbitrary) sign of a pattern and its scores can differ: checked on 120 random data sets, 110 were unchanged and the other 10 had a negative eigenvalue. The values also agree with `scipy.linalg.eigh` applied to the lagged covariance matrices.

**Tests:** the new test (NumPy and Dask) checks the order of the patterns and that each decorrelation time equals the one computed from the time series of its pattern. It fails on main. The full suite passes on Windows with Python 3.13 (2324 passed, 3 skipped; 42 of these, the h5netcdf ones, in a second run after installing `h5py`). `ruff check` and `ruff format --check` are clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
