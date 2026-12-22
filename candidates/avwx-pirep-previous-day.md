Date PIREP times that are still ahead to the previous day

## Description

PIREPs give the time as hhmm only, and it is always taken as today (UTC). Shortly after midnight, a PIREP with `/TM 2350` is therefore dated almost 24 hours in the future.

The docstring of `parse_date` says "assumes hhmm format with current or previous day", but the previous day was never used. Now a PIREP time that is more than one hour ahead of the current time is dated to the previous day. The hour leaves room for small clock differences.

Not changed: when a target date is given (`issued`), it is used as it is. A report from just after midnight that is parsed on a clock still just before midnight is also dated as before.

The change is in `pirep.py` and not in `parse_date`, because #94 also calls `make_timestamp(time_only=True)` for METAR trends, which can be in the future.

`tests/parsing`, `tests/current` and `tests/forecast`: 1084 passed on Windows with Python 3.13. 2 of the 4 new cases fail without the change; the other 2 check that recent times stay on the same day.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## Checklist

- [x] Tests covering the new functionality have been added
- [x] Documentation has been updated OR the change is too minor to be documented
- [x] Changes are listed in the `CHANGELOG.md` OR changes are insignificant (not listed: the file ends at 1.8.20)
