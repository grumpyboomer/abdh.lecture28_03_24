# 20 contributions for review • 22 December 2026

19 new changes plus the earlier exporter fix, numbered 00. None have been posted. All are independent against the revisions recorded in info.json. The strongest starting choices are 01, 06 and 13. Start with a change you can explain, verify it locally, and check the current review queue. Avoid sending a batch to one maintainer. The maintainer may prefer to combine related changes.

## Recommended first reviews

| ID | Project | What to check |
|---|---|---|
| 01 | python-chess | A drop on a root board or capture on a rewound copy changes the original board's history. Both regression cases protect saved pockets. |
| 06 | Berserk | An explicit timezone offset can move a tournament across midnight. UTC conversion is tested in both directions. |
| 13 | F1TENTH Gym | Map rays and opponent rays should start at the same sensor position. The included test measures a 0.4 m discrepancy at two headings. |

## Source and submission links

| Project | Fork under grumpyboomer | Check before opening a PR | Tested revision |
|---|---|---|---|
| python-chess | [Create fork](https://github.com/niklasf/python-chess/fork) | [Open PRs](https://github.com/niklasf/python-chess/pulls) | [6e2d427](https://github.com/niklasf/python-chess/tree/6e2d4271ec44df9f131c8df2755fdb993a190b39) |
| Berserk | [Create fork](https://github.com/lichess-org/berserk/fork) | [Guide](https://github.com/lichess-org/berserk/blob/master/CONTRIBUTING.rst) · [Open PRs](https://github.com/lichess-org/berserk/pulls) | [3d074f9](https://github.com/lichess-org/berserk/tree/3d074f9bfccf7e861d2c5896fe891b65c818fd8c) |
| F1TENTH Gym | [Create fork](https://github.com/f1tenth/f1tenth_gym/fork) | [Open PRs](https://github.com/f1tenth/f1tenth_gym/pulls) | [4fdb9c7](https://github.com/f1tenth/f1tenth_gym/tree/4fdb9c7e6fb7c701290f4dc18377d07c1681724f) |

Only one fork per project is needed. Keep the default repository name. F1TENTH Gym's latest main commit at inspection was in June 2025. Review timing is uncertain. The patches use public simulator code and synthetic inputs. No private team files are included.

## How to prepare one change

1. Extract the archive. Open the numbered folder, read PR.md and change.patch, then check test-output.txt. Review or rewrite the PR text in your own words. Retain the AI disclosure and describe only the testing actually performed.
2. With Git and Python 3.11+ installed, open a terminal in the extracted folder. For the first suggestion run `python prepare.py 01`. Substitute another number for another patch. The helper clones upstream into a new folder, verifies the revision and stages just that change. It stops if the upstream head moved. In that case, inspect upstream changes and retest against the latest source before proceeding.
3. Run the displayed review and test commands inside the new folder. Install the project's dependencies per its guide. Berserk uses uv. The F1TENTH test command uses a POSIX shell and requires its simulator dependencies. On PowerShell set `$env:PYTHONPATH = "gym"` first, then run the Python portion of the test command.
4. If the change is still needed and the tests pass, use the printed Git commands to commit and push to your fork. Check your Git identity and GitHub account before publishing. The last printed command uses authenticated GitHub CLI to open the PR. Alternatively use GitHub's Compare & pull request button and the title and body in PR.md. Never use both for the same branch.
5. Track review comments and update the same branch when revisions are requested. If a change has already been fixed elsewhere, skip it. The helper never pushes, opens a PR or requests credentials itself. Its local staging logic was tested on all 20 patches. The live clone, push and PR steps were not run.

## All candidates

| ID | Project | Change | Review note |
|---|---|---|---|
| 00 | python-chess | Reset PGN exporter state | Earlier patch, included once. Reusing an exporter lost a Black move number and added an extra blank line. |
| 01 | python-chess | Isolate restored Crazyhouse pockets | Prevent mutations from propagating into saved history. |
| 02 | python-chess | Mirror variant state in place | Swap Three-check counters and Crazyhouse pockets consistently with copied boards. |
| 03 | python-chess | Reject excessively negative book indexes | Prevent a second wraparound from returning the wrong opening move. |
| 04 | python-chess | Parse XBoard options containing spaces | Checks multi-word paths, choices and defaults using mock transport. Review protocol compatibility with a real engine. |
| 05 | python-chess | Validate PGN time controls | Raises ValueError for invalid programmatically constructed periods. Discuss stricter validation if needed. |
| 06 | Berserk | Convert aware timestamps to UTC | Preserves the instant and handles midnight crossings. |
| 07 | Berserk | Suppress empty streamed PGN records | Preserves ordinary single blank lines. The existing two-blank-line separator convention remains. |
| 08 | Berserk | Serialize manual broadcast fields by name | Changes the wire format. Verify the [current schema](https://github.com/lichess-org/api/blob/master/doc/specs/schemas/BroadcastForm.yaml) and discuss compatibility before submitting. No live broadcast was changed. |
| 09 | Berserk | Return text from streamed text handlers | Existing consumers expecting bytes should be considered. |
| 10 | F1TENTH | Fix angular sampling | Removes duplicate endpoints. Recheck scan baselines because beam directions change. |
| 11 | F1TENTH | Normalize map images | Tests grayscale, color, opaque RGBA and palette maps. Alpha is ignored. |
| 12 | F1TENTH | Guard out-of-map samples | Discuss first. Zero clearance is a proposed convention, not an exact ray intersection with the map edge. |
| 13 | F1TENTH | Match opponent and map sensor origins | Tests zero and nonzero offsets. |
| 14 | F1TENTH | Preserve lap history in saved observations | Mocked simulator, real step and lap logic. |
| 15 | F1TENTH | Use individual vehicle sizes in collisions | Limited to inter-car collision checks. Opponent scan geometry is separate. |
| 16 | Berserk | Forward game phase boundaries | Addresses [issue 79](https://github.com/lichess-org/berserk/issues/79). Discuss the suggested options dictionary with maintainers before proposing a new explicit parameter. |
| 17 | F1TENTH | Correct collinear ray intersections | Tests both endpoint orders. Review tolerance and performance before merging. |
| 18 | F1TENTH | Preserve the start line after reset | Tests reuse of a mutable NumPy pose buffer. |
| 19 | python-chess | Handle missing variation indexes | Membership returns false, while direct indexing still raises IndexError. |

## Verification

Every new regression failed before its change and passed afterward. All patches applied individually and together in local reconstructed checkouts. Source file hashes were checked against upstream. No live upstream CI was run.

- python-chess — 309 passed, nine skipped across six selected test modules. The skipped engine tests need external programs. An additional 1,176 exporter comparisons passed separately.
- Berserk — 41 passed across five test files with mocked requests. The affected source and test files were fetched from the listed commit. Supporting modules came from Berserk 0.14.0. No live API calls, complete CI, documentation build or full static type check.
- F1TENTH Gym — nine new test methods passed with Numba enabled. No full-track, real-vehicle, renderer or complete simulator test suite was run.

The top-level combined logs record those runs. These are proposed changes. Only accepted work could contribute to the merged-PR threshold, and Anthropic may disregard automated activity under the [program terms](https://www.anthropic.com/claude-for-oss-terms).
