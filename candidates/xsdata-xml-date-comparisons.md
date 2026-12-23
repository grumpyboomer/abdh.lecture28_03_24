fix(dates): compare XmlDate on the timeline

## 📒 Description

#1307 made `XmlDateTime` and `XmlTime` compare by `timeOnTimeline`. `XmlDate` still compares as a plain tuple, which ignores the offsets and fails when only one date has one:

```python
sorted([XmlDate.from_string("2001-01-01Z"), XmlDate.from_string("2001-01-01")])
# TypeError: '<' not supported between instances of 'NoneType' and 'int'

XmlDate.from_string("2001-01-02+14:00") < XmlDate.from_string("2001-01-01-14:00")
# False, but the first one starts four hours earlier
```

## 🔗 What I've Done

`XmlDate` now uses the same comparison and hash as the other two types, with the date starting at midnight.

## 💬 Comments

- **This changes an existing assertion.** `test_comparisons` expected `XmlDate(2021, 1, 1)` and `XmlDate(2021, 1, 1, 0)` to be different. They are now equal, as with `XmlDateTime`, where a missing offset counts as UTC. If you want to keep them different, I can change only the ordering.
- Two enum members with the same start become aliases, as #1307 describes for `XmlDateTime`.
- Comparing is slower than with the plain tuple, about 1.7 times the time of `XmlDateTime`.

Checked against Python's aware `datetime` on 100,000 random pairs: 1,210 were wrong before, 0 now. Full test suite on Windows with Python 3.13: 1383 passed and 23 skipped. `ruff` is clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 🛫 Checklist

- [ ] Updated docs
- [x] Added unit-tests
