# Dashboard

Updated 2026-12-23 11:45 UTC (no change since 11:00: canmatrix merged, pycdlib opened). Submitted 21 · Merged 10 · Pending review 10 · Closed 1 · Ready, waiting 11 · Discuss first 6 · Needs the user 2

| Project | Pull request | Change | Status | Waiting behind it (branch on the fork) |
|---|---|---|---|---|
| python-can | [#2243](https://github.com/hardbyte/python-can/pull/2243) | SqliteWriter.stop() loses messages | **merged** 2026-12-22 | |
| scikit-rf | [#1550](https://github.com/scikit-rf/scikit-rf/pull/1550) | MDIF, 3 or more ports | **merged** 2026-12-22 | |
| cantools | [#945](https://github.com/cantools/cantools/pull/945) | SYM multiplexer ids | **merged** 2026-12-22 | |
| cantools | [#950](https://github.com/cantools/cantools/pull/950) | C code for float16 signals | **merged** 2026-12-22 18:11 | |
| pymodbus | [#3203](https://github.com/pymodbus-dev/pymodbus/pull/3203) | readonly coils | **closed** 2026-12-22: the maintainer explained that coils have no readonly state | |
| python-chess | [#1250](https://github.com/niklasf/python-chess/pull/1250) | Crazyhouse pockets | **merged** 2026-12-22 | |
| python-chess | [#1251](https://github.com/niklasf/python-chess/pull/1251) | XBoard options with spaces | **merged** 2026-12-22 | |
| python-chess | [#1254](https://github.com/niklasf/python-chess/pull/1254) | apply_mirror() swaps checks and pockets | open 2026-12-22 21:20 | exporter, polyglot, variation-index |
| berserk | [#183](https://github.com/lichess-org/berserk/pull/183) | empty PGN stream items | **merged** 2026-12-22 21:01 | |
| berserk | [#184](https://github.com/lichess-org/berserk/pull/184) | `division` parameter for game exports (#79) | open 2026-12-22 21:50 | |
| canmatrix | [#980](https://github.com/ebroecker/canmatrix/pull/980) | dbf cycle times | **merged** 2026-12-23 10:12 | |
| pyulog | [#138](https://github.com/PX4/pyulog/pull/138) | write_ulog: char bytes > 0x7f, array info values | open, CI green | |
| wfdb-python | [#1012](https://github.com/MIT-LCP/wfdb-python/pull/1012) | read_wav divides samples by 32, misreads 8-bit files | **merged** 2026-12-22 17:12 (approved by tompollard) | |
| python-osc | [#207](https://github.com/attwad/python-osc/pull/207) | parse char and symbol types | open | |
| vobject | [#279](https://github.com/py-vobject/vobject/pull/279) | change_tz utc_only misses UTC tzinfos; unknown zone converts to local time | **merged** 2026-12-23 02:49 | |
| pynrrd | [#186](https://github.com/mhe/pynrrd/pull/186) | key/value escapes (backslash, newline) | open, CI green | |
| fastavro | [#941](https://github.com/fastavro/fastavro/pull/941) | read JSON maps of empty records | open, macOS jobs cancelled (no runner), rest green | |
| python-hl7 | [#146](https://github.com/johnpaulett/python-hl7/pull/146) | unescape `\P\` truncation character | open 2026-12-22 21:05 | |
| npTDMS | [#397](https://github.com/adamreeve/npTDMS/pull/397) | object arrays written as pointers | open 2026-12-23 03:05 | fix/mixed-number-lists |
| pycdlib | [#220](https://github.com/clalancette/pycdlib/pull/220) | writing a reopened Rock Ridge ISO after adding a long name | open 2026-12-23 11:00 | fix/udf-rm-directory-non-ascii |
| f1tenth_gym | [#177](https://github.com/f1tenth/f1tenth_gym/pull/177) | LiDAR origin | open | fix/env-snapshots, body-size, map-images, scan-tests |

Ready, no PR yet (limit of 10), in this order: 1. OpenPIV fix/float-mask, 2. f90nml fix/sorted-indices, 3. avwx-engine fix/clouds-unknown-height, 4. python-metar fix/missing-wind-direction. Second PRs, each only after the first one of the same project is answered: pycdlib fix/udf-rm-directory-non-ascii, npTDMS fix/mixed-number-lists, f90nml fix/backslash-quote, avwx-engine fix/pirep-previous-day; python-chess exporter, polyglot, variation-index after #1254.

Needs the user: pydicom multi-line escape sequences (`candidates/pydicom-multiline-escape.*`; the PR template requires a human-written summary and review). mapillary_tools GPS time drift (`candidates/confirmed-findings.md`; contributors must sign Meta's CLA, which the agent must not do).

Discuss first: berserk broadcast players, python-chess time controls, f1tenth beam angles / map bounds / wall
collisions, trimesh sweep twist.

Patches and PR texts: `contributions/` on PR #1's branch, `contributions-2/` on PR #2's branch.

## Commits on the forks
| Repository | Branch | Commit |
|---|---|---|
| berserk | fix/game-phases | 045d9d5a92 |
| berserk | fix/offsets | 4907832e76 |
| berserk | fix/pgn-stream | c9d4c15c9c |
| cantools | fix/c-float16 | 0c8df9c21b |
| cantools | fix/sym-mux-ids | e36767b2ee |
| f1tenth_gym | fix/body-size | adfce4baae |
| f1tenth_gym | fix/env-snapshots | fafc79bd48 |
| f1tenth_gym | fix/lidar-origin | 0a0181c8a7 |
| f1tenth_gym | fix/map-images | aea0fec648 |
| f1tenth_gym | fix/scan-tests | 74c174c7a6 |
| pymodbus | fix/readonly-coils | 1e3dd29df5 |
| python-can | fix/sqlite-stop | e622868004 |
| pynrrd | fix/key-value-escapes | 711603ede6 |
| python-chess | fix/exporter | e457edfec1 (rebased on main 5206cda) |
| python-chess | fix/mirror | 08a106914a (rebased on main 5206cda) |
| python-chess | fix/pockets | d14263cb39 |
| python-chess | fix/polyglot | d238cf876f (rebased on main 5206cda) |
| python-chess | fix/variation-index | b933bdb9ad (rebased on main 5206cda) |
| python-chess | fix/xboard | cebca129bd (rebased on main 478506f) |
| scikit-rf | fix/mdif-multiport | 9e25cc98e8 |
| canmatrix | fix/dbf-cycle-times | 6649f3e3d1 |
| pydicom | fix/multiline-escape | 2a1f626548 |
| pyulog | fix/write-ulog-raw-bytes | 77fbfdcb41 |
| fastavro | fix/json-map-empty-records | 24207d4d00 |
| python-hl7 | fix/truncation-escape | 37eb3ee |
| npTDMS | fix/object-arrays | 425c467 (on master e236ab7) |
| npTDMS | fix/mixed-number-lists | a088ecbcdd (on master e236ab7) |
| OpenPIV | fix/float-mask | 2c0bbbf (on master abd7c9c) |
| f90nml | fix/sorted-indices | 73cbfe0 (on main c96cbeb) |
| f90nml | fix/backslash-quote | 33e70cb (on main c96cbeb) |
| avwx-engine | fix/clouds-unknown-height | d7bf1ce (on main 3d86a31) |
| avwx-engine | fix/pirep-previous-day | 9f214f8 (on main 3d86a31) |
| python-metar | fix/missing-wind-direction | 3bcec34 (on main 979df48) |
| wfdb-python | fix/read-wav-samples | 2de2145 |
| python-osc | fix/char-symbol-types | acbb635c32 |
| vobject | fix/change-tz-utc-and-unknown-zone | 5d28ddec99 (maintainer's commit on top of 70c779fafe) |
| pycdlib | fix/rr-er-shared-block | 63a156e8 (on master 5a11556) |
| pycdlib | fix/udf-rm-directory-non-ascii | 492be1ba (on master 5a11556) |
