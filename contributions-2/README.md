# More upstream contributions (22 December 2026)

Five fixes ready to submit and one to discuss first. Nothing here has been posted upstream. Each change has a `.patch` (one commit) and a `.md` (PR title and body). The contributions of PR #1 are separate and not changed by this.

## Ready, strongest first

| # | Change | Before | After | Files |
|---|---|---|---|---|
| 1 | python-can: `SqliteWriter.stop()` loses messages | 50,000 messages logged, 501 stored, no error | All 50,000 stored | [patch](ready/01-python-can-sqlite-stop.patch) · [PR](ready/01-python-can-sqlite-stop.md) |
| 2 | scikit-rf: MDIF files with 3 or more ports | `from_mdif()` raises `ValueError` on scikit-rf's own files | 1 to 13 ports read back exactly | [patch](ready/02-scikit-rf-mdif-multiport.patch) · [PR](ready/02-scikit-rf-mdif-multiport.md) |
| 3 | cantools: SYM signals in several multiplexer sections | Ids lost, generated C does not compile | All ids kept, C compiles | [patch](ready/03-cantools-sym-mux-ids.patch) · [PR](ready/03-cantools-sym-mux-ids.md) |
| 4 | cantools: 16-bit floats in generated C | Out-of-bounds read, wrong bytes sent | Matches NumPy half precision | [patch](ready/04-cantools-c-float16.patch) · [PR](ready/04-cantools-c-float16.md) |
| 5 | pymodbus: readonly coils | Write accepted | Write refused, like for registers | [patch](ready/05-pymodbus-readonly-coils.patch) · [PR](ready/05-pymodbus-readonly-coils.md) |

Only #2 has an upstream issue: [scikit-rf #1249](https://github.com/scikit-rf/scikit-rf/issues/1249). It is closed, but the fix covered only files exported by AWR; the reported file was written by scikit-rf and that case still failed. The other four were found by testing and have no issue.

## Discuss with the maintainer first

[trimesh: twist in `sweep_polygon`](discuss-first/01-trimesh-sweep-twist.md), open issue [#2448](https://github.com/mikedh/trimesh/issues/2448) ([patch](discuss-first/01-trimesh-sweep-twist.patch)).

The maintainer closed the earlier PR #2546 because it rewrote the sweep, and asked for a one-line-sized tweak and a ten-line test. This patch keeps the sweep and adds a `minimize_twist=False` keyword. A new keyword is an API change, which trimesh wants discussed first.

It cannot simply be the default: that broke trimesh's own `test_screw`. The reported path rolls about 40° per step and a coarse helix 35° to 44°, so no threshold separates the two.

| Check | Result with `minimize_twist=True` |
|---|---|
| 300 random open paths | At most 8e-13° of twist per step (default: up to 174°) |
| Near-vertical paths | At most 1e-13° (default: 159° to 175°) |
| Reversed paths | About 3e-13° |
| Closed loops in the xy, xz and yz planes, both directions | Same volume in all, 0.07535 (default: 0.07252 to 0.07617) |
| Closed knot (trefoil) | The unavoidable 127.6° is spread evenly, 1.276° per step |
| Repeated points: inside, at the ends, doubling back | Finite; `is_volume` same as today |
| Default behaviour | Bit-identical to upstream |
| Speed | 27.1 ms, upstream 29.7 ms |

## Checks

All on Python 3.13. Every new test fails without its fix. Each patch was applied to a clean checkout of the current upstream and the relevant tests were run from there.

| Project | Result | Not covered |
|---|---|---|
| python-can | 937 passed; black, ruff, pylint clean | `tox` not run |
| scikit-rf | `io`, `tests`, `media` and `calibration` pass; ruff clean | Instrument control, notebooks |
| cantools | 722 Python tests with both patches; C tests (patch 4), ruff and mypy pass | Other compilers than gcc |
| pymodbus | Full suite: 2,738 passed; ruff and zuban clean | |
| trimesh | Full suite: 1,057 passed; ruff clean | |

**python-can:** the display plugin `pytest-modern` was turned off, because it crashes on tests with subtests. An earlier run under load had one failure, and the clean checkout two; the final run had none.

## Project rules and duplicates

- No open PR covers any of these. Every PR branch of the five projects that touches the same files was checked on 22 December.
- cantools 3 and 4 are independent and apply together. Open cantools PRs also edit `c_source.py`, so small merge conflicts are possible in 4.
- **pymodbus** takes PRs against `dev`. **python-can** wants its PR template filled in, which the text does. **scikit-rf** publishes guidance for AI agents and the patch follows it. **trimesh** wants one PR at a time and at most 50 words of AI-written text.
- The commits name Claude as co-author, and every text discloses AI help. Read a change before you submit it; you will be the one answering the review.

## Looked at and dropped

| Finding | Reason |
|---|---|
| scikit-rf: `Network.inv` wrong for complex impedances | Found independently, but PR #1547 was opened for it on 21 December |
| scikit-learn #20032 | The maintainer asked for a PR, but two people have offered and no design is chosen |
| pymodbus: undefined coils are readable | May be intended; asked in the PR text of 5 |
| ezdxf, gpxpy, bitstring | Randomized tests found no bug |
| pyshp, tinytag | Do not accept AI-assisted contributions |

## Submitting

One command publishes everything that is ready in PR #1 and here. It needs `git` and a logged-in `gh`:

```bash
git clone https://github.com/grumpyboomer/abdh.lecture28_03_24
cd abdh.lecture28_03_24
git show origin/claude/more-contributions:contributions-2/publish.sh | bash
```

It forks the seven projects, pushes 19 branches to the forks, opens one pull request per project, and writes the links to `publish-report.md`. The other 12 branches wait until the first pull request of their project is answered. It asks nothing on the way. A patch that no longer applies, or whose files changed upstream since the tests, is held back. Running it again does not create duplicates. The commits use your GitHub no-reply address.

To submit a single change instead, use `./submit.sh ready/01-python-can-sqlite-stop`.
