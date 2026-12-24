fix(parser): validate the fixed values of elements

## 📒 Description

The XML parser ignores a child element whose value differs from the fixed value of the field (`init=False`). Attributes, text and the JSON parser raise a `ParserError` for the same mismatch since #1013.

That has two effects:

- `<version>2</version>` for a field fixed to `1` is read as `1`, without an error.
- In a union of classes that differ only in a fixed element, the first class always wins, so objects change when they are written and read back:

```python
@dataclass
class Cat:
    kind: str = field(init=False, default="cat", metadata={"type": "Element"})
    name: str | None = field(default=None, metadata={"type": "Element"})

@dataclass
class Dog:
    kind: str = field(init=False, default="dog", metadata={"type": "Element"})
    name: str | None = field(default=None, metadata={"type": "Element"})

@dataclass
class Root:
    pet: list[Cat | Dog] = field(default_factory=list, metadata={"type": "Element"})
```

`Root([Cat("Tom"), Dog("Rex")])`, serialized and parsed again:

| | second pet |
|---|---|
| XML before | `Cat(kind='cat', name='Rex')` |
| XML after | `Dog(kind='dog', name='Rex')` |
| JSON before and after | `Dog(kind='dog', name='Rex')` |

## 🔗 What I've Done

`ElementNode.bind_object` calls `ParserUtils.validate_fixed_value` for fields with `init=False`, as `bind_attr` and `bind_text` do. List fields are left alone, because a single item can't be compared with the default of the whole list. The generator doesn't make repeated elements fixed.

## 💬 Comments

- This changes behaviour: documents with a wrong fixed element were accepted and now raise.
- I changed one existing test. `test_bind_objects` (from 2021, before #1013) passes `"bar"` for a field fixed to `"ignored"`; it now passes `"ignored"`. If ignoring the mismatch of elements is deliberate, please close this.
- Repeated spaces inside a fixed `xs:token` element (`a  b` for `a b`) also raise now, although the schema type collapses them. The check only strips the ends, for attributes too.
- With classes generated from a schema, empty elements and other notations of the same value (`1.5` for `1.50`, ` 01 ` for `1`) are still accepted.

Tests on Windows with Python 3.13: the full suite with the docs has 1396 passed, 23 skipped. Both new tests fail without the change. ruff is clean, and mypy 1.18.2 reports nothing new for `element.py`. I have not run the samples or the W3C suite.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 🛫 Checklist

- [ ] Updated docs
- [x] Added unit-tests
