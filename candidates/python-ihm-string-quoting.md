Quote strings correctly in mmCIF output

`CifWriter` quotes strings with Python's `repr()`. mmCIF has no escape characters, so strings are changed or the file cannot be read back:

| Value | Written | Read back (before) |
|---|---|---|
| `the 5' end of "X"` | `'the 5\' end of "X"'` | `CifParserError` |
| `5'-"UTR"` | `'5\'-"UTR"'` | `5\'-"UTR"` |
| `C:\data\my file.pdb` | `'C:\\data\\my file.pdb'` | `C:\\data\\my file.pdb` |
| `#1` | `#1` | `CifParserError` (taken as a comment) |

Values with a tab, or starting with `;` at the start of a line, were also written without quotes and failed.

Now the string is written as it is, between quotes that cannot end it early (a quote only ends a string if whitespace follows). If neither `'` nor `"` is possible, it is written as a multiline string, as is a string with a carriage return. A value that starts with `#`, `;` or `$` or contains a tab is quoted, and the reserved words are matched in any case (`DATA_foo`), since other readers ignore case. All existing assertions about the output still hold.

I also avoid a quote followed by `#` inside a string, because GEMMI ends the string there.

Not changed: a string with a line that starts with `;` still cannot be written, and a trailing newline is still lost.

**Checks** (Windows, Python 3.13)
- The two new tests and the extended `test_repr` fail without the change.
- Full suite: 921 passed, 38 skipped, 1 failed. `test_validator_example` fails without the change too (it downloads a file, and certificates are not set up here).
- I could not build the C extension here, so only the Python tokenizer was tested.
- 20000 random strings (quotes, spaces, tabs, backslashes, `#;$_[]?.`) were read back unchanged by both `CifReader` and GEMMI. Before, 9251 of them were wrong or unreadable in GEMMI.
- flake8 with the options from CI is clean on the changed files.
- Writing a loop of 60000 atom-like rows takes roughly 10 to 20% longer (0.25 s to about 0.29 s).

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
