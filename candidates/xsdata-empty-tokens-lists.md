fix(serializer): write empty tokens lists of repeated elements

## 📒 Description

An empty element of a list type is valid (`xs:list` allows zero items), but xsdata can't always write back what it has read.

```python
@dataclass
class Root:
    a_or_b: list[int | list[str]] = field(
        default_factory=list,
        metadata={
            "type": "Elements",
            "choices": (
                {"name": "a", "type": int},
                {"name": "b", "type": list[str], "default_factory": list, "tokens": True},
            ),
        },
    )
```

`<Root><a>1</a><b>x y</b><b/></Root>` is parsed as `[1, ['x', 'y'], []]`. Writing it:

- before: ``SerializerError: XmlElements undefined choice: `a_or_b` for `<class 'list'>` ``
- after: `<Root><a>1</a><b>x y</b><b/></Root>`

Repeated elements with a `sequence` number lose the empty items without an error: `[[], [1]]` is written as `<a>1</a>`. Without a `sequence` number they are written.

## 🔗 What I've Done

- `find_value_choice` returns the first tokens choice for an empty list if there is no nillable one.
- The serializer writes an empty item of a list field, or of a compound field, as an empty element.

Single, non-repeated tokens fields work as before: an empty list is not written (#902).

## 💬 Comments

- I changed one existing assertion: `test_find_value_choice` expected no choice for `[]`. If that is deliberate, please close this.
- If a compound field has several tokens choices, an empty list doesn't say which one it was, so the first one is written.

I found this with random schemas: generate the classes, parse documents that lxml validates, and write them. Of 969 schemas, 62 failed with a serializer error before and 9 after; no schema that worked before fails now.

Tests on Windows with Python 3.13: the full suite with the docs has 1401 passed, 23 skipped. The new and changed tests fail without the change. ruff is clean, and so is mypy 1.18.2 on the two changed modules. I have not run the samples or the W3C suite.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 🛫 Checklist

- [ ] Updated docs
- [x] Added unit-tests
