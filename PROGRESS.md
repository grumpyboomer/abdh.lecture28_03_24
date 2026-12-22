# Progress

Updated 2026-12-22 04:05 UTC. Read `agent/INSTRUCTIONS.md` first.

## Where things stand
- PR #1 (`claude/jolly-babbage-yxxvxo`, `33facc6`): 14 ready changes, 5 to discuss, 2 dropped. Folder `contributions/`.
- PR #2 (`claude/more-contributions`, `bcfc37f`): 5 ready changes, 1 to discuss. Folder `contributions-2/`.
- Test evidence and gaps are in the README of each folder. Nothing in them is unfinished except publishing.
- Published 2026-12-22 02:50 UTC from the user's computer with `gh`: 7 forks under grumpyboomer, 19 `fix/*` branches, 7 PRs
  (see DASHBOARD.md). All upstream branches were still at the tested commits, and no duplicate was found.
- Each of the 7 new tests was rerun on Windows, Python 3.13: passes with the fix, fails without it. Only the affected test
  files were rerun there; the full-suite results are in the READMEs.
- CI at 03:02 UTC: python-can, scikit-rf, cantools and berserk green; python-chess green;
  pymodbus and f1tenth: see Blocked. No comments or reviews yet.
- scikit-rf #1542 (someone else's) edits the same reader. If it is merged first, ours may need a rebase.

## Blocked
- **Cloud runs cannot do this work** (tested 2026-12-22): their GitHub access covers only the user's own repositories, and
  asking for more was refused. The cloud task is paused. Runs now happen on the user's computer.
- pymodbus #3203: 4 macOS jobs were cancelled after 15 minutes with no step run (no runner available). Not caused by the
  change; Linux and Windows pass. Only a maintainer can rerun them. Do not comment just for this.
- f1tenth #177: its checks wait for a maintainer's approval.

## Next actions
1. Check the 8 PRs with `gh`: CI, conflicts, comments, reviews. Fix real failures.
2. Find and prepare new candidates in **other** projects than those in the dashboard. Save each as
   `candidates/<project>-<topic>.patch` (from `git format-patch`) and `.md` (title, blank line, PR body), and record
   upstream commit, commands and results here. Open the PR when every rule is met. At most 2 more PRs (limit: 10 open).
3. When a first PR is merged or answered favourably, rebase, retest and open the project's next one.

## Current investigations
None.

## Prepared by this agent
- **canmatrix #980**, dbf cycle times (base `development`, upstream 1518374, commit 5d194947e2). Found with a round trip of random
  databases through all formats. Suite on Windows, Python 3.13: 526 passed before, 528 after; 50 errors before and after from
  over-long test names. Both new tests fail without the fix.
  - Seen in the same round trip, not reported: `.xls` loses signedness, offset, and digits of the factor after the sixth
    (`%g` in `xls_common.get_signal`); `.dbf` loses the start value, and its `if` for GenSigStartValue has a misplaced
    bracket. dbf min/max rounding is already in open PR #966. Wait for the answer to #980 before proposing more there.

## Rejected (do not repeat without new evidence)
| Finding | Reason |
|---|---|
| berserk 09, streamed text handler | No public method returns streamed text |
| f1tenth 17, collinear rays | No beam changed in 4.3 million |
| scikit-rf `Network.inv`, complex impedances | Already in open PR #1547 |
| scikit-learn #20032 | Two others offered, no design chosen |
| ezdxf, gpxpy, bitstring | Randomized tests found no bug |
| pygraphistry #2800 | Claimed; maintainers chose an implementation |
| asammdf #1429, #1340, #1372 | Fixed by #1430; reporter offered a PR; fixed by the maintainer |
| GitHub searches for "help wanted" and "good first issue" | Mostly tiny or new repositories. Testing established libraries directly works better |
| mido, canopen, bincopy, intelhex | Few or no merges since September, or a large PR backlog |
| pyshp, tinytag | Do not accept AI-assisted work |
| tomlkit 0.15.3 | 3000 random round trips and 4000 random edit sequences (set, delete, append, insert, pop) found no bug |
| pint 0.26.2 | 3000 random format/parse round trips (all format specs) and 3000 conversion checks found only harmless prefix-symbol collisions (nanomile = nmi) |
| icalendar | CONTRIBUTING says maintainers cannot handle the PR volume and asks for peer reviews instead of new PRs |
| pysubs2 1.9.1 | Maintainer closes AI-assisted edge-case PRs without a real use case (#114, #115). Seen, not reported: MicroDVD read with explicit `fps` keeps the `{1}{1}fps` line as a subtitle |

## Reviewer feedback
None yet.

## Log
- 2026-12-22: created this branch, the lock (tested: busy, wrong owner, race, stale, expired) and the instructions.
- 2026-12-22: removed private session links from the commit messages; opened the 7 PRs; created the hourly cloud task.
- 2026-12-22: tested the cloud task, paused it, moved the hourly runs to the user's computer.
- 2026-12-22: opened canmatrix #980. All CI that has run is green, except the pymodbus macOS jobs (see Blocked).
- 2026-12-22 03:30 (run-20261222T0324Z): all 8 PRs open, mergeable, no comments or reviews. CI unchanged: green except pymodbus macOS (cancelled) and canmatrix/f1tenth (no checks run yet).
- Tip: `gh` prints hints on stderr. Do not merge it into captured output with `2>&1`.
