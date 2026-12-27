Keep the points of a CAMM track from drifting away from the video

When a CAMM track is built for the upload, the time between two measurements is truncated to a whole number of ticks of the media timescale. Readers add these durations up, so the lost fractions add up, too, and the points get earlier and earlier compared to the video. Even exact intervals lose a tick through floating point, e.g. 0.1 s at 1000 ticks per second becomes 99.

I built tracks of 30 minutes with `camm_sample_generator2` and read them back with `extract_camm_info`. Largest error of a point:

| movie timescale | GPS rate | before | after |
|---|---|---|---|
| 1000 | 5 Hz | 3.44 s | 0.0000 s |
| 1000 | 10 Hz | 8.34 s | 0.0000 s |
| 1000 | 18.17 Hz | 1.17 s | 0.0005 s |
| 90000 | 10 Hz | 0.09 s | 0.0000 s |

So it matters for videos with a coarse timescale, such as the 1000 that ffmpeg writes by default, and more than about one point per second. Tracks with exactly one point per second were not affected.

**Change:** the times are rounded to ticks, and a duration is the difference of two rounded times. The error of each point is then at most half a tick, wherever it is in the track. `check_point_times` uses the same function, so that `process` and `upload` still agree on which gaps are too long.

**Tests** (Windows, Python 3.13)
- `test_sample_times_do_not_drift` covers 4 timescales and 4 rates. Without the change it fails for all rates but 1 Hz.
- `tests/unit`: 2241 passed, 46 skipped. I did not run the CLI and integration tests.
- ruff, usort and mypy are clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
