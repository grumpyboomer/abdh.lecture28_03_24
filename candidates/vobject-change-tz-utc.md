change_tz: convert every UTC date-time with utc_only, and reject unknown time zones

Two problems in `vobject/change_tz.py`:

1. **`utc_only` misses most UTC tzinfos.** `change_tz()` compares `dt.tzinfo == utc_tz`, and the default `utc_tz` is dateutil's `tzutc()`. Date-times in `datetime.timezone.utc`, `pytz.utc` or `ZoneInfo("Etc/UTC")` are not equal to it, so they are left unconverted. This also affects files: an event with `DTSTART;TZID=Etc/UTC:...` is read as `ZoneInfo("Etc/UTC")` and is skipped by `change_tz --only-utc`. The fix uses `vobject.icalendar.tzinfo_eq()`, the same test `dateTimeToString()` uses to decide whether to write a `Z`, so exactly the date-times vobject would write as UTC are converted.
2. **A misspelled time zone converts to local time.** `tz.gettz("Europe/Berln")` returns `None`, and `dt.astimezone(None)` converts to the computer's local zone, so `change_tz events.ics Europe/Berln` silently writes local times (on the machine I tested, `TZID=Arab Standard Time`). `convert_events()` now raises `ValueError`, and the command exits with `change_tz: unknown timezone: Europe/Berln (use -l to list time zones)` before writing anything.

The existing `test_change_tz_utc_only` could not catch the first problem: aware datetimes compare equal across zones, so it passes whether or not the value was converted. The new tests also check the resulting tzinfo.

Tests: 7 new cases (5 UTC tzinfos, a parsed `TZID=Etc/UTC` event, unknown zone via `convert_events()` and via `main()`). Without the fix, 7 of them fail (the dateutil `tzutc()` case passes, as before). With it, `tests/test_change_tz.py` passes (11).

Checks run (Windows, Python 3.13):
- `pytest`: 1310 passed, 1 skipped; `tests/test_cli.py` passes with the venv's `Scripts` on `PATH` (without that, its 2 tests fail the same way on master because the console scripts are not found).
- black 26.5.1 (`--target-version=py310`), isort 8.0.1, flake8 7.3.0 and pylint 4.1.4 on the changed files: clean.

`branch-0.9` has the same `dt.tzinfo == utc_tz` comparison and the same `tz.gettz()` call; I have not tested there.

This change was prepared with AI assistance (Claude Code, an AI agent working for this account). The checks above were run as described.
