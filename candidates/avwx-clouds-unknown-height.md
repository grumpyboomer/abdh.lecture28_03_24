Do not translate clouds of unknown height as a clear sky

## Description

When no cloud layer has a height, the translation, summary and speech say "Sky clear". For example, in fog with an unknown vertical visibility:

```python
from avwx import Metar
m = Metar.from_report("KJFK 032151Z 16008KT 0100 FG VV/// 20/20 A3013")
print(m.translations.clouds)  # Sky clear
print(m.speech)               # ... Visibility point one kilometers. Sky clear. Fog. ...
```

`translate.base.clouds` skips layers without a height and returns "Sky clear" if none is left. Now it gives "Vertical visibility up to unknown height" here, and "Overcast layer at unknown height" for `OVC///`. The same applies to a TAF line whose only layer has no height.

Not changed: an empty list (`SKC`, `CLR`, `NSC`, `NCD`, `CAVOK`) is still "Sky clear", and a layer without a height is still skipped if another one has a height, as an existing test expects. Groups like `//////` and `///015` are also still "Sky clear", because the parser drops them before this point.

`tests/parsing`, `tests/current` and `tests/forecast`: 1083 passed on Windows with Python 3.13. The 3 new cases fail without the change.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## Checklist

- [x] Tests covering the new functionality have been added
- [x] Documentation has been updated OR the change is too minor to be documented
- [x] Changes are listed in the `CHANGELOG.md` OR changes are insignificant (not listed: the file ends at 1.8.20)
