fix(codegen): keep nillable for elements of user-defined simple types

## 📒 Description

The generator loses `nillable="true"` of an element if its type is a simple type defined in the schema (a restriction, list or union). It is kept for built-in types, enumerations and complex types.

```xml
<xs:simpleType name="Price">
  <xs:restriction base="xs:decimal"><xs:minInclusive value="0"/></xs:restriction>
</xs:simpleType>
<xs:element name="item"><xs:complexType><xs:sequence>
  <xs:element name="price" type="Price" nillable="true"/>
</xs:sequence></xs:complexType></xs:element>
```

Parsing the valid document `<item><price xsi:nil="true"/></item>` and writing it again:

| | field | parsed | written |
|---|---|---|---|
| before | `price: Decimal` | `Item(price='')` | `<item><price/></item>`, invalid |
| after | `price: Decimal \| None`, `"nillable": True` | `Item(price=None)` | `<item><price xsi:nil="true"/></item>` |

With compound fields, a nil element of such a type can also fail to parse, with `Unknown property`.

## 🔗 What I've Done

`copy_attribute_properties` replaces the restrictions of the attr with those of the simple type. `Restrictions.merge` leaves out `nillable` on purpose, so the method now keeps the flag of the attr itself, as it does for the occurrences.

Repeated elements of a list type needed two more changes, because they now get the type hint `list[list[int] | None]`. The generator already writes that hint for a repeated nillable `xs:NMTOKENS`, and those classes can't be used today: `Xml Element does not support typing list[list[str] | None]`.

- `evaluate_element` accepts the optional inner list.
- The serializer writes a `None` item as a nil element, also in the first position. For an empty outer list it writes nothing; it would write one nil element.

## 💬 Comments

- Generated code changes for schemas with such elements: the fields get `| None` and `"nillable": True`.
- As for built-in types, an unset nillable field is written as a nil element, unless optional fields are ignored.
- The parser still reads a nil list element as `[]`, not `None`. I left that as it is.

I found this with random schemas: generate the classes, parse documents that lxml validates, write them and validate again. Among the schemas that failed before, no valid document fails with `Unknown property` any more. Other differences remain that have nothing to do with this change.

Tests on Windows with Python 3.13: the full suite with the docs has 1400 passed, 23 skipped. The new and extended tests fail without the change. ruff is clean, and so is mypy 1.18.2 on the three changed modules. I have not run the samples or the W3C suite.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 🛫 Checklist

- [ ] Updated docs
- [x] Added unit-tests
