The Hull-White, BK and BDT trees do not fit the discount curve they are given if it is one of the parametric curves. `DiscountCurve.tree_dfs()` returns the stored times of the curve, and the trees then interpolate with flat forward rates between them. That is right for a flat forward curve, but

- `NSDiscountCurve`, `NSSDiscountCurve` and `PolyDiscountCurve` only store yearly points up to 10 years,
- `PWFDiscountCurve`, `PWLDiscountCurve` and `PWFONFDiscountCurve` do not store the time zero,
- `CompositeDiscountCurve` does not store any times.

This can be seen from the price of the bond without options that `BondEmbeddedOption.value()` returns, which should be the price from the curve. For a 5% semi-annual bond with 25 years to maturity:

| curve | price from curve | error of HW tree | BK and BDT trees |
|---|---|---|---|
| NS | 102.411 | -0.625 | -0.625 |
| NSS | 99.202 | -1.512 | -1.512 |
| Poly | 102.389 | -1.384 | -1.384 |
| PWF | 109.293 | -1.180 | `FinError: Short rate plus shift must be positive.` |
| PWL | 109.050 | -0.938 | same `FinError` |
| PWFONF | 113.076 | -0.036 | same `FinError` |
| Composite | 88.963 | `AttributeError: ... no attribute '_times'` | same `AttributeError` |

All errors are below 0.001 with this change. It affects callable and puttable bonds, bond options, Bermudan swaptions, and European swaptions with BK and BDT.

`tree_dfs()` already samples curves with another day count clock daily. It now does the same for curves that are not `FLAT_FWD_RATES`, which is the condition that `IborSwaption` and `IborCapFloor` already use for the analytic Hull-White prices. Flat forward curves with ACT/365F times, which is the default, still pass their own times, so their results do not change. A `DiscountCurve` with another interpolation, such as `LINEAR_ZERO_RATES`, is now sampled as well.

**Tests:** the new test compares the price without options with the curve price for 8 curves and the 3 trees. All 24 cases fail without the change. The unit tests pass (3226, on Windows). The regression scripts for bond options, embedded options, swaptions, Bermudan swaptions and caps give the same values as before to within 3e-11 (relative).

**Not changed here:** the CDS legs also read `libor_curve._times` directly, so a CDS on one of these curves has a similar, smaller error (below 1% of the value in the cases I tried). I can send that separately if you want it.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
