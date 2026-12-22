# Progress

Updated 2026-12-22 02:58 UTC. Read `agent/INSTRUCTIONS.md` first.

## Where things stand
- PR #1 (`claude/jolly-babbage-yxxvxo`, `33facc6`): 14 ready changes, 5 to discuss, 2 dropped. Folder `contributions/`.
- PR #2 (`claude/more-contributions`, `bcfc37f`): 5 ready changes, 1 to discuss. Folder `contributions-2/`.
- Test evidence and gaps are in the README of each folder. Nothing in them is unfinished except publishing.
- Published 2026-12-22 02:50 UTC from the user's computer with `gh`: 7 forks under grumpyboomer, 19 `fix/*` branches, 7 PRs
  (see DASHBOARD.md). All upstream branches were still at the tested commits, and no duplicate was found.
- Each of the 7 new tests was rerun on Windows, Python 3.13: passes with the fix, fails without it. Only the affected test
  files were rerun there; the full-suite results are in the READMEs.
- CI at 02:54 UTC: no failures. berserk complete and green; python-can, scikit-rf, cantools, pymodbus, python-chess still
  running or partly waiting; f1tenth has no checks yet (may need a maintainer's approval).
- scikit-rf #1542 (someone else's) edits the same reader. If it is merged first, ours may need a rebase.

## Blocked
Nothing known. Not tested yet: whether a cloud run can push to the forks' `fix/*` branches, comment on upstream PRs, fork
new projects and open PRs. The first cloud run should find out with the work at hand and write the answer here. What it
cannot do, it leaves ready under "Needs the user's computer" below.

## Needs the user's computer
None.

## Next actions
1. Check the 7 PRs: CI, conflicts, comments. The public API works without a login, 60 requests per hour. Fix real failures.
2. Find out what this environment may do (see Blocked).
3. Find and prepare new candidates in **other** projects than those in the dashboard. Save each as
   `candidates/<project>-<topic>.patch` (from `git format-patch`) and `.md` (title, blank line, PR body), and record
   upstream commit, commands and results here. At most 3 more PRs (limit: 10 open).
4. When a first PR is merged or answered favourably, rebase, retest and open the project's next one.

## Current investigations
None.

## Prepared by this agent
None yet.

## Rejected (do not repeat without new evidence)
| Finding | Reason |
|---|---|
| berserk 09, streamed text handler | No public method returns streamed text |
| f1tenth 17, collinear rays | No beam changed in 4.3 million |
| scikit-rf `Network.inv`, complex impedances | Already in open PR #1547 |
| scikit-learn #20032 | Two others offered, no design chosen |
| ezdxf, gpxpy, bitstring | Randomized tests found no bug |
| pyshp, tinytag | Do not accept AI-assisted work |

## Reviewer feedback
None yet.

## Log
- 2026-12-22: created this branch, the lock (tested: busy, wrong owner, race, stale, expired) and the instructions.
- 2026-12-22: removed private session links from the commit messages; opened the 7 PRs; created the hourly cloud task.
