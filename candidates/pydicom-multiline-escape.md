Write an escape sequence for each line of text with ISO 2022 IR 149 / IR 58 code extensions

<!-- NOT SUBMITTED. pydicom's PR template rejects AI-only PRs and requires a
human-written summary and a line-by-line human review of AI-generated code.
The owner must review the patch, rewrite the Summary below in their own words,
and open the PR (as a draft first, as the template asks). -->

#### Summary
(The owner should write this paragraph.) Draft facts: with `Specific Character Set` set to
`\ISO 2022 IR 149` (Korean) or `\ISO 2022 IR 58` (GB2312), pydicom writes the `ESC $ ) C` /
`ESC $ ) A` escape sequence only once, at the start of a text value. When reading, CR, LF, TAB
and FF reset the encoding (PS3.5 6.1.2.5.3, and `_decode_escaped_fragment` does exactly that), so
every line after the first comes back as Latin-1 mojibake. pydicom cannot read back an LT, ST or
UT value with Korean or Chinese text on a second line that it wrote itself:

```python
ds = Dataset(); ds.SpecificCharacterSet = ["", "ISO 2022 IR 149"]
ds.StudyComments = "Hong\r\n홍길동"   # written as b"\x1b$)CHong\r\n\xc8\xab..."
# read back: "Hong\r\nÈ«±æµ¿"
```

No existing issue or PR found (searched "euc_kr", "Korean", "escape sequence newline",
"TEXT_VR_DELIMS"). Related: #2383 / #2385 (the IR 58 escape sequence for single-line values).

#### Further details
`encode_string` now splits a value that contains one of `TEXT_VR_DELIMS` (only when there are
several encodings) and encodes each line on its own, so each line gets its own escape sequence.
Japanese (`iso2022_jp`) output is unchanged, because Python's codec already switched back before
each line break.

#### Tasks
- [ ] Author has created all code and/or has reviewed AI-generated code line by line  ← owner
- [x] Unit tests added that reproduce the issue or prove feature is working
- [x] Fix or feature added
- [x] Code typed and mypy shows no errors (same 6 pre-existing errors in numpy-related modules before and after; none in charset.py)
- [x] Documentation updated (release note in v3.1.0.rst)
- [x] Unit tests passing and overall coverage the same or better

Tests (Windows, Python 3.13, upstream `cce2e794`): `tests/test_charset.py::test_multi_line_text_with_code_extensions`:
4 cases. Without the fix, 3 fail (IR 149 ×2, IR 58) with the mojibake shown above and the IR 87 control
case passes. With the fix, all 4 pass. Full suite: 3772 passed, 696 skipped, 5 errors (missing `pyfakefs`
fixture `fs` locally, same without the fix). `ruff check` and `ruff format --check` 0.15.12: clean.

This change was prepared with AI assistance (Claude Code), found by a randomized write/read round trip.
