# Upstream contributions: review results (22 December 2026)

Nothing here has been posted upstream. Each change has a `.patch` (one commit) and a `.md` (PR title and body).

**Tested against:** python-chess `6e2d427`, berserk `3d074f9`, f1tenth_gym `4fdb9c7`. These were still the current default branches when rechecked. All 20 original regression tests fail on the real upstream code without their fix and pass with it.

## Ready, strongest first

| # | ID | Change | Why it matters | Patch |
|---|---|---|---|---|
| 1 | 01 | python-chess: Crazyhouse pockets | Playing on `root()` or a copy silently corrupts the original board's history | [patch](ready/01-python-chess-pockets.patch) · [PR](ready/01-python-chess-pockets.md) |
| 2 | 04 | python-chess: XBoard options with spaces | `Skill Level` and others cannot be set on Fairy-Stockfish; checked with the real engine. **Reworked**: dropped two unrelated behavior changes | [patch](ready/02-python-chess-xboard.patch) · [PR](ready/02-python-chess-xboard.md) |
| 3 | 07 | berserk: empty PGN stream items | Lichess's keep-alive can appear as an empty game. **Added** a test for that case | [patch](ready/03-berserk-pgn-stream.patch) · [PR](ready/03-berserk-pgn-stream.md) |
| 4 | 13 | f1tenth: LiDAR origin | Completes merged PR #144, which fixed only map rays | [patch](ready/04-f1tenth_gym-lidar-origin.patch) · [PR](ready/04-f1tenth_gym-lidar-origin.md) |
| 5 | 16 | berserk: `division` | Open issue #79; same pattern as the merged `accuracy` change | [patch](ready/05-berserk-game-phases.patch) · [PR](ready/05-berserk-game-phases.md) |
| 6 | 02 | python-chess: `apply_mirror()` | In-place and copying versions give different positions | [patch](ready/06-python-chess-mirror.patch) · [PR](ready/06-python-chess-mirror.md) |
| 7 | 00 | python-chess: reused exporter | Second game can lose its first move number | [patch](ready/07-python-chess-exporter.patch) · [PR](ready/07-python-chess-exporter.md) |
| 8 | 14 + 18 | f1tenth: shared arrays | Stored observations and the start line change later. **Combined**: same cause | [patch](ready/08-f1tenth_gym-env-snapshots.patch) · [PR](ready/08-f1tenth_gym-env-snapshots.md) |
| 9 | 15 | f1tenth: per-agent size | Resized agents collide with their old size | [patch](ready/09-f1tenth_gym-body-size.patch) · [PR](ready/09-f1tenth_gym-body-size.md) |
| 10 | 11 | f1tenth: color maps | RGB(A) and palette maps load wrongly; bundled maps unchanged | [patch](ready/10-f1tenth_gym-map-images.patch) · [PR](ready/10-f1tenth_gym-map-images.md) |
| 11 | 06 | berserk: UTC offsets | Correct, but no evidence that Lichess sends such timestamps, so ranked lower than in the handoff | [patch](ready/11-berserk-offsets.patch) · [PR](ready/11-berserk-offsets.md) |
| 12 | 03 | python-chess: book index | Small edge case | [patch](ready/12-python-chess-polyglot.patch) · [PR](ready/12-python-chess-polyglot.md) |
| 13 | 19 | python-chess: `has_variation()` | Small edge case | [patch](ready/13-python-chess-variation-index.patch) · [PR](ready/13-python-chess-variation-index.md) |
| 14 | new | f1tenth: `scan_sim.py` tests | All three tests fail today on a wrong path | [patch](ready/14-f1tenth_gym-scan-tests.patch) · [PR](ready/14-f1tenth_gym-scan-tests.md) |

## Discuss with the maintainer first

| ID | Change | Open question |
|---|---|---|
| 08 | [berserk: broadcast players](discuss-first/01-berserk-broadcast.md) | **The original patch was wrong for the current server**: it would have sent ratings as FIDE IDs. Reworked to match the server code, but the API docs disagree with that code |
| 10 | [f1tenth: beam angles](discuss-first/02-f1tenth_gym-angle-grid.md) | **The original patch made the average angle error worse** (0.005° to 0.095°). Reworked with rounding; changes scan baselines |
| 05 | [python-chess: time controls](discuss-first/03-python-chess-time-control.md) | Stricter validation is a matter of taste |
| 12 | [f1tenth: map bounds](discuss-first/04-f1tenth_gym-map-bounds.md) | Should the map edge be a wall or open space? |
| new | [f1tenth: early wall collisions](discuss-first/05-f1tenth_gym-wall-collision-issue.md) | Issue draft with measurements, no patch. Already solved on `dev-humble`; affects only `main` |

## Dropped

| ID | Reason |
|---|---|
| 09 | No public Berserk method returns streamed text; the only user discards it |
| 17 | No beam changed in 4,000 random opponent poses (4.3 million beams). Only rays exactly along a car's side differ |

## Checks

| Project | Result per branch | Not covered |
|---|---|---|
| python-chess (Python 3.13) | Full suite, ruff, `mypy --strict`, pyright, ty and doctests pass. 355 to 357 tests, 14 skipped | Skips need tablebase files, `libgtb`, or a case-insensitive filesystem. Other Python versions, Windows and fuzzing not run |
| berserk (Python 3.13) | Full suite (52 to 63 tests), ruff format, pyright and docs pass | Recorded responses were replayed with host/port matching relaxed, because the test machine's proxy changed them. Docker integration tests and live API not run |
| f1tenth_gym (Python 3.9, gym 0.19.0, NumPy 1.22.0) | New tests, `dynamics_test` and a two-car run pass | `collision_checks.test_fps` misses its speed threshold, also without changes. Rendering not run |

All ready and discuss-first patches also pass together per project. The exceptions are the changelog entries of berserk 07, 16 and 06, which touch the same lines: after one is merged, the others need a trivial rebase.

## Project rules and duplicates

- Compared with every PR branch of the three projects, and with the open [python-chess PRs](https://github.com/niklasf/python-chess/pulls) and [issues](https://github.com/niklasf/python-chess/issues), [berserk PRs](https://github.com/lichess-org/berserk/pulls) and [issues](https://github.com/lichess-org/berserk/issues), [f1tenth PRs](https://github.com/f1tenth/f1tenth_gym/pulls) and [issues](https://github.com/f1tenth/f1tenth_gym/issues). No open duplicate found by title or changed code. Closed PR discussions were not read.
- No written AI policy found. python-chess recently merged [#1246](https://github.com/niklasf/python-chess/pull/1246), which discloses AI help. On [berserk #79](https://github.com/lichess-org/berserk/issues/79) a maintainer objected to pasted AI comments, so rewrite those texts in your own words.
- f1tenth's last commit on `main` is from June 2025, and 14 PRs are open. A rewritten simulator lives on `dev-humble`, which already handles the LiDAR offset for wall collisions. All f1tenth patches here target `main`. Ask whether fixes to `main` are still wanted before sending more than one.

## Submitting

`./submit.sh ready/01-python-chess-pockets` forks if needed, shows the commit, asks before pushing, and opens the PR form in your browser. Send one PR per project, then wait for a response before sending the next.
