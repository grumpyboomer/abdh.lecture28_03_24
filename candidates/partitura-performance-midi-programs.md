Fix order of program changes and lists of parts in save_performance_midi

Three problems in `save_performance_midi`:

- Program changes are written after the notes that start at the same time, so the first note of a track is played with the wrong instrument.
- A list of `PerformedPart` objects, which the docstring and the error message allow, raises `UnboundLocalError` (`performed_parts = performed_parts`).
- A `PerformedPart` without notes and controls raises `IndexError`.

**Tests**: three new tests, which fail without the change. Full suite on Windows, Python 3.13: 304 passed, 1 skipped, 20 failed (PermissionErrors on temporary files, the same without the change), test_m21_import.py not collected (no music21). black is clean on exportmidi.py.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
