Fix negative duration offsets, optional offsets and pitch limits in data augmentation

Four problems in `miditok.data_augmentation`, all in how the offsets are handled:

```python
from symusic import Note, Score, Track
from miditok.data_augmentation import augment_score, augment_score_multiple_offsets

score = Score(480)
track = Track("", 0, False)
track.notes.append(Note(0, 480, 60, 80))
score.tracks.append(track)

augment_score(score, duration_offset=-0.5).tracks[0].notes[0].duration  # 481, should be 240
augment_score_multiple_offsets(score, pitch_offsets=[2])  # TypeError: 'NoneType' object is not iterable
```

- `augment_score()` clipped a duration offset in beats to at least 1 tick, so every negative offset made the notes one tick longer. It is now rounded, as `augment_score_multiple_offsets()` does. That method and `augment_dataset()` convert the offsets themselves and were not affected. A positive offset that rounds to 0 ticks now changes nothing, before it added 1 tick.
- The offsets are documented as optional (`None` by default), but leaving one out raised the `TypeError` above, in `augment_dataset()` too.
- `augment_dataset()` accepts `data_path` as a string according to its signature, but called `data_path.glob()` on it.
- The pitch limits skipped tracks without notes, but the programs they were paired with did not. With an empty piano track before a flute track, the flute got the range of the piano, so offsets out of its tessitura were kept. With `restrict_on_program_tessitura=False`, a score with only drums raised `ValueError: min() iterable argument is empty`. It now gives the same offsets as with `True`.

### Tests

I added 14 cases to `tests/test_data_augmentation.py`; 10 of them fail without the fix, the other 4 record behaviour that stays the same. On Windows with Python 3.13 and tokenizers < 1.0, the test files pass (6468 passed, 7 skipped) except `test_methods.py` and `test_pytorch_data_loading.py`, which I did not run because PyTorch was not installed. `ruff check` on the changed files and `ruff format --check` are clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
