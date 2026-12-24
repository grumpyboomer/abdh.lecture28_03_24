fix(parser): keep bytes, formatted and nil values in mixed content

## 📒 Description

A valid document can't be parsed if an element with mixed content has a child of type `xs:hexBinary` or `xs:base64Binary`.

```python
@dataclass
class Mixed:
    content: list[object] = field(
        default_factory=list,
        metadata={
            "type": "Wildcard",
            "namespace": "##any",
            "mixed": True,
            "choices": (
                {"name": "hex", "type": bytes, "format": "base16"},
                {"name": "num", "type": int, "nillable": True},
            ),
        },
    )
```

| | before | after |
|---|---|---|
| `<Mixed>a<hex>0AFF</hex></Mixed>` | `ConverterError: Unknown format 'None'` | parsed, and written as it was |
| `<Mixed>a<num xsi:nil="true"/></Mixed>` | written as `<num/>`, invalid | written with `xsi:nil="true"` |

Dates with a custom format lose it in the same place.

## 🔗 What I've Done

`prepare_generic_value` wraps the parsed value of a choice in an `AnyElement`, but doesn't know the choice. For mixed content it now looks the choice up by its name, uses its format to write the text, and keeps `xsi:nil` for a nillable one.

## 💬 Comments

- This also merges cleanly with #1349, and the tests pass with both. That one is about nil elements with class types, this one about nil simple values in mixed content.
- `xs:QName` values in mixed content are still written as `{uri}name`. I left that as it is.

I found this with random schemas: generate the classes, parse documents that lxml validates, and write them. On b386125, 8 of 300 schemas failed with this error before and none after. I have not repeated that on the current main.

Tests on Windows with Python 3.13, on cf8e854: `tests` has 1401 passed, 23 skipped. The new test fails without the change. ruff is clean, and mypy reports nothing for the changed module. I have not run the samples or the W3C suite.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 🛫 Checklist

- [ ] Updated docs
- [x] Added unit-tests
