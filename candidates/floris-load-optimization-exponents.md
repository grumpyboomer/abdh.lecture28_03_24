[BUGFIX] Use the VOC exponents in optimize_power_setpoints

`optimize_power_setpoints` accepts `exp_ws_std` and `exp_thrust`, but only uses them for the net revenue of the initial setpoints. Inside the loop over the derating levels, `compute_net_revenue` is called without them, so every candidate is rated with exponents of 1 and compared with a value from another cost function. With any other exponents, the setpoints returned are not the best of the levels tried, and the net revenue returned is not that of the setpoints.

Example: three aligned turbines, 8 m/s, value of electricity 1.0 and 0.4, `A` from `find_A_to_satisfy_rev_voc_ratio(..., 1.5, ...)`, initial setpoints 5 MW, levels 2, 1.5, 1 and 0.5 MW. "Actual" is `compute_net_revenue` for the setpoints returned, with the same exponents:

| `exp_ws_std`, `exp_thrust` | develop: returned | develop: actual | this PR: returned = actual |
|---|---|---|---|
| 1.0, 1.0 | 1438653, 207814 | 1438653, 207814 | 1438653, 207814 |
| 2.0, 1.0 | 1825471, 386090 | 1438435, 317416 | 1439479, 317416 |
| 1.0, 1.2 | 2603097, 984858 | 1438435, **-179804** | 1440050, 267560 |

The change passes both exponents on in the loop. Results with the default exponents do not change.

It also fixes the default of `power_setpoint_initial`. The docstring says that the rated power of each turbine is used if it is `None`, but this raised `AttributeError: 'list' object has no attribute 'max'`, and the array had one column instead of one per turbine.

## Related issue
None that I could find.

## Impacted areas of the software
`floris/optimization/load_optimization/load_optimization.py`, only `optimize_power_setpoints`.

## Additional supporting information
On `dev/v5-beta` the call in the loop and the shape of the default array are the same as on `develop`; this PR only changes `develop`.

## Test results, if applicable
`optimize_power_setpoints` had no test. The new ones check that the net revenue returned is that of the setpoints returned, for three pairs of exponents, and that the default initial setpoints give the same result as passing the rated power. Three of the four new cases fail without the fix (the fourth uses the default exponents).

Full suite on Windows, Python 3.13: 302 passed, 2 failed. `test_v3_to_v4_convert` (looks for `gch_v4.yaml` in the working directory) and `test_set_multidim` (`ValueError: need at least one array to concatenate`) fail in the same way here on `develop` without the change. ruff and isort are clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
