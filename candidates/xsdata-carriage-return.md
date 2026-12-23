fix(serializer): keep carriage returns with the native writer

## 📒 Description

`XmlEventWriter` writes a carriage return in element text as it is. XML parsers read that as a newline, so the text changes on a round trip. `LxmlEventWriter` writes `&#13;` and keeps it.

```python
from dataclasses import dataclass
from xsdata.formats.dataclass.parsers import XmlParser
from xsdata.formats.dataclass.serializers import XmlSerializer
from xsdata.formats.dataclass.serializers.writers import LxmlEventWriter, XmlEventWriter

@dataclass
class Note:
    value: str

note = XmlParser().from_string("<Note>one&#13;\ntwo</Note>", Note)
for writer in (LxmlEventWriter, XmlEventWriter):
    xml = XmlSerializer(writer=writer).render(note)
    print(repr(XmlParser().from_string(xml, Note).value))
```

```
'one\r\ntwo'
'one\ntwo'
```

`XmlEventWriter` is the default when lxml is not installed. Attribute values are not affected.

## 🔗 What I've Done

`XMLGenerator.characters()` only escapes `&`, `<` and `>`. The native writer now writes each carriage return in text and tails as `&#13;`, the same output as lxml. The new test compares both writers and reads the result back.

## 💬 Comments

I found this by comparing random objects before and after a round trip through both writers and both parsers. After the change, 600 random objects came back with their carriage returns intact.

The full test suite has 1367 passed and 2 failed on Windows with Python 3.13. The same 2 tests (`test_get_cache_file` and `test_wrapper.py::test_xml_documents`) fail without the change.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 🛫 Checklist

- [ ] Updated docs
- [x] Added unit-tests
