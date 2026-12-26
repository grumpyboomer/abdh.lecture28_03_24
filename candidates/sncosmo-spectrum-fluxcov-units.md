Fix unit conversion of Spectrum covariance and rebinning without uncertainties

This fixes two bugs in `sncosmo.Spectrum`.

**1. `fluxcov` is converted wrongly if `unit` is given.** The covariance was combined with the conversion factors by a matrix product (`np.outer(...).dot(fluxcov)`) instead of element by element. The effect depends on the unit:

- For F_nu units such as Jy, the diagonal is only right for a diagonal covariance, and even then the off-diagonal elements are filled with nonzero values. The result is not symmetric.
- For units that differ from F_lambda by a constant, such as W / m² / μm, it raises `ValueError: shapes (1,1) and (N,N) not aligned`.

`fluxerr` was converted correctly. As an example, I fitted a simulated spectrum with correlated errors with `fit_lc`, given once in F_lambda and once in erg / s / cm² / Hz. On `master` the second fit stops with `DataQualityError: No data points with S/N > 5.0`. With this change both give the same parameters, errors and chi² (45.5 for 58 degrees of freedom).

**2. `rebin()` fails for a spectrum without uncertainties.** They are optional, but `rebin()` always read `fluxcov` and raised `ValueError: no uncertainty information available`. The rebinned spectrum now has no uncertainties either.

The changed conversion line also passed the wavelengths in a form that astropy 7.0 deprecated (`"factor" was deprecated in version 7.0`), so they are now passed as a `Quantity`.

**Tests**

- The three new test cases fail on `master` and pass with this change.
- Full suite on Windows, Python 3.13: 138 passed, 4 failed. The same 4 fail without the change. Two could not download their files (`test_builtins_timeseries_ascii`, `test_builtins_snemo`). The two integer wavelength tests of `salt2colorlaw` failed because I used the compiled module of the 2.13.3 wheel, which predates that fix (#421).
- `checkstyle`'s pycodestyle command is clean. I did not run the oldest supported dependencies.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
