# Progress

Updated 2026-12-22 03:00 UTC. Read `agent/INSTRUCTIONS.md` first.

## Where things stand
- PR #1 (`claude/jolly-babbage-yxxvxo`, `33facc6`): 14 ready changes, 5 to discuss, 2 dropped. Folder `contributions/`.
- PR #2 (`claude/more-contributions`, `bcfc37f`): 5 ready changes, 1 to discuss. Folder `contributions-2/`.
- Test evidence and gaps are in the README of each folder. Nothing in them is unfinished except publishing.
- Rechecked 2026-12-22 02:45 UTC: all 8 upstream default branches are still at the tested commits, and no recent open
  PR duplicates a first PR. scikit-rf #1542 edits the same MDIF reader for another bug, so a conflict is possible.
- No forks and no upstream PRs exist yet.

## Blocked
- **Forks and upstream PRs** need the user's GitHub login: `gh` is not installed on their computer and Chrome was
  signed out. Fix, once: run `contributions-2/publish.sh` with a logged-in `gh` (see the README there). It creates
  7 forks, pushes 19 branches and opens 7 PRs. A cloud run cannot do this unless it has access to the forks.

## Next actions
1. See whether forks exist: `https://api.github.com/users/grumpyboomer/repos`. If so, list PRs with
   `https://api.github.com/search/issues?q=author:grumpyboomer+type:pr`, fill in `DASHBOARD.md`, follow up on reviews.
2. If this run can create forks and PRs itself, publish the first PR of each project as `publish.sh` does. Try once;
   if refused, record it and go on.
3. Find and prepare new candidates in **other** projects than those in the dashboard. Save each as
   `candidates/<project>-<topic>.patch` (from `git format-patch`) and `.md` (title, blank line, PR body), and record
   upstream commit, commands and results here.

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
