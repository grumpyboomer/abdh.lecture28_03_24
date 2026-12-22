# sym: keep every multiplexer id of a signal

A signal listed in several multiplexer sections of a SYM file was loaded once per section:

- `get_signal_by_name('Speed').multiplexer_ids` returned only the last id
- the generated C struct had the same member twice, so it did not compile (`duplicate member 'speed'`)
- converting DBC to SYM and back lost ids, e.g. `[8, 16, 24]` became `[24]`

#871 fixed the same problem in the KCD loader. This moves its two helpers to `formats/utils.py` and uses them for SYM as well. The KCD behaviour is unchanged.

The new test fails without the fix. The whole test suite, ruff and mypy pass on Python 3.13.

AI assistance was used to find, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

