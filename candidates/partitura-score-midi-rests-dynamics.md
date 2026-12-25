Fix save_score_midi for parts without notes and notes before the first dynamic

Two problems in `save_score_midi`:

- A score with a part that has only rests cannot be exported: `KeyError: <partitura.score.Part object ...>`, because parts without notes have no track. `tests/data/musicxml/test_clefs_tss.xml` is an example. Such a part is now skipped, and a score without any note gives an empty track.
- Notes before the first `Dynamic` get the velocity of the *last* one (`np.searchsorted(...) - 1` is -1 there). They now keep the default `velocity`.

**Tests**: three new tests, which fail without the change. Full suite on Windows, Python 3.13: 304 passed, 1 skipped, 20 failed (PermissionErrors on temporary files, the same without the change), test_m21_import.py not collected (no music21). black is clean on exportmidi.py.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
