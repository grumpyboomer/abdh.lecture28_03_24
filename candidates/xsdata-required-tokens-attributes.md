fix(serializer): write required attributes with empty lists

## 📒 Description

A required attribute of an `xs:list` type may be empty, but it is dropped when the document is written. The result is invalid.

```xml
<xs:simpleType name="L"><xs:list itemType="xs:int"/></xs:simpleType>
<xs:element name="At">
  <xs:complexType><xs:attribute name="a" type="L" use="required"/></xs:complexType>
</xs:element>
```

| | before | after |
|---|---|---|
| `<At a=""/>` is written as | `<At/>` | `<At a=""/>` |

## 🔗 What I've Done

- The generator adds `"required": True` to these attributes. Until now it did that for list fields only if they are elements.
- The serializer writes an empty list as `""` if the attribute is required. Optional ones are still left out.

## 💬 Comments

- Classes generated before need to be generated again to get the fix.
- 2378717 limited `required` to elements. If that was on purpose for attributes, tell me and I'll look for another way.

I found this with random schemas (run on b386125, not repeated since): generate the classes, parse documents that lxml validates, and write them. 8 of 299 schemas had a missing required attribute before and 1 after; the other results are the same. The remaining one is a different problem: elements with `xsi:nil="true"` lost their attributes.

Tests on Windows with Python 3.13, on 2e540f6: `tests` and the docs doctests have 1416 passed, 23 skipped. The two new tests fail without the change. ruff is clean. I have not run the samples or the W3C suite, and the generated samples may need an update.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 🛫 Checklist

- [ ] Updated docs
- [x] Added unit-tests
