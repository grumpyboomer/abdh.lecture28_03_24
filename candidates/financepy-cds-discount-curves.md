Use the discount factors of the given curve in the CDS legs

This is the follow-up mentioned in #634. `CDS.prot_leg_pv()` and `CDS.rpv01()` pass `libor_curve._times` and `libor_curve._dfs` to kernels that interpolate with flat forward rates and measure time in days / 365. For any curve that is not a flat forward curve on ACT/365F,

- the interpolation of the curve is ignored: with the same nodes, all interpolation types give nearly the same CDS value,
- a curve with another day count (e.g. ACT/360) is read on the wrong clock,
- `CompositeDiscountCurve`, which stores no times, raises `AttributeError: 'CompositeDiscountCurve' object has no attribute '_times'`.

Clean value of a 10Y CDS with a coupon of 1% and a notional of 1 million, on an issuer curve built from five CDS with the same discount curve (O'Kane-Turnbull model; zero rates from 1% at 1Y to 5.2% at 10Y). The last column uses the discount factors of the curve on every day:

| curve | before | after | daily discount factors |
|---|---|---|---|
| `FLAT_FWD_RATES` | 192,622.75 | 192,622.75 | 192,622.75 |
| `LINEAR_ZERO_RATES` | 192,622.75 | 193,048.78 | 193,048.78 |
| `PCHIP_ZERO_RATES` | 192,622.75 | 192,738.05 | 192,738.05 |
| `PWFDiscountCurve` | 192,515.54 | 196,112.50 | 196,112.50 |
| flat 4%, ACT/360 | 195,743.17 | 195,259.55 | 195,259.55 |
| `CompositeDiscountCurve` | `AttributeError` | 184,565.06 | 184,565.06 |

Both legs now use `tree_dfs()`, as the short rate trees do since #634. Flat forward curves with ACT/365F times, the default, still pass their own times, so their results do not change.

`tree_dfs()` created a `Date` for every day, which made building a CDS curve take about 0.45 s. For ACT/365F curves the times are known without dates, so it now calls `df_t()` directly. The discount factors are identical for the 18 ACT/365F curves I compared.

**Speed:** building a curve from five CDS takes as long as before with a flat forward curve (3 to 4 ms). With the other curves it is slower: about 7 to 11 ms with the O'Kane-Turnbull model and 50 ms with the ISDA model, and 100 to 160 ms with `PWFDiscountCurve`, whose `df_t()` is a Python loop.

**Tests:** the new test compares both legs with those from daily discount factors, for 8 curves and both CDS models. 14 of the 16 cases fail without the change; the other two are the flat forward curve. All 3365 unit tests pass (Windows, Python 3.13). In two of three parallel runs, `test_perpetual_bond_repr_and_print` and `test_ois_curve_check_still_rejects_off_market_swap` failed: they fail on master too if `test_calendar.py` or `test_date.py` runs before them in the same process, because these leave another date format set. The 12 CDS regression scripts write the same numbers as before, apart from the timings.

**Not changed here:** `CreditLinkedNote` also reads `libor_curve._times`, but only to choose its integration grid. It still fails with a `CompositeDiscountCurve`.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
