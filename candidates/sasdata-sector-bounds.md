Preserve the angular bounds of SectorQ, WedgeQ and Sectorcut across calls

## Description

`SectorQ`, `WedgeQ` and `Sectorcut` in `averaging.py` overwrite `phi_min` and `phi_max` with the bounds shifted to zero. If a script uses one slicer for several detector images, the second and later results come from another angular region. #278 fixed the same problem in `WedgePhi` (#277); this applies the same change to the other three classes.

For an intensity of `100 + 50 cos(phi)` and the range pi/4 to pi/2:

```
WedgeQ, call 1:  115.18 119.17 118.08 118.21 118.65
WedgeQ, call 2:  145.45 144.37 144.97 144.93 144.84   (now the same as call 1)
```

The first call of each object gives the same result as before. SasView itself is not affected as far as I can see from its slicer code: it creates a new object for each average or mask, and its sector average uses the older `SectorQ` of `manipulations.py`, which does not change its bounds.

## Testing

On Windows with Python 3.13:

- The new test covers `SectorQ` (folded and not), `WedgeQ` and `Sectorcut`, for a wedge away from zero and one that crosses it. All 8 cases fail on master and pass with this change.
- Complete test suite, run in three parts: 1238 passed, 3 expected failures.
- `ruff check` on the two changed files passed.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
