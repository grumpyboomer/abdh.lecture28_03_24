# Progress

Updated 2026-12-22 21:10 UTC. Read `agent/INSTRUCTIONS.md` first.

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

## Only the user can do
- **pydicom: multi-line text with Korean/Chinese code extensions** (`candidates/pydicom-multiline-escape.patch` and `.md`,
  fork branch `grumpyboomer/pydicom:fix/multiline-escape`, commit 2a1f626548, upstream main cce2e794). Ready and tested,
  but pydicom's PR template rejects AI-only PRs: it needs a human-written summary and a line-by-line human review of the code.
  The user should review the 11-line change, write the summary in their own words and open it as a draft PR.

## Blocked
- **Cloud runs cannot do this work** (tested 2026-12-22): their GitHub access covers only the user's own repositories, and
  asking for more was refused. The cloud task is paused. Runs now happen on the user's computer.
- fastavro #941: all 6 macOS jobs cancelled after 15-20 minutes (runner shortage, as cantools #950 had); all 48 other checks pass. Only a maintainer can rerun them. Do not comment just for this.
- f1tenth #177: its checks wait for a maintainer's approval.
- python-osc #207: no checks started 15 minutes after opening (first contribution, probably waiting for approval).
- vobject #279: no checks started yet (first contribution, probably waiting for approval).
- pynrrd #186: no checks started 1 minute after opening (first contribution, probably waiting for approval).

## Next actions
1. Check the open PRs (9 after run-20261222T204434Z) with `gh`: CI, conflicts, comments, reviews. Fix real failures. Waiting for an answer: python-hl7 #146. cantools #950 merged 18:11 UTC. pymodbus #3203 is closed; open nothing more there unless the maintainer asks.
2. Check CI on vobject #279, wfdb-python #1012 and pynrrd #186 when approved. Wait for reviews.
3. Ask nothing more of pydicom until the user decides on the prepared change. Next PR to open when a slot is free: npTDMS fix/object-arrays, then python-hl7 fix/truncation-escape, then python-chess fix/mirror. Find and prepare new candidates in **other** projects than those in the dashboard. Save each as
   `candidates/<project>-<topic>.patch` (from `git format-patch`) and `.md` (title, blank line, PR body), and record
   upstream commit, commands and results here. Open the PR when every rule is met. No more PRs until one of the 10 open ones is closed or merged (limit: 10 open; 10 are open). Until then, prepare candidates only.
   Lesson from run-20261222T0417Z: popular pure-Python libraries (humanize, nibabel, pyvisa, pyais) now have dozens of
   open edge-case PRs from others. Check the open-PR list **before** cloning, and prefer projects with fewer than ~8 open
   outside PRs that still merged outside work in the last two months. Before any clone, run the AI-policy check.
   Lesson from run-20261222T054424Z: libraries with their own hypothesis property tests (webvtt-py, python-json-patch) gave
   nothing in 35000+ random cases; the bug in pyulog was in a less-used path (the writer) checked with hand-built inputs.
   Look first at writers/exporters and rarely used types of domain-format libraries.
