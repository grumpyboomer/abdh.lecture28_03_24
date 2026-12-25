Fix missing time signatures in save_score_midi with "time_sig_change"

`save_score_midi(..., anacrusis_behavior="time_sig_change")` changes the time signature for incomplete measures so that beats and downbeats stay coherent. Three things go wrong at the moment:

- The regular time signatures of the score are never written. `ts_changing_time` starts out with the times of all time signatures, so the last loop skips every one of them. A 3/4 score without incomplete measures gives a MIDI file without any time signature.
- After an incomplete measure, the export does not go back to the regular time signature if there is any other time signature later in the score. A 4/4 score with a pickup of one beat and a change to 3/4 later on is written as 1/4 for the whole file.
- The number of beats is truncated, so a pickup of an eighth note in 4/4 becomes 0/4 (there was a TODO about this).

```python
import partitura as pt
import partitura.score as score

part = score.Part("P1", quarter_duration=1)
part.add(score.TimeSignature(4, 4), 0)
part.add(score.TimeSignature(3, 4), 9)
start = 0
for i, duration in enumerate([1, 4, 4, 3, 3]):
    part.add(score.Measure(number=i + 1), start, start + duration)
    part.add(score.Note("C", 4, voice=1), start, start + duration)
    start += duration

mid = pt.save_score_midi(part, None, anacrusis_behavior="time_sig_change")
print([m for m in mid.tracks[0] if m.type == "time_signature"])
# before: 1/4 at the start, nothing else
# after:  1/4 at 0, 4/4 at 1, 3/4 at 9
```

The time signatures are now collected in one function: the ones in the score, one for each incomplete measure, and the regular one again after it. If a measure is not a whole number of beats, shorter beats are used (1/8 for the pickup of an eighth note, 7/8 for 3.5 beats). A length that still does not fit with 128th notes, for example part of a triplet, is rounded. The other two modes are not changed.

**Tests**

- Three new tests, which fail without the change. The existing `test_timesigchange` passes unchanged.
- Full suite on Windows, Python 3.10 and 3.13: 304 passed, 1 skipped, 20 failed, and `test_m21_import.py` was not collected because music21 is not installed. On 3.13, the same 20 tests fail without the change (in `test_harmony.py` and `test_urlload.py`; the ones I looked at are `PermissionError`s).
- I also checked that every measure is exactly one bar of the exported time signature. For 1500 random parts, 1452 had wrong bars before and 0 after. For the parts in `tests/data/musicxml`, 75 had wrong bars before and 1 after: in `test_ts_map_ts_starts_not_at_zero.xml` the first time signature comes after the first measure, so there is still nothing to write at the start.
- `black` is clean on `partitura/io/exportmidi.py`.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
