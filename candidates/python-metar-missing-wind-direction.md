Do not call a missing wind direction variable

`wind()` and `string()` describe a missing wind direction as variable:

```python
from metar.Metar import Metar
Metar("METAR KEWR 111851Z ///05KT").wind()  # 'variable at 5 knots'
```

`VRB` means that the direction varies, while `///` and `MMM` mean that it was not reported. `wind_dir` is `None` for all three, so `wind()` could not tell them apart. It now returns "missing direction at 5 knots" for `///` and `MMM`, using the word the library already uses for missing values. The text for `VRB`, for calm wind and for a missing speed stays the same, and so does `wind_dir`.

The test suite passes (110 tests, Windows, Python 3.13), and the new checks in `test_141_parseWind_nonstd` fail without the change.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
