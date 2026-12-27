Keep metadata values that are 0 when serializing

Numbering sentences from zero loses the id of the first one:

```python
for i, sentence in enumerate(sentences):
    sentence.metadata["sent_id"] = i
```

The first sentence is written as `# sent_id` instead of `# sent_id = 0`, because the serializer treats 0 like a missing value. When the file is parsed again, that line is skipped as a comment without a value, so the sentence has no `sent_id` at all. The same happens with `0.0`.

Now 0 is written like any other number (numbers in metadata have worked since #64). `False` is written as `# key = False`, just as `True` already was. `None` and empty strings are still written as `# key`; I added a test for that, too.

**Checks** (Windows, Python 3.13)
- `test_zero_metadata` fails without the change.
- pytest: 173 passed, 1 failed. `test_readme` fails without the change too (a temporary file is still in use on Windows).
- flake8, isort and mypy are clean; coverage is still 100%.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
