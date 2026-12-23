fix(dates): make XmlPeriod hashable

## 📒 Description

`XmlPeriod` defines `__eq__` but not `__hash__`, so Python makes it unhashable. The other date types can be hashed, and the docstring of `XmlPeriod` mentions hashing. A frozen model with an `xs:gYear` or `xs:gMonth` field can't be put in a set or used as a key:

```python
from dataclasses import dataclass
from xsdata.models.datatype import XmlPeriod

@dataclass(frozen=True)
class Car:
    year: XmlPeriod

hash(Car(XmlPeriod("2001")))  # TypeError: unhashable type: 'XmlPeriod'
```

## 🔗 What I've Done

Added `__hash__` based on the same parsed values that `__eq__` compares, so `--05--` and `--05` have the same hash.

## 💬 Comments

`tests/models` and `tests/formats`: 762 passed and 2 skipped on Windows with Python 3.13. The new test fails without the change.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 🛫 Checklist

- [ ] Updated docs
- [x] Added unit-tests