4. When one of the 10 PRs closes, open the next ready change: python-chess (#1251 merged 11:01 UTC; next: fix/mirror, rebased and retested, then exporter, polyglot, variation-index; texts in `contributions/` on PR #1's branch; note open upstream PR #1232, polyglot book writing, before proposing fix/polyglot; rebase onto main and rerun tests before opening). cantools: #950 open, nothing else queued. python-can: #2243 merged, nothing else queued.
5. When a first PR is merged or answered favourably, rebase, retest and open the project's next one.

## Current investigations
None. Seven ready changes wait for a free slot (npTDMS 2, python-hl7, python-chess 4), so further candidate searches have low value until PRs close.

## Prepared by this agent
- **npTDMS fix/object-arrays** (not submitted: 10 PRs open; new project; **next**). Fork branch `grumpyboomer/npTDMS:fix/object-arrays`, commit 425c467, upstream master e236ab7. Numeric arrays of dtype object (common from pandas), `[0.5, None]` and lists of TdmsTimestamp were written as the array's pointers: arbitrary numbers in the file, no error. pytest 777 passed (768 before + 9 new, all 9 fail without the fix), pycodestyle clean, 20000 random object arrays read back correctly. No CONTRIBUTING, template or AI policy. Duplicates searched (object dtype, object array, pandas object, garbage, infer dtype): none. 4 open PRs upstream. Text: `candidates/nptdms-object-arrays.*`. Tests need `pip install -e . pandas h5py scipy pyarrow thermocouples_reference pytest-benchmark`.
- **npTDMS fix/mixed-number-lists** (after the one above is answered). Commit a088ecbcdd on e236ab7. `[0, 0.1, 0.2]` was written as int8 `[0, 0, 0]`: only the first value was looked at. pytest 773 passed; 5 new cases fail without the fix. It touches the same functions as fix/object-arrays and open PR #394: rebase and retest. Do **not** simplify it to "return None for mixed lists": `[1, None]` would then write pointers. Text: `candidates/nptdms-mixed-number-lists.*`.
  - Seen, not reported: about 1% of microsecond timestamps read back 1 us early (float fraction, then truncation in `as_datetime64`). A test asserts the truncation, so it is the maintainer's choice; low value.
- **fastavro #941** (opened 2026-12-22 16:25 UTC, base master 39f0391, unchanged since testing; rerun then: 645 passed, 13 skipped, 1 failed only because pandas was missing; 6000 random nested schemas: 439 read errors before, 0 after). Details in the entry below.
- **python-hl7 #146, fix/truncation-escape** (opened 2026-12-22 21:05 UTC by run-20261222T204434Z, base main ba1c5cb; head 37eb3ee adds the same docstring note to `Message.unescape()`). Decision: keep `#` (the standard's recommended value) with app_map override, and say in the PR that reading MSH-2's declared character would need a new value in every container (segments do not know MSH-2), offered if the maintainer prefers. Rerun: unittest `discover -t . -s tests` 225 OK, sphinx doctest 132/0, ruff 0.17.6 check/format clean, new test fails without the fix (`'' != '#'`). Earlier notes: Fork branch `grumpyboomer/python-hl7:fix/truncation-escape`, commit 6a522b2691, upstream main ba1c5cb. `unescape()` dropped HL7 v2.7's `\P\` (truncation character) and logged an error: `A\P\B` read as `AB`. Fix: map `P` to `#` (overridable with app_map, like H/N). New test fails without the fix (`'' != '#'`). unittest 225 OK (Python 3.13 only, tox not run); sphinx 9.0.4 doctest 132, 0 failures; ruff 0.17.6 (locked) check/format clean on hl7 tests (as the Makefile runs it; `ruff check .` reports 2 old issues in docs/conf.py). AGENTS.md: conventional-commit title, no changelog edit, synthetic data only; no AI ban found (an AI-prepared comment on issue #64 has no reply yet). Duplicates searched (truncation, P escape, unescape): none; open #144 is escape() above U+00FF. 4 open PRs upstream. Text: `candidates/python-hl7-truncation-escape.*`. Before opening: check main again, rerun tests.
  - Fuzzed without result: 40000 escape/unescape and assign/str/parse/extract round trips with random separators; 5000 Batch/File str/parse round trips with headers. Seen, not reported: parse() strips trailing whitespace of the last segment (deliberate); parse_batch/parse_file split lines with `splitlines()` and strip spaces/tabs around each piece, so a raw LF inside a field loses adjacent spaces there but not with parse() (raw LF is non-standard; weak).
- **Independent review of the 10 open PRs** (2026-12-22, 3 reviewers and a sceptic that reproduced each finding; user's session). Sound: scikit-rf #1550, pymodbus #3203, python-osc #207. Fixed with a second commit and an updated text:
  - canmatrix #980 (6649f3e3d1): the first version could not load dbf files with an empty or non-numeric cycle time and misread unquoted signal values. Full suite 533 passed, 50 errors as before.
  - berserk #183 (c9d4c15c9c): whitespace-only lines inside a game are kept. test_formats 11 passed.
  - cantools #950 (0f79d69405): NaN payload kept when packing, so the generated fuzzer no longer stops. All 2^32 floats match NumPy (clang -O0, -O3). A local C compiler without global install: `pip install ziglang`, then `zig cc`.
  - f1tenth #177 (0a0181c8a7): test file runs as a script.
  - Text only: vobject #279 (8 new cases, not 7), wfdb-python #1012 (32 times larger `d_signal` for 11-bit records explained).
  - Known, not ours: vobject zone names with a digit (`Europe/Berln1`) are read by dateutil as POSIX zones; wfdb 8-bit files keep baseline 128 as wav2mit does.
  - Lesson: for a reader change, test empty, non-numeric and unquoted values, and convert all sample files before and after.
- **fastavro fix/json-map-empty-records** (not submitted: 10 PRs open; new project). Fork branch `grumpyboomer/fastavro:fix/json-map-empty-records`, commit 24207d4d00, upstream master 39f0391. `json_reader` raised `ValueError: no value and no default` for map values that are (or end with) an empty record: the record's production was still unexpanded when `iter_map` left the entry. Fix: expand `Sequence` symbols too in the closing loop added by #938. 4 new tests fail without the fix, pass with it. pytest (pure Python) 646 passed 13 skipped vs 642/13 before, `test_block_reader.py` ignored (imports zlib_ng: DLL path length). black 26.12.0 (compiled: no, pytokens py3-none-any wheel) changed files clean; flake8 clean; mypy 1.18.2 pure: same 4 errors before/after. Cython not built (no compiler); `json_reader` always uses `_read_py`, so not needed. Duplicates searched (empty record, json map, no value and no default, iter_map): #909 fixed the writer only, #629/#937 were non-empty records. No CONTRIBUTING/template/AI policy; merged #909 disclosed Codex. Text: `candidates/fastavro-json-map-empty-records.*`. Before opening: check master again, rerun tests.
  - Seen, not reported: in a union `[{string, uuid}, "string"]` the writer picks the uuid branch for any `str` (e.g. "abc"), and the reader then raises `ValueError: badly formed hexadecimal UUID string`; no issue or PR found (searched uuid union, uuid string, badly formed hexadecimal). The fix would touch `write_union`/validation in both `_write_py.py` and Cython `_write.pyx`, which cannot be built here (no compiler): only take it on with a way to test the Cython side, and after the maintainer answers the json-map-empty-records PR. The fuzzer's `UnicodeDecodeError` (array of union [uuid, map]) is probably the same branch choice; not reduced further. Canonical form drops the null namespace of a named type nested in a namespaced one (spec-level ambiguity, skip). `generate_many` ignores logical types (fuzzer artifact).
- **pynrrd #186, fix/key-value-escapes** (opened 2026-12-22 14:55 UTC, base `master` b004fff, unchanged since testing; rerun then: pytest 197 passed, 12 failures (new tests/subtests) with master reader.py/writer.py, flake8 clean; isort could not load here (DLL path length), not rerun). Fork branch `grumpyboomer/pynrrd:fix/key-value-escapes`, commit 711603ede6, upstream main b004fff. Key/value pairs were written and read without Teem's `\\` and `\n` escapes: a blank line in a value silently corrupted the data, and ITK and pynrrd misread each other's values. Checked against SimpleITK 2.6.0 in both directions. Tests: 197 pass; 3 of the 4 new ones fail without the fix (the 4th guards existing behaviour). flake8, isort, pyupgrade clean; `typos` not run. No duplicate (searched newline, escape, key/value, backslash). No CONTRIBUTING or AI policy; merged PR #181 disclosed AI use. Open PRs #182, #184, #185 also edit writer.py, other lines. Text: `candidates/pynrrd-key-value-escapes.*`. Before opening: check main again, rerun tests.
  - Seen, not reported: a label ending in a backslash cannot be read back (`shlex.split`); non-ASCII header values raise UnicodeEncodeError. 6000 random write/read round trips (10 types, all encodings, both index orders) found no data error.
- **python-chess fix/exporter, fix/polyglot, fix/variation-index**: rebased 2026-12-22 12:28 UTC onto main 5206cda and pushed to our fork (e457edfec1, d238cf876f, b933bdb9ad). Each: unittest 361 passed, 25 skipped; its new test fails without the fix; ruff and mypy 1.18.2 --strict clean. pyright, ty not run.
- **python-chess fix/mirror** (not submitted: 10 PRs open). Rebased 2026-12-22 12:10 UTC onto main 5206cda, commit 08a106914a, force-pushed to our fork branch. `apply_mirror()` on ThreeCheckBoard/CrazyhouseBoard did not swap remaining checks/pockets (only `mirror()` was overridden). Rerun on Windows, Python 3.13: unittest 360 passed, 25 skipped; test_mirror_checks and test_mirror_pockets fail without the variant.py change; ruff clean; mypy 1.18.2 (pure Python) --strict chess clean; perft crazyhouse and 3check pass. Not run: pyright, ty. Duplicates searched (mirror, apply_mirror): none open. PR text in `contributions/` on PR #1's branch. Before opening: check main again.
- **cantools #950, fix/c-float16** (opened 2026-12-22 11:52 UTC, base `master` 705bdc1, unchanged since the rebase test). Rebased 2026-12-22 11:20 UTC onto master 705bdc1, commit dc890b6b60, force-pushed to our fork branch. Rerun: pytest 649 passed, 23 skipped with `-k "not plot"` (plot tests: matplotlib DLL path length); ruff clean; test_generate_c_source fails without the fix. Not rerun: C tests (no compiler), mypy (compiled build cannot load; use `--no-binary mypy`). Duplicates searched (float16): none. Open upstream c_source PRs #939, #947, #936 may conflict. Text: `candidates/cantools-c-float16.*`. If master changes c_source.py before review, rebase and rerun.
- **vobject #279, change_tz UTC and unknown zones** (opened 2026-12-22 11:00 UTC, base `master` b89c891, unchanged since testing; rerun then: pytest 1312 passed, 1 skipped with venv Scripts on PATH; the 7 new tests fail without the change_tz.py change). Fork branch `grumpyboomer/vobject:fix/change-tz-utc-and-unknown-zone`, commit 70c779fafe, upstream master b89c891. `change_tz(utc_only=True)` compared tzinfo to dateutil `tzutc()` with `==`, so `timezone.utc`, `pytz.utc`, `ZoneInfo("Etc/UTC")` (also from `TZID=Etc/UTC` files) were skipped; fix uses `icalendar.tzinfo_eq` (the serializer's Z test). `tz.gettz()` of a misspelled zone gives None and `astimezone(None)` converted to local time; now ValueError / CLI exit. 7 new tests fail without the fix, pass with it (tzutc case passes both). pytest 1310 passed, 1 skipped, test_cli 2 failed only without venv Scripts on PATH (pass with it). black 26.5.1 (pure-Python, with pytokens py3-none-any wheel: compiled wheels cannot load at this path depth), isort 8.0.1, flake8 7.3.0, pylint 4.1.4 clean on changed files. CHANGELOG entry added. Duplicates searched (change_tz, only-utc, utc_only, gettz): none. CONTRIBUTING: PRs against master, mention if 0.9 needs it (text does); no AI policy. 8 open PRs upstream, none on change_tz. Text: `candidates/vobject-change-tz-utc.*`. Before opening: check master again, rerun tests.
  - Seen, not reported: hcalendar export has smaller problems; the maintainer's open issue #102 reviews hcalendar as a whole, so leave it (details went to the user only). ics_diff drops right-only trailing components: already open PR #7. `stringToDurations("P1D,P2D")` raises TypeError instead of ParseError (malformed input only).
  - Fuzzed without result: 5000 vCard 2.1/3.0/4.0 round trips (FN, N, ADR, NOTE, ORG, TITLE, X- property and parameter with escapes, unicode, tabs, newlines); 20000 DURATION round trips; TRIGGER and FREEBUSY round trips.
- **python-osc #207, char and symbol types** (opened 2026-12-22 10:00 UTC, base `main` 4309e1d, unchanged since testing; rerun then: pytest 208 passed, ruff format/check clean, both new tests fail without the source change). Fork branch `grumpyboomer/python-osc:fix/char-symbol-types`, commit acbb635c32, upstream master 4309e1d. `OscMessage` skipped the `c`/`S` type tags without moving past their data, so later arguments were misread (`/a ,cSi` 'x' "sym" 42 parsed as `[120]`). Fix: `osc_types.get_char`, `S` read as string. The 2 new tests fail without the fix, pass with it. pytest 208 passed; ruff 0.17.8 format/check clean; mypy 1.18.2 (pure Python; compiled 2.4.1 and librt cannot load at this path depth) 4 errors before and after. No duplicate in issues/PRs (searched char, symbol, type tag, unhandled). CONTRIBUTING: ruff, mypy, pytest, changelog entry; no AI policy. Open PRs upstream: #205 dispatcher, #206 UDP client, neither touches parsing. Text: `candidates/python-osc-char-symbol-types.*`. Before opening: check upstream master again, rerun tests.
  - Seen, not reported: `write_blob` refuses an empty blob though the spec and `get_blob` allow size 0; `write_string` accepts embedded NULs (parse then misaligns); the builder cannot write `t`, `c`, `S`.
- **wfdb-python #1012** (base `main`, upstream d69cd02, commit 8907de6837): `read_wav` divided 16-bit samples by `2 * adc_res` (32), and read 8-bit files as 16-bit pairs. Now returns samples as stored, as C `wav2mit` does (its header reads the file as format 16/80 from byte 44). 3 new tests fail without the fix, pass with it. test_convert: 83 passed, 1 skipped, 1 failed (soundfile DLL cannot load at this path depth, same on main). Offline suite: 2610 passed vs 2607 on main, the same 67 failed and 1 error both times (same DLL). ruff 0.17.6 clean. Docs not built (no docstring changed). CI (Test, Build, Style Check) waits for a maintainer's approval (first contribution). Text: `candidates/wfdb-python-read-wav-samples.*`.
  - Seen, not reported: `read_wav` returns `fs` as a per-channel list and `units`/`sig_name` as None, so its Record cannot be written with `wrheader`. Writer (`wfdb_to_wav`) puts max(adc_res) in bits per sample, as C `mit2wav` does, so a format-80-only record gives a file that both `read_wav` and `wav2mit` reject. Wait for the answer to #1012.
  - Fuzzed without result: 1500 wrann/rdann round trips (all fields, large gaps, fs), 2100 wrsamp/rdrecord round trips (formats 80/212/16/24/32, multi-frequency), 400 wfdb_to_mat round trips. Other agents mine this project daily (EDF especially).
- **pyulog #138** (base `main`, upstream 07efc5b, commit 77fbfdcb41): `write_ulog` crashed on char bytes above 0x7f (`chr()` of a negative int8) and on array info values such as `int32_t[2]` (KeyError). Both new tests fail without the fix, pass with it. test_ulog + test_extract_message: 22 passed. test_db/test_migration/test_px4 fail the same before and after on Windows; test_cli/test_px4_events not collected (libevents submodule cannot be cloned at this path depth: `$GIT_DIR too big`). pylint 4.2.1: same messages before and after. Text: `candidates/pyulog-write-raw-bytes.*`.
  - Seen, not reported: `_add_parameter_default` stores bit 2 under key 3 (`bit value - 1`) while the writer uses `1 << key`; only bits 0 and 1 are defined by the ULog spec, so harmless today.
- **pydicom** (not submitted, see "Only the user can do"): with `\ISO 2022 IR 149` or `\ISO 2022 IR 58`, `encode_string`
  wrote the escape sequence only at the start of a value, but CR/LF/TAB/FF reset the encoding on reading, so lines after
  the first could not be read back. Found by a randomized charset round trip against upstream main (3000 cases, clean after
  the fix). New test: 3 of 4 cases fail without the fix (mojibake), all pass with it. Full suite: 3772 passed, 696 skipped,
  5 errors (no `pyfakefs` locally, same before). ruff 0.15.12 clean; mypy 2.4.1: same 6 pre-existing errors before and
  after, none in charset.py (installed with `--no-binary mypy`: the compiled mypy fails on Windows long paths here).
  Also found, already fixed upstream: IR 58 escape sequence (#2385). Lesson: fuzz upstream main, not the PyPI release.
- **canmatrix #980**, dbf cycle times (base `development`, upstream 1518374, commit 5d194947e2). Found with a round trip of random
  databases through all formats. Suite on Windows, Python 3.13: 526 passed before, 528 after; 50 errors before and after from
  over-long test names. Both new tests fail without the fix.
  - Seen in the same round trip, not reported: `.xls` loses signedness, offset, and digits of the factor after the sixth
    (`%g` in `xls_common.get_signal`); `.dbf` loses the start value, and its `if` for GenSigStartValue has a misplaced
    bracket. dbf min/max rounding is already in open PR #966. Wait for the answer to #980 before proposing more there.

## Rejected (do not repeat without new evidence)
| Finding | Reason |
|---|---|
| pymodbus readonly coils | Maintainer: coils have no readonly or undefined state in the standard. `SimData.readonly` is documented for registers |
| numpy-stl, pycalphad | AI policy: no changes found, written and submitted by an agent; they want to deal with people |
| trimesh | Wants human-read lines, PR text under 50 words, one PR at a time; 15 outside fixes already waiting |
| pyedflib | No wheel for Python 3.13 on Windows and no compiler, so nothing can be tested |
| laspy, lasio, meshio, rispy, bibtexparser, geojson, pyregion, plyfile, asn1tools | No outside PR merged since 20 October, or a large backlog |
| python-can log formats (main d2e34a8) | 400 random logs each through asc, blf, log, csv, db, trc, mf4, classic and FD: only documented limits of the formats, and mf4 returns messages with equal timestamps in another order |
| scikit-rf Touchstone writer (master af79efdb) | 3000 random networks (1 to 6 ports, versions 1.0/2.0/2.1, S/Y/Z/G/H, all z0 kinds): network data correct. Only noise data with `write_z0=True` and z0 that is complex or varies with frequency changes its reference; which reference is meant is unclear, and others are working on that code (#1541) |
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
| pydicom basic VRs | 3000 random write/read round trips of 19 VRs in 3 transfer syntaxes found no bug |
| babel | Not tested: most recent outside PRs were closed unmerged (#1618, #1616, #1612, #1558, #1538, #1509, #1496) |
| icalendar | CONTRIBUTING says maintainers cannot handle the PR volume and asks for peer reviews instead of new PRs |
| pysubs2 1.9.1 | Maintainer closes AI-assisted edge-case PRs without a real use case (#114, #115). Seen, not reported: MicroDVD read with explicit `fps` keeps the `{1}{1}fps` line as a subtitle |
| cbor2 (main cc12200) | Core is now Rust (PyO3); no Rust toolchain on this computer and none may be installed globally |
| humanize, nibabel | About 30 and 40 open outside bug-fix PRs, mostly edge cases; high duplicate risk and long queues |
| pyubx2 (and other semuconsulting projects) | CONTRIBUTING: no automated PRs from LLM agents; asks for full transcripts |
| pyais | 7 outside PRs from Dec 13-18 still unanswered; the maintainer runs his own AI bug hunts (#230); round trips already in #244 |
| pyvisa util (main c9cfc1c) | 20000 random ieee/rs/hp block round trips (supported datatypes, 3 containers, terminators, junk prefixes) and 5000 ASCII round trips found no bug. Only out of scope: unsupported `e` datatype, a stray `#` before the header, `%b` converter. Also 13 open outside PRs on the same helpers |
| webvtt-py (master 038f902) | 15000 random WebVTT documents (cue tags, references, timestamp tags, settings, regions, styles, notes) through vtt write/read, SRT (with and without formatting) and SBV, validate, shift with tags there and back; 1500 for change_framerate/sync with tags, slice_segments/segment files and iter_slice clip: no bug. Only SRT's lack of escaping (`&lt;b&gt;` written as `<b>`) and empty first lines, both inherent to SRT. Many outside agents already mine it |
| python-json-patch (master 5b0b1e1) | 20000 random patches (all 6 ops, escaped and odd keys, bad indexes, `-`) compared with an own RFC 6902 reference applier: results and errors agree. 15000 random diff/apply/string round trips (JsonPatch and JsonPatchWithAppend, with and without optimization): no bug. Already has hypothesis property tests |
| pymap3d | No merge since 2026-06-22; 6 outside PRs waiting |

## Reviewer feedback
- cantools #950: **merged** by andlaus 2026-12-22 18:11 UTC ("all good now. merging, thanks!").
- berserk #183: itzzdev09 (not a maintainer) commented LGTM 20:05 UTC after checking keep-alive cases. No action needed.
- wfdb-python #1012: **merged** 17:12 UTC by tompollard after approval. Earlier: tompollard (16:42 UTC) confirmed the values with a real `wav2mit` build and asked for `read_record` in `test_samples` and a changelog sentence about 16-bit files. Done in 2de2145 (branch head), reply posted 17:20 UTC. test_convert 85 passed, 87 merged with main; ruff clean. Wait for the answer.
- cantools #950: andlaus (14:48 UTC) asked for integer-only float16 helpers, names `pack_float16`/`unpack_float16` without template parameters, `length in (16, 32)` in `type_name`, and more C tests. Done in 0c8df9c21b (run-20261222T154430Z), reply posted. Checks: C tests 39 pass at -O0/-O3 (zig cc, -Werror); pytest 646 passed, 23 skipped, 3 cache tests fail before and after; ruff clean; all 2^32 floats match `(_Float16)`; no `__aeabi_f*` on Cortex-M0. Wait for the answer.
- pymodbus #3203: **closed by us** 2026-12-22 16:20 UTC. janiversen: coils in general have no readonly or undefined state; he sees nothing wrong. We agreed, and mentioned once that `readonly=True` on a BITS entry is silently ignored with separate blocks. Lesson: check the protocol standard and the documented meaning of an option before calling its behaviour a bug.
- scikit-rf #1550: approved and merged by jhillairet 2026-12-22 14:22 UTC (no comment).
- python-chess #1250: merged by niklasf on 2026-12-22 09:30 UTC ("Thanks!").
- cantools #945: merged by andlaus 2026-12-22 10:10 UTC ("looks good. merging, thanks!").
- python-chess #1251: merged by niklasf 2026-12-22 11:01 UTC (no comment).
- python-can #2243: approved and merged by zariiii9003 2026-12-22 10:41 UTC ("thank you").

## Log
- 2026-12-22 21:10 (run-20261222T204434Z): cantools #950 merged; fastavro #941 macOS jobs cancelled (Blocked); berserk #183 outside LGTM. Opened python-hl7 #146. Clone of hub needs `-c core.longpaths=true` (failed without it again).
- 2026-12-22: created this branch, the lock (tested: busy, wrong owner, race, stale, expired) and the instructions.
- 2026-12-22: removed private session links from the commit messages; opened the 7 PRs; created the hourly cloud task.
- 2026-12-22: tested the cloud task, paused it, moved the hourly runs to the user's computer.
- 2026-12-22: opened canmatrix #980. All CI that has run is green, except the pymodbus macOS jobs (see Blocked).
- 2026-12-22 03:30 (run-20261222T0324Z): all 8 PRs open, mergeable, no comments or reviews. CI unchanged: green except pymodbus macOS (cancelled) and canmatrix/f1tenth (no checks run yet).
- 2026-12-22 (run-20261222T0324Z): rejected tomlkit, pysubs2, pint, icalendar; prepared the pydicom change (not submitted, needs the user).
- 2026-12-22 04:17 (run-20261222T0417Z): 8 PRs unchanged (open, mergeable, no comments or reviews; pymodbus macOS still cancelled). Rejected cbor2, humanize, nibabel, pyubx2, pyais, pyvisa, pymap3d. No new PR.
- 2026-12-22 04:50 (run-20261222T044423Z): 8 PRs unchanged (open, mergeable, no comments or reviews; pymodbus macOS still cancelled). Looking at webvtt-py (0 open PRs, AI-assisted work credited in its changelog).
- 2026-12-22 05:50 (run-20261222T054424Z): 8 PRs unchanged (open, mergeable, no comments or reviews; pymodbus macOS still cancelled; python-can/scikit-rf show only the docs check). Clone needs `-c core.longpaths=true` here too (hub clone failed without it).
- 2026-12-22 07:15 (run-20261222T054424Z): rejected webvtt-py and python-json-patch after fuzzing; opened pyulog #138 (CI green).
- 2026-12-22 06:50 (run-20261222T064425Z): 9 PRs unchanged (open, mergeable, no comments or reviews; pymodbus macOS still cancelled; canmatrix/f1tenth wait for approval).
- 2026-12-22 07:45 UTC (run-20261222T064425Z): fuzzed wfdb-python writers (clean), found the `read_wav` bug, opened wfdb-python #1012.
- 2026-12-22 07:50 (run-20261222T074424Z): 10 PRs unchanged (open, mergeable, no comments or reviews; pymodbus macOS still cancelled; canmatrix/f1tenth/wfdb wait for approval).
- 2026-12-22 08:15 (run-20261222T074424Z): prepared python-osc char/symbol fix (fork branch pushed, no PR: limit).
- 2026-12-22 08:50 (run-20261222T084427Z): 10 PRs unchanged (open, mergeable, no comments or reviews; pymodbus macOS still cancelled; canmatrix/f1tenth/wfdb wait for approval).
- 2026-12-22 09:35 (run-20261222T084427Z): prepared vobject change_tz fix (fork branch pushed, no PR: limit).
- 2026-12-22 10:00 (run-20261222T094424Z): python-chess #1250 merged. Other 9 unchanged (open, mergeable, no comments or reviews; pymodbus macOS still cancelled; canmatrix/f1tenth/wfdb wait for approval). Opened python-osc #207 (10 open again). Rebased and retested python-chess fix/xboard, force-pushed to the fork branch (own branch only). No new candidate searched this run: two changes already wait for a free slot.
- 2026-12-22 10:50 (run-20261222T104425Z): cantools #945 and python-can #2243 merged. Other 8 open, mergeable, no comments or reviews (pymodbus macOS still cancelled; canmatrix/f1tenth/wfdb/python-osc no checks). Opened vobject #279 and python-chess #1251 (xboard, base main 478506f; rerun: tests 335 passed 25 skipped, ruff clean, test_xboard_options fails without the fix). 10 open again.
- 2026-12-22 11:30 (run-20261222T104425Z): python-chess #1251 CI green (28 passed, 1 skipped); vobject #279 no checks yet (probably first-contribution approval). Rebased cantools fix/c-float16. No new candidate searched: one change already waits for a slot.
- 2026-12-22 11:55 (run-20261222T114430Z): python-chess #1251 merged. Other 9 open, mergeable, no comments or reviews (pymodbus macOS still cancelled; canmatrix/f1tenth/wfdb/python-osc/vobject no checks). Opened cantools #950 (float16). 10 open again.
- 2026-12-22 12:15 (run-20261222T114430Z): rebased and retested python-chess fix/mirror; pushed to fork. No new candidate searched.
- 2026-12-22 12:36 UTC (desktop-20261222c, user's session): rebased and retested three python-chess branches; prepared pynrrd. An independent review of the 10 open PRs is running in that session; it reports to the user.
- 2026-12-22 12:55 (run-20261222T124430Z): 10 PRs open, mergeable, no comments or reviews. cantools #950 macOS jobs cancelled (see Blocked), rest green. Looking at fastavro for a new candidate.
- 2026-12-22 13:25 (run-20261222T124430Z): fuzzed fastavro (pure Python), prepared fix/json-map-empty-records (fork branch pushed, no PR: limit).
- 2026-12-22 13:35 (run-20261222T124430Z): reduced the fastavro uuid-union finding (recorded, not prepared: needs Cython). Released.
- 2026-12-22 13:50 (run-20261222T134429Z): 10 PRs unchanged (open, mergeable, no comments or reviews; cantools/pymodbus macOS still cancelled; canmatrix/f1tenth/wfdb/python-osc/vobject no checks). Looking for a new candidate.
- 2026-12-22 14:25 (run-20261222T134429Z): fuzzed python-hl7, prepared fix/truncation-escape (fork branch pushed, no PR: limit).
- 2026-12-22 14:55 (run-20261222T144430Z): scikit-rf #1550 merged. Other 9 unchanged (open, mergeable, no comments or reviews; cantools/pymodbus macOS still cancelled; canmatrix/f1tenth/wfdb/python-osc/vobject no checks). Opened pynrrd #186 (10 open again). No new candidate searched: three ready changes already wait for a slot. Released.
- 2026-12-22 16:20 (run-20261222T154430Z): 10 PRs open. cantools #950 review answered (new commit 0c8df9c21b). pymodbus #3203: changes requested. Others unchanged.
- 2026-12-22 16:35 (run-20261222T154430Z): replied on pymodbus #3203 (no code change). No new candidate searched: four ready changes wait for a slot. Zig: set ZIG_GLOBAL_CACHE_DIR/ZIG_LOCAL_CACHE_DIR inside the run folder (default cache is in the user's AppData\Local\zig). Released.
- 2026-12-22 17:00 (desktop-20261222d, user's session): closed pymodbus #3203, opened fastavro #941, prepared two npTDMS fixes, tested python-can and scikit-rf writers. 10 open. cantools #950: macOS jobs cancelled again (no runner), rest green.
- 2026-12-22 17:20 (desktop-20261222e, user's session): answered the wfdb #1012 review. A bug hunt in f90nml, utm, python-metar, avwx-engine, OpenPIV and mapillary_tools is finished: `candidates/unverified-findings.md`. The user postponed the independent check of these findings and of the two npTDMS fixes: submit none of them before that check. python-hl7 may go first if a slot opens.
- 2026-12-22 17:50 (run-20261222T174432Z): wfdb-python #1012 merged 17:12 UTC (approved by tompollard). Other 9 open, mergeable, no new comments or reviews (cantools #950 macOS jobs still failed/cancelled). Slot free: re-checking python-hl7 fix/truncation-escape.
- 2026-12-22 18:10 (run-20261222T174432Z): python-hl7 upstream main still ba1c5cb, no duplicate. **Not opened**: the fix hard-codes `#` for `\P\`, but v2.7 means the 5th character declared in MSH-2 (`^~\&%` -> `%`). Started a `_truncation_character(container)` helper in util.py reading `container[0][2][0][4]` with `#` fallback, plus test `test_unescape_declared_truncation_character`; it still fails (`'A#B' != 'A%B'` via `msg["PID.3"]`): the accessor probably calls unescape with a non-Message container (check containers.py ~line 790-830). Not pushed; fork branch unchanged (6a522b2). Run stopped by usage limit.
- Tip: `gh` prints hints on stderr. Do not merge it into captured output with `2>&1`.
- 2026-12-22 04:47 UTC: the user stopped run-20261222T044423Z to wait for the usage reset (05:30 UTC). It had just begun looking at webvtt; no result yet, so it is neither rejected nor confirmed.
