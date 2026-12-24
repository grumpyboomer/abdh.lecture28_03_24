fix(serializer): write tokens of compound fields without a list

## 📒 Description

If a compound field can hold only one value, and one of its choices is an `xs:list`, the parsed object can't be written back.

```python
@dataclass
class Item:
    a_or_b: int | list[str] | None = field(
        default=None,
        metadata={
            "type": "Elements",
            "choices": (
                {"name": "a", "type": int},
                {"name": "b", "type": list[str], "default_factory": list, "tokens": True},
            ),
        },
    )
```

`<Item><b>x y</b></Item>` is parsed as `Item(a_or_b=['x', 'y'])`. Then:

| | before | after |
|---|---|---|
| write XML | `XmlElements undefined choice: a_or_b for <class 'str'>` | `<Item><b>x y</b></Item>` |
| parse the written JSON | `Unknown property Item.a_or_b` | `Item(a_or_b=['x', 'y'])` |

## 🔗 What I've Done

- The XML serializer only goes through the values one by one if the field is a list. Otherwise the list is a single value.
- The JSON parser accepts a list for such a field if one of its choices has tokens.
- `test_convert_choice_with_raw_value` passed a list of values to a field that wasn't declared as a list. I added `factory=list` to it.

## 💬 Comments

I found this with random schemas (run on b386125, not repeated since): generate the classes, parse documents that lxml validates, and write them. 1 of 299 schemas failed with this error before and none after; the other results are the same.

Tests on Windows with Python 3.13, on c221674: `tests` and the docs doctests have 1414 passed, 23 skipped. `test_convert_choice_with_raw_value` and `test_find_var`, which I extended, fail without the change. ruff is clean on the changed files. I have not run the samples or the W3C suite. The code generator is not changed.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 🛫 Checklist

- [ ] Updated docs
- [x] Added unit-tests
- [ ] Opened PRs in [samples] and [w3c], if CI reports output changes

[samples]: https://github.com/tefra/xsdata-samples
[w3c]: https://github.com/tefra/xsdata-w3c-tests
