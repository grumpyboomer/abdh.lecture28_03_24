# Unverified findings (2026-12-22)

From three search agents. **Nobody has re-tested these.** Do not submit any before an independent check: reproduce it, check the standard and the docs, search for duplicates.

## marshallward/f90nml at c96cbeb476c3c71c707ebf0ce33b957c1be69677
Policy: No AI rule found. There is no PR template, AGENTS.md or organisation .github repository. docs/source/contributing.rst asks for PRs to main, multi-line standalone commit messages without issue numbers or usernames, passing tests, PEP8 (pycodestyle f90nml) and preferably a test case. I did not run pycodestyle or write test cases.

Tested: Read namelist.py, findex.py, fpy.py and scanner.py, and most of parser.py. Ran about 20 targeted write/read round trips, not a large random fuzz: sorted output, start indices, derived types, slices, positional rows, repeat counters with nulls and strings, quotes and backslashes, strides. Clean: null repeats, doubled quotes, one-dimensional strides, plain indexed output. Complex values and patch() were only read, not tested. The existing suite (160 tests) passes before and after the fixes.

Also seen, not reported because of the limit of two per project or because they are weaker:
(a) A stride in a non-last dimension whose end is not hit overruns. `a(1:4:2,1:2)=1,2,3,4` puts values at rows 1, 3, 5 instead of 1, 3 (FIndex.__next__ tests idx < end-1 before adding the step). This is silent but rare.
(b) repeat_counter=True merges values that compare equal across types, so the positional row `b(1)=1,.true.,1.0,'y'` is written as `3*1, 'y'`.
(c) Negative strides are dropped with a warning.
(d) A literal tab in a string is written as backslash-t, which matches the maintainer's choice in #22.
None of these was searched thoroughly for duplicates.

## Turbo87/utm at b9900e4c7e93cb44df35bd1f8babaf527ec52c36
Policy: None found: no CONTRIBUTING, PR template, AGENTS.md or organisation .github repository. README covers development setup only.

Tested: No finding. Compared 20,000 random points (latitude -80 to 84, all longitudes) with pyproj, EPSG:326xx/327xx. Largest forward difference was 0.9 mm and largest inverse difference about 3 cm, consistent with the series formulas used. Array and scalar results agreed for every point. The series coefficients, the Norway and Svalbard zone rules, longitude 180 handling, forced zone and hemisphere, strict bounds and the CLI were checked by reading the code only; forced zones and strict=False were not run. Known or already in progress: float32 zone borders (PR 181), NumPy zone number overflow (PR 182), zone letter length (PR 183). Arrays spanning several zones use the first point's zone, which is documented.

## Finding: marshallward/f90nml: write(..., sort=True) drops array start indices, so values are written to the wrong elements
**reproducer**

import io, f90nml
nml = f90nml.reads("&g\n  b(3:5) = 1, 2, 3\n  t(2)%x = 7\n  a = 0\n/\n")
for sort in (False, True):
    out = io.StringIO()
    f90nml.write(nml, out, sort=sort)
    print("sort =", sort)
    print(out.getvalue())


**actual**

sort=False writes `b(3:5) = 1, 2, 3`, `t(2)%x = 7`, `a = 0`. sort=True writes `a = 0`, `b = 1, 2, 3`, `t(1)%x = 7`. There is no warning. Fortran would then set b(1:3) (for a 1-based b) instead of b(3:5), and t(1)%x instead of t(2)%x. The compact `b(3:4)%q = 1, 2` slice form also became `b(1)%q`, `b(2)%q`. A group with several positional derived-type rows (`b(1)=1,.true.,'x' b(2)=3,.false.,'y' b(3)%q=1`) raised `ValueError: Type <class 'list'> of [1, True, 'x'] cannot be converted to a Fortran type.` with sort=True.

**expected**

The same assignments as sort=False, in alphabetical order: `a = 0`, `b(3:5) = 1, 2, 3`, `t(2)%x = 7`.

**authority**

The library's own output with sort=False, and the round trip: re-reading the sorted file gives different data. The Namelist.start_index docstring says it holds the starting index of each vector. In Fortran, `b(3:5) = ...` and `b = ...` assign different elements. Sorting is only meant to change the order.

**cause**

f90nml/namelist.py, Namelist._write_nmlgrp, about lines 784-785 at c96cbeb: `grp_vars = Namelist(sorted(grp_vars.items(), ...))` builds a new Namelist from the items only. Its start_index, positional and sliced_attrs are empty, and the loop below reads those three attributes from the new object.

**fix**

Tested: all 160 existing tests pass, and the reproducer gives the expected output. The test run also included the fix for the other finding.

--- a/f90nml/namelist.py
+++ b/f90nml/namelist.py
@@ def _write_nmlgrp
+        grp_items = grp_vars.items()
         if sort:
-            grp_vars = Namelist(sorted(grp_vars.items(), key=lambda t: t[0]))
+            grp_items = sorted(grp_items, key=lambda t: t[0])
 
         print('&{0}'.format(grp_name), file=nml_file)
 
-        for v_name, v_val in grp_vars.items():
+        for v_name, v_val in grp_items:


**realism**

Anyone who uses the public sort=True option on a namelist containing an indexed array that does not start at 1, for example `x(0:2)`, or a derived-type element such as `t(2)%x`. Both are ordinary in model namelists. The result is silently wrong.

**duplicates**

Searched issues and PRs, open and closed, for: sort, sorted, sort=True, write sort, sort start_index, start index, index lost. Found nothing about lost indices. #50 (closed) is the original sort feature. #169, #178, #31 and #188 are about parsing or default indices, not sorted output. Open PRs are 200, 199, 198, 197 and 117. I read the diffs of 199 and 200 and part of 197; 197 does not touch namelist.py. 198 (unnamed groups) and 117 (column alignment) were judged by title only.

## Finding: marshallward/f90nml: Strings with a backslash before a quote, or ending in a backslash, are written corrupted (e.g. 'C:\data\')
**reproducer**

import io, f90nml
for s in ["C:\\data\\", "it's\\'", 'say \\"hi\\"', "a\\b", "it's"]:
    out = io.StringIO()
    f90nml.write({"g": {"s": s, "z": 1}}, out)
    text = out.getvalue()
    try:
        back = f90nml.reads(text)["g"]["s"]
    except ValueError as e:
        back = "ValueError: %s" % e
    print("ok " if back == s else "BAD", "in:", s, "| file:", text.splitlines()[1].strip(), "| read back:", back)


**actual**

`C:\data\` is written as `s = 'C:\data\''`. That string is never closed, so f90nml cannot read its own file (`ValueError: End-of-file reached before end of namelist.`). `say \"hi\"` reads back as `say \""hi\""`, and `it's\'` reads back as `it's\''`, each silently gaining quote characters. The last two strings are fine.

**expected**

`s = 'C:\data\'`, and every string reads back unchanged.

**authority**

The round trip. Fortran character literals have no backslash escape: only a doubled delimiter stands for a quote, so `'C:\data\''` is unterminated. f90nml's own parser follows this rule and reads `'C:\dir\'` correctly. In closed issue #22 the maintainer accepted that a backslash must be written as a single backslash.

**cause**

f90nml/namelist.py, Namelist._f90str, about lines 1173-1181 at c96cbeb. It runs separate replacements over repr(value), replacing `\'` and `\"` before un-escaping `\\`. When the value has a backslash before a quote or at the end, the second half of the escaped `\\` plus the following quote (or the closing delimiter) is mistaken for an escaped quote and doubled.

**fix**

Tested: all 160 existing tests pass, and all 8 strings I tried, including these, round-trip. Un-escape in a single pass (repr never emits `\"`):

--- a/f90nml/namelist.py
+++ b/f90nml/namelist.py
@@
 import platform
+import re
@@ def _f90str
-        # Replace Python quote escape sequence with Fortran
-        result = repr(str(value)).replace("\\'", "''").replace('\\"', '""')
-
-        # Un-escape the Python backslash escape sequence
-        result = result.replace('\\\\', '\\')
-
-        return result
+        # Replace Python quote escape sequence with Fortran, and un-escape the
+        # Python backslash escape sequence.  This must be a single pass, since
+        # an escaped backslash may be followed by a quote.
+        return re.sub(r"\\([\\'])",
+                      lambda m: "''" if m.group(1) == "'" else '\\',
+                      repr(str(value)))

Tabs and newlines are deliberately left as they are (written as `\t`, `\n`), because the maintainer chose that in #22.

**realism**

Windows users who store a directory with a trailing backslash, which is common for input and output directory settings. It also happens when an existing valid namelist containing `'C:\data\'` is just read and written back.

**duplicates**

Searched issues and PRs, open and closed, for: backslash, trailing backslash, windows path, quote, single quote, escape, _f90str. Closest is #22 (closed): it fixed doubled backslashes in general, not a backslash next to a quote or at the end. #126 (open) is about quoting paths in CLI arguments. #15, #137 and #119 came up in the searches; their titles describe other problems, and I did not open them. Read the diffs of open PRs 199 and 200 and part of 197; none touches _f90str. 198 and 117 were judged by title only.

## python-metar/python-metar at 979df487dd50f92187e6274698cc55503ee868df
Policy: None found: no CONTRIBUTING, PR template, AGENTS.md or AI policy in the repository, and the organisation's .github repository returned 404. PR #215, which openly states it was written by AI agents, was merged.

Tested: Read all of metar/Metar.py and metar/Datatypes.py on main and ran a small set of hand-written reports through string(), wind(), visibility() and runway_visual_range(). I did not run randomized round trips or a comparison with a reference decoder. Baseline test suite: 110 passed; with all fixes applied: 110 passed. By reading, I found no fault in the temperature, sea-level pressure, 3/6/24-hour precipitation, 24-hour temperature and altimeter handlers. Left out of the findings: (1) with minutes-only times just after the hour, the remark text shows the wrong hour. For a 0005Z report, 'PK WND 27030/55' gives 'peak wind: ... at 23:55' but the remark says 'at 0:55', and WSHFT 50 does the same. A one-line fix for each was tested, but reports normally include the hour in that case. (2) I1000 prints '0.00in' rather than a trace, but the author of #215 noted that FMH-1 defines no trace for ice accretion, so it is not reported. Already covered by open PRs: variable RVR bounds (#217), +FC (#218), sky layers without height (#219), cycle 24 (#220) and mixed fractions (#222).

## avwx-rest/avwx-engine at 3d86a31de92a14f6b67a779090e4f981d83eccb2
Policy: No CONTRIBUTING, AGENTS.md or AI policy found, and the organisation's .github repository returned 404. The PR template asks for tests, for documentation where relevant, and for an entry in the changelog.

Tested: Read parsing/core.py, remarks.py, speech.py, the shared, remarks and TAF translation modules, and most of current/metar.py, taf.py and pirep.py. Ran about ten hand-written METAR, TAF and PIREP reports, some with a fixed clock at day and month ends. No randomized testing, and NOTAM, SIGMET and the GFS/NBM forecasts were not tested. Baseline for tests/parsing and tests/current: 1046 passed; with both fixes: 1046 passed. The service, station and flight-path tests were not run. Two other oddities seen but not reported: the remarks translation key for the 24-hour temperature group puts the minimum before the maximum, so 400461006 becomes 410060046, and existing test data already contains keys in that order. A TAF valid to 3024 that is read on the 1st of the next month gets an end date of the 30th instead of the 1st (seen on 1 May), but only after the TAF has expired. Already covered by open PRs: mixed-fraction visibility (#93) and gusts of 100 or more (#92).

## Finding: avwx-rest/avwx-engine: Clouds are translated and spoken as "Sky clear" when the only layer has no height (VV///, OVC///, BKN///)
**reproducer**

from avwx import Metar, Taf

for r in (
    "EGLL 200550Z 24003KT 0200 FG VV/// 02/02 Q1021",
    "EGLL 200550Z AUTO 24003KT 6000 OVC/// 02/02 Q1021",
    "EGLL 200550Z AUTO 24003KT 6000 BKN///CB 02/02 Q1021",
):
    m = Metar.from_report(r)
    print(m.data.clouds)
    print(repr(m.translations.clouds), m.data.flight_rules)
    print(m.speech)

t = Taf.from_report("EGLL 201100Z 2012/2118 24010KT 9999 SCT030 TEMPO 2100/2106 0200 FG VV///")
print(repr(t.translations.forecast[1].clouds))
print(t.speech)

**actual**

translations.clouds is 'Sky clear' for all three METARs and for the TAF TEMPO line. The speech for the first METAR is 'Winds two four zero at 3 knots. Visibility point two kilometers. Sky clear. Fog. ...'. The parsed data is right: Cloud(type='VV', base=None), Cloud(type='OVC', base=None), and so on.

**expected**

Anything except 'Sky clear'. VV/// means the sky is obscured, and OVC///BKN/// is an overcast or broken layer of unknown height. Either describe the layer or leave the text empty, as is already done for clouds=None.

**authority**

WMO-No. 782 (Aerodrome Reports and Forecasts, 2025, PDF page 14) gives 'BKN////// or FEW///CB or SCT///' as the coding for a reported layer whose base is not available. The Civil Aviation Authority of New Zealand describes VV/// as 'vertical visibility unavailable' when fog or similar obscures the sky (seen in a web search summary, not on the page itself). The library itself parses these groups as VV, OVC and BKN layers.

**cause**

avwx/parsing/translate/base.py, clouds(): layers with cloud.base is None are skipped, then the last line returns 'Sky clear' whenever the output list is empty. It does not distinguish 'no layers' from 'layers without a height'. The METAR and TAF translations, summary and speech all use this function.

**fix**

--- a/avwx/parsing/translate/base.py
+++ b/avwx/parsing/translate/base.py
@@ def clouds(...)
-    return ", ".join(ret) + " - Reported AGL" if ret else "Sky clear"
+    if ret:
+        return ", ".join(ret) + " - Reported AGL"
+    # VV/// or OVC/// is a layer of unknown height, not a clear sky
+    return "" if values else "Sky clear"

Tested: all 1046 tests in tests/parsing and tests/current pass, and 'Sky clear' is gone from the reproducer output for these groups. A fuller fix that prints 'Overcast layer at unknown height' also works, but it breaks the existing test_clouds case (["BKN", "FEW020"] -> "Few clouds at 2000ft"), which deliberately omits layers without a base. The smaller change above keeps that behaviour. Not covered: a wholly unknown group such as //////CB is dropped by the parser, so clouds is empty and it still says 'Sky clear'.

**realism**

Any user of METAR or TAF translations, summaries or speech outside North America. VV/// is a normal group in dense fog, and OVC/// and BKN/// come from automated stations. The output says the sky is clear in LIFR fog, and the speech text is meant to be read aloud.

**duplicates**

Searched open and closed issues and PRs for "Sky clear", VV, "vertical visibility", 'clouds translation' and ceiling. Only #88, #89 and #90 matched. By title, #89 and #90 cover zero ceilings (VV000), missing temperatures and M1/4SM, and #90 is already in the tested commit, where this bug still occurs. A keyword search of the diffs of open PRs #91 and #94 found no change to this function.

## Finding: avwx-rest/avwx-engine: PIREP times from the previous UTC day are dated up to 24 hours in the future
**reproducer**

# pip install time-machine (only used to fix the clock)
import datetime as dt
import time_machine
from avwx import Pireps

with time_machine.travel(dt.datetime(2026, 3, 1, 0, 10, tzinfo=dt.timezone.utc), tick=False):
    p = Pireps.from_report("KMCO UA /OV KMCO/TM 2350/FL085/TP C172/TB LGT CHOP 340")
    print(p.data[0].time.dt)

**actual**

2026-03-01 23:50:00+00:00, which is 23 h 40 min in the future

**expected**

2026-02-28 23:50:00+00:00, which is 20 minutes ago

**authority**

The docstring of avwx.parsing.core.parse_date: 'If time_only, assumes hhmm format with current or previous day.' A PIREP reports something already observed, so its time cannot be hours ahead.

**cause**

avwx/parsing/core.py, parse_date(): with time_only=True the day is always target.day. The only later correction shifts by a month when the difference exceeds 200 hours, which an hhmm time can never reach. The 'previous day' case in the docstring is not implemented. avwx/current/pirep.py, _time(), uses the result unchanged.

**fix**

--- a/avwx/current/pirep.py
+++ b/avwx/current/pirep.py
@@
 from contextlib import suppress
+from datetime import datetime, timedelta, timezone
@@ def _time(...)
-    return core.make_timestamp(item, time_only=True, target_date=target)
+    time = core.make_timestamp(item, time_only=True, target_date=target)
+    # PIREPs only give hhmm, so a time still ahead of now was reported yesterday
+    if target is None and time and time.dt and time.dt > datetime.now(tz=timezone.utc) + timedelta(hours=1):
+        time.dt -= timedelta(days=1)
+    return time

Tested: all 1046 tests in tests/parsing and tests/current pass. With the clock at 00:10Z on 1 March, TM 2350 gives 28 Feb 23:50 and TM 0005 stays on 1 March. With the clock at 12:10Z on 5 March, TM 1215 (slightly ahead) stays on the same day. The one-hour allowance for clock skew is my choice. The fix is in pirep.py rather than parse_date because airsigmet.py also uses time_only for 'VALID UNTIL hhmm', which can correctly be in the future. An explicit issued date is left alone.

**realism**

Pireps.update() passes issued=None (avwx/base.py), so this is the default path. Anyone fetching PIREPs after 00Z (evening in the US) who receives reports from before 00Z gets timestamps nearly a day ahead, which breaks age filters and sorting. I reproduced it with from_report under a fixed clock, not with a live fetch.

**duplicates**

Searched open and closed issues and PRs for time_only, 'PIREP time', 'previous day', midnight, parse_date, PIREP and date. Nothing relevant. #87 and #88 change PIREP parsing but, by title, not dates, and both are in the tested commit. Open PR #94 calls make_timestamp(time_only=True) with its own target date; a keyword search of its diff found no fix for this.

## Finding: python-metar/python-metar: wind() and string() say "variable" when the wind direction is reported as missing (///05KT)
**reproducer**

from metar import Metar

for w in ("///05KT", "///15G25KT", "VRB05KT"):
    r = Metar.Metar("METAR EGPF 121150Z AUTO %s 9999 03/03 Q1010" % w, month=12, year=2026)
    print(w, "->", r.wind())

**actual**

///05KT -> variable at 5 knots
///15G25KT -> variable at 15 knots, gusting to 25 knots
VRB05KT -> variable at 5 knots

**expected**

The missing direction should not be described as variable, for example 'unknown direction at 5 knots'. VRB05KT should stay 'variable at 5 knots'.

**authority**

WMO-No. 782 (Aerodrome Reports and Forecasts, 2025, PDF page 6): when wind information is missing it is encoded as '///05KT if the wind direction is missing'. The library accepts /// and MMM as missing-direction markers in WIND_RE, separately from VRB.

**cause**

metar/Metar.py: _handleWind() leaves self.wind_dir = None for 'VRB', '///' and 'MMM' alike, and wind() prints 'variable at' whenever wind_dir is not set, so missing and variable cannot be told apart.

**fix**

--- a/metar/Metar.py
+++ b/metar/Metar.py
@@ __init__
         self.wind_dir = None  # wind direction [direction]
+        self._wind_dir_missing = False  # wind direction reported as missing
@@ _handleWind
         if wind_dir != "VRB" and wind_dir != "///" and wind_dir != "MMM":
             self.wind_dir = direction(wind_dir)
+        self._wind_dir_missing = wind_dir in ("///", "MMM")
@@ wind
             if not self.wind_dir:
-                text = "variable at %s" % wind_speed
+                if self._wind_dir_missing:
+                    text = "unknown direction at %s" % wind_speed
+                else:
+                    text = "variable at %s" % wind_speed

Tested: all 110 existing tests pass. The new output is 'unknown direction at 5 knots' for ///05KT, and VRB05KT is unchanged. The wording 'unknown direction' is a suggestion.

**realism**

Automatic stations with a failed wind vane but a working anemometer. A sensor fault is shown as a real observation of variable wind, including gusty wind such as 15G25KT. This is uncommon but valid input, and it is silent.

**duplicates**

Searched open and closed issues and PRs for "variable at", "missing direction" and 'wind direction'. #163 is about the AttributeError from wind_dir.compass() with VRB, not about this text. None of the open PRs (#217 to #222) covers it by title.

## Finding: python-metar/python-metar: visibility("SM") prints "0 miles" for 800 m and "1 miles" for 2400 m
**reproducer**

from metar import Metar

for v in ("0400", "0800", "1400", "2400"):
    r = Metar.Metar("METAR EDDF 010005Z 01005KT %s R25/0600 FG OVC002 M01/M03 Q1010" % v, month=1, year=2020)
    print(v, r.visibility("SM"), "|", r.runway_visual_range("SM"), "|", r.vis.value("SM"))

**actual**

0400 0 miles | on runway 25, 0 miles | 0.2485...
0800 0 miles | on runway 25, 0 miles | 0.4970...
1400 1 miles | on runway 25, 0 miles | 0.8699...
2400 1 miles | on runway 25, 0 miles | 1.4912...

**expected**

0.2, 0.5, 0.9 and 1.5 miles, and 0.4 miles for the 600 m runway visual range

**authority**

The visibility() docstring says 'Units may be statute miles ("SM") or meters ("M")', so this is a documented conversion. The library's own value("SM") returns the correct number. string() already keeps one decimal for kilometres, a smaller unit than the mile. This is a loss of precision in the text, not a breach of a METAR standard.

**cause**

metar/Datatypes.py, distance.string(): every unit except KM is formatted with '%.0f'. That suits metres and feet, but it removes the significant part of a low visibility converted to statute miles.

**fix**

--- a/metar/Datatypes.py
+++ b/metar/Datatypes.py
@@ distance.string
             if units == "KM":
                 text = "%.1f" % self.value(units)
+            elif units in ("SM", "MI") and self._units not in ("SM", "MI"):
+                # Whole miles would turn 800 meters into "0 miles"
+                text = "%.1f" % self.value(units)
             else:
                 text = "%.0f" % self.value(units)

Tested: all 110 existing tests pass and the reproducer gives the expected values. Side effect: 9999 now prints 'greater than 6.2 miles' instead of 'greater than 6 miles'. Values reported in miles are unchanged ('5 miles', '1 1/2 miles'). Open PR #222 edits the fraction branch of the same function, so a small merge conflict is possible.

**realism**

US users who print a non-US report in miles. Every low-visibility report is affected: anything below about 800 m reads '0 miles'. The default string() output uses the reported unit and is not affected, so the user has to ask for miles. A maintainer could treat the rounding as intended, so this is the weaker of the two python-metar findings.

**duplicates**

Searched open and closed issues and PRs for "0 miles", miles, 'visibility SM string' and Datatypes. #222 (open) fixes the whole-number part of mixed fractions such as 1 2/3 SM and does not touch metre-to-mile output. #74 also matched; by its title (ASOS 5 minute data) it is unrelated and I did not open it.

## OpenPIV/openpiv-python at abd7c9c15ef12a1b94aea5e5daa0403c25d569be
Policy: No refusal of AI-assisted work found. AGENTS.md, CLAUDE.md, .agents/skills and .github/copilot-instructions.md exist and address coding agents. No CONTRIBUTING file or PR template found in the repository, and no organisation .github repository. Relevant AGENTS.md rules: identical results for the Rust and Python backends (replace_nans stays Python only), tests that write files must use tmp_path, UTF-8 without BOM, run pytest and ruff.

Tested: Pure Python paths only (openpiv_rust not installed). Read: validation, filters, lib, scaling, preprocess, windef and most of tools. Ran: replace_outliers with 3 methods x 3 kernel sizes on a linear field (localmean and disk clean); prepare_mask_on_grid with 4 window sizes x 4 dtypes against a nearest-pixel reference; windef.piv end to end on the bundled images with bool and float static masks; dynamic_masking methods; existing suite (307 passed, 4 skipped, 2 failures from packages missing in my environment). Not tested: smoothn, tools.save/load round trips, 3D, phase_separation, and synthetic displacement accuracy.
Smaller things seen, not reported as findings: (a) windef.prepare_images accepts dynamic_masking_method 'edge' or 'intensity', but preprocess.dynamic_masking only knows 'edges', so 'edge' raises ValueError (run directly on dynamic_masking) and by reading the code 'edges' is silently ignored by windef; settings.py documents both spellings. This is a good candidate for a further small PR; a search for dynamic_masking found no report. (b) tools.rgb2gray uses 0.144 instead of the usual 0.114 for blue, so white 255 becomes 262.65. (c) By reading only: local_norm_median_val includes the centre vector in the median, while its docstring points to the Westerweel and Scarano method, which leaves it out; the Rust backend would have to change too.

## mapillary/mapillary_tools at b02fc3ce952789649c119f97c3b048d4646ced74
Policy: CONTRIBUTING.md has no AI rules. It asks for a branch from the default branch, tests for new code, a passing test suite and lint, and a signed Meta Contributor License Agreement (CLA), which the account owner has to complete personally. No AGENTS.md or PR template found, and no organisation .github repository.

Tested: Installed from the clone. Read: geo, telemetry, gpmf_parser, camm_builder, parts of camm_parser and uploader, exif_write, about a third of exif_read, the NMEA and GPX image geotaggers and the GPX serializer. Ran: CAMM build and parse round trips for 6 GPS rates x 4 movie timescales (10 min each) and 3 tracks x 4 timescales (30 min each), 3 mixed GPS and IMU cases, movie timescales of the sample videos in the repository. Baseline unit suite: 2225 passed, 46 skipped. 1 Hz CAMM tracks are clean. The EXIF, NMEA, GPX and GPMF code was only read, not fuzzed.
Seen by reading only, not run and not reported as a finding: geo.Point.interpolate_with interpolates longitude linearly, so a point between 179.9 and -179.9 would land near longitude 0, although compute_bearing in the same file handles the wrap at 180 degrees. Searches for antimeridian and dateline found no issue. It affects only tracks crossing the 180 degree meridian, such as in Fiji.

## Finding: OpenPIV/openpiv-python: replace_outliers(method='distance') never replaces anything with the default kernel_size=1, and is unweighted with kernel_size=2, because the kernel is an integer array
**reproducer**

import numpy as np
from openpiv import filters
y, x = np.mgrid[:8.0, :8.0]
u, v = x.copy(), y.copy()
u[3, 4] = 99.0
flags = np.zeros(u.shape, bool); flags[3, 4] = True
for method in ("localmean", "disk", "distance"):
    uf, vf = filters.replace_outliers(u, v, flags, method=method)  # default kernel_size=1
    print(method, uf[3, 4], vf[3, 4])

**actual**

localmean 4.0 3.0
disk 4.0 3.0
distance nan nan

The flagged vector, whose 8 neighbours are all valid, comes back as NaN in both components. With kernel_size=2 a direct neighbour and a diagonal neighbour get the same weight (measured contribution 0.125 and 0.125), so 'distance' silently behaves like a plain 3x3 mean.

**expected**

distance 4.0 3.0 (the weighted mean of the valid neighbours on a linear field), with weights that decrease with distance.

**authority**

The replace_nans docstring: 'distance - a circular kernel where the weight of each element depends on its distance from the center of the kernel. The weights are given by w_i = 1 - (d_i / d_max)^2', which are fractional weights. The replace_outliers docstring says invalid vectors are replaced by a weighted average of the neighbours that are valid. settings.py lists 'localmean', 'disk', 'distance' as the choices of filter_method.

**cause**

openpiv/lib.py, replace_nans(): `kernel = np.zeros([2 * kernel_size + 1] * len(array.shape), dtype=int)`, followed by `kernel[dist <= kernel_size] = dist_inv[dist <= kernel_size]`. The fractional weights are truncated on assignment. For kernel_size=1 the neighbour weight sqrt(2)-1 = 0.41 becomes 0 and only the centre (the NaN itself) keeps weight 1, so nothing can ever be filled. For kernel_size=2 the weights 1.83 and 1.41 both become 1 and 0.83 becomes 0. The integer dtype has been there since commit a9f4c91 (2020).

**fix**

--- a/openpiv/lib.py
+++ b/openpiv/lib.py
-    kernel = np.zeros([2 * kernel_size + 1] * len(array.shape), dtype=int)
+    kernel = np.zeros([2 * kernel_size + 1] * len(array.shape), dtype=float)

Tested: reproducer gives 4.0 3.0; with kernel_size=2 the near/diagonal contributions become 0.112/0.087. openpiv/test gives the same result as before the change (307 passed, 4 skipped, and the same 2 failures caused by my environment: PyYAML and package metadata not installed). Run together with the mask fix of the other OpenPIV finding.
Note for the PR: get_dist() computes linear weights (d_max - d), as the older docstring described, while the current docstring gives 1-(d/d_max)^2. The dtype change alone fixes the bug; whether to change the formula or the docstring is a separate small question for the maintainer.

**realism**

Anyone who chooses method='distance' in filters.replace_outliers with its default kernel_size=1, or sets filter_kernel_size=1. All outliers stay NaN and are passed on. PIVSettings users have default kernel size 2 and get the silent equal-weight variant. The existing tests only use kernel_size=2 for 'distance', so they do not catch it. replace_nans is Python only, so there is no Rust counterpart to change.

**duplicates**

Searched open and closed issues and PRs for: replace_nans, 'distance kernel', filter_method, replace_outliers, 'distance filter outlier nan'. No report found. Read #331 and #330 (closed): they are about NaNs left behind in large invalid regions when there are too few iterations. That is a different cause, although this bug has the same symptom. None of the 4 open PRs is about this by title (I did not read their diffs).

## Finding: OpenPIV/openpiv-python: A 0/1 float image mask masks every vector of the field (spline ringing in map_coordinates), in prepare_mask_on_grid and windef.piv static_mask
**reproducer**

import numpy as np
from openpiv.preprocess import prepare_mask_on_grid
from openpiv.pyprocess import get_rect_coordinates
x, y = get_rect_coordinates((512, 512), 32, 16)
mask = np.zeros((512, 512))          # numpy default dtype, 1 = masked
mask[200:300, 200:300] = 1
print("bool ", prepare_mask_on_grid(x, y, mask.astype(bool)).sum(), "of", x.size)
print("float", prepare_mask_on_grid(x, y, mask).sum(), "of", x.size)

**actual**

bool  36 of 961
float 961 of 961

End to end with windef.piv(PIVSettings()) on the bundled test images and a 100x100 px static_mask: the bool mask gives 144 of 2790 vectors masked; the same mask as float gives 2790 of 2790 masked, and u is 0 for every vector in the saved file. No warning. In addition, with a bool mask and half-pixel window centres (window 33, overlap 16) 25 vectors were masked where the nearest pixel says 36.

**expected**

36 of 961 in both cases (144 of 2790 in the windef run): only grid points inside the masked square are masked.

**authority**

prepare_mask_on_grid docstring: 'image_mask (np.ndarray): image of the mask, 1 or True is to be masked', returns 'boolean array of the size of x,y with 1 where the values are masked'. Independent reference: looking up the mask at the nearest pixel of each grid point gives 36.

**cause**

openpiv/preprocess.py:190 `return map_coordinates(image_mask, [y,x]).astype(bool)`, and the same expression in openpiv/windef.py:158, 252, 283 and 923. map_coordinates defaults to order=3 cubic spline interpolation. For float input the result at every grid point is a tiny nonzero number (spline prefilter ringing and round-off), and astype(bool) turns any nonzero value into True. Integer and bool masks escape at integer coordinates only because the output is cast to the input dtype.

**fix**

Use nearest-neighbour lookup for a label image:
--- a/openpiv/preprocess.py
-    return map_coordinates(image_mask, [y,x]).astype(bool)
+    return map_coordinates(image_mask, [y,x], order=0).astype(bool)
--- a/openpiv/windef.py  (lines 158, 252, 283)
-        grid_mask = scn.map_coordinates(image_mask, [y, x]).astype(bool)
+        grid_mask = scn.map_coordinates(image_mask, [y, x], order=0).astype(bool)
--- a/openpiv/windef.py  (line 923)
-        grid_mask = scn.map_coordinates(settings.static_mask, [y, x]).astype(bool)
+        grid_mask = scn.map_coordinates(settings.static_mask, [y, x], order=0).astype(bool)

Tested: bool, uint8, int and float masks all give the nearest-pixel count for windows 32, 64, 24 and 33; windef.piv gives 144 of 2790 for both bool and float; test suite result unchanged (307 passed, same 2 environment failures).

**realism**

Anyone who builds a mask with np.zeros(shape) and sets the region to 1, which is float64 by default, or computes 0/1 float masks. prepare_mask_on_grid documents 1 as a valid mask value. Weaker point: the comment on PIVSettings.static_mask says 'boolean matrix of image shape', so for windef alone a maintainer could call float input unsupported; prepare_mask_on_grid is the stronger case and should lead the PR.

**duplicates**

Searched open and closed issues and PRs for: 'map_coordinates mask', static_mask, grid_mask, prepare_mask_on_grid, 'masking all vectors', mask. Only general masking items by title (#243, #260, #169); no report of this found.

## Finding: mapillary/mapillary_tools: GPS times in uploaded CAMM track drift away from the video: every sample duration is truncated, and the errors add up (8 s after 30 min at 10 Hz)
**reproducer**

import io
from mapillary_tools import geo
from mapillary_tools.camm import camm_builder, camm_parser
from mapillary_tools.mp4 import construct_mp4_parser as cparser, simple_mp4_builder as builder

TIMESCALE = 1000  # movie timescale, what ffmpeg writes
src = cparser.MP4WithoutSTBLBuilderConstruct.build_boxlist([
    {"type": b"ftyp", "data": b"test"},
    {"type": b"moov", "data": [{"type": b"mvhd", "data": {
        "creation_time": 1, "modification_time": 2,
        "timescale": TIMESCALE, "duration": 1800 * TIMESCALE}}]},
])
pts = [geo.Point(time=i / 10, lat=1, lon=2, alt=3, angle=None) for i in range(18000)]  # 10 Hz, 30 min
out = builder.transform_mp4(
    io.BytesIO(src),
    camm_builder.camm_sample_generator2(camm_parser.CAMMInfo(mini_gps=pts)))
got = camm_parser.extract_camm_info(io.BytesIO(out.read())).mini_gps
print("last point in ", pts[-1].time)
print("last point out", got[-1].time)

**actual**

last point in  1799.9
last point out 1791.559

Other measured maximum errors after 10 minutes at movie timescale 600 or 1000: 5 Hz 1.8 s, 10 Hz 2.8 s, 18 Hz 6.0 s, 18.2 Hz 10.3 s, 30 Hz 6.0 s. At 30000: 0.06 to 0.40 s for these rates. At 90000: at most 0.13 s. 1 Hz tracks are practically unaffected (at most 0.003 s over 30 min).

**expected**

Every point keeps its time to within one tick of the media timescale (1 ms here): last point out 1799.9.

**authority**

The round trip through the project's own writer and reader, and the comment in camm_builder._media_timescale: 'Make sure the precision of timedeltas not lower than 0.001 (1ms)'. In MP4 a sample's time is the sum of the preceding stts durations, so the per-sample rounding must not accumulate.

**cause**

mapillary_tools/camm/camm_builder.py, convert_telemetry_to_raw_samples(): `timedelta = int((measurements[idx + 1].time - measurement.time) * timescale)`. int() truncates each difference, always downwards. Even a nominally exact interval loses a tick through floating point (0.1 s * 1000 = 99.99999 becomes 99). The reader sums the durations, so the losses accumulate over the track.

**fix**

--- a/mapillary_tools/camm/camm_builder.py
+++ b/mapillary_tools/camm/camm_builder.py
-            timedelta = int((measurements[idx + 1].time - measurement.time) * timescale)
+            # Round the times, not the time between them: the errors of rounded
+            # durations add up along the track
+            timedelta = round(measurements[idx + 1].time * timescale) - round(
+                measurement.time * timescale
+            )

Tested: maximum error over 30 min becomes at most 0.0005 s at timescale 1000 for 10 Hz and 18.17 Hz. Baseline tests/unit: 2225 passed, 46 skipped. With this fix plus the edit list fix of the other finding, `pytest tests/unit -k "camm or upload or mp4"`: 319 passed, 2 skipped; the full suite was not completed with the fix. Note: check_point_times() mirrors the old int() formula for its overflow limit, so at the exact 32-bit boundary the two can now differ by one tick; its comment should be adjusted.

**realism**

Videos with a GPS track above about 1 Hz and a coarse movie timescale: files written or remuxed by ffmpeg (default movie timescale 1000) with a 5, 10 or 18 Hz track, for example a 10 Hz GPX or NMEA log or a GoPro file that was cut or remuxed. Uploader builds the CAMM track of the upload with this function by default, no option needed. In the repository's own test data sample-5s.mp4 has timescale 1000, while the original hero8.mp4 has 90000, so untouched GoPro files lose only about 0.1 s. At 60 km/h, 8 s is over 130 m of position error at the end of the video, with no warning. Possibly related to the open report #681 (positions of uploaded Viofo videos do not match), but I did not verify that and it should not be claimed.

**duplicates**

Searched open and closed issues and PRs for: 'camm drift', 'camm timedelta', convert_telemetry_to_raw_samples, 'sample duration', truncat, 'timestamps drift', 'rounding camm', 'camm timescale', camm_builder, 'GPS offset video uploaded', 'video GPS shifted'. Hits by title were #930, #888, #828, #842, which are about other timestamp problems. No report of this found. Open PRs #982 and #983 are about sampled JPEGs.

## Finding: mapillary/mapillary_tools: With IMU data enabled, GPS and IMU times in the uploaded CAMM track are shifted by the time of the first GPS point
**reproducer**

import io
from mapillary_tools import geo, telemetry
from mapillary_tools.camm import camm_builder, camm_parser
from mapillary_tools.mp4 import construct_mp4_parser as cparser, simple_mp4_builder as builder

TIMESCALE = 90000
src = cparser.MP4WithoutSTBLBuilderConstruct.build_boxlist([
    {"type": b"ftyp", "data": b"test"},
    {"type": b"moov", "data": [{"type": b"mvhd", "data": {
        "creation_time": 1, "modification_time": 2,
        "timescale": TIMESCALE, "duration": 10 * TIMESCALE}}]},
])
gps = [geo.Point(time=3.0 + i, lat=1, lon=2, alt=3, angle=None) for i in range(5)]
accl = [telemetry.AccelerationData(time=i / 10, x=0, y=0, z=1) for i in range(100)]
data = builder.transform_mp4(
    io.BytesIO(src),
    camm_builder.camm_sample_generator2(camm_parser.CAMMInfo(mini_gps=gps, accl=accl))).read()
print("gps in ", [p.time for p in gps])
print("gps out", [round(p.time, 2) for p in camm_parser.extract_camm_info(io.BytesIO(data)).mini_gps])
print("accl in from", accl[0].time, "out from",
      camm_parser.extract_camm_info(io.BytesIO(data), telemetry_only=True).accl[0].time)

**actual**

gps in  [3.0, 4.0, 5.0, 6.0, 7.0]
gps out [6.0, 7.0, 8.0, 9.0, 10.0]
accl in from 0.0 out from 3.0

**expected**

gps out [3.0, 4.0, 5.0, 6.0, 7.0] and accl out from 0.0

**authority**

The round trip through the project's own writer and reader. The code comment says the empty edit is there 'to skip the initial gap'. An empty edit delays the whole track, so its length must be the time of the first sample in the track, not of the first GPS point.

**cause**

mapillary_tools/camm/camm_builder.py, camm_sample_generator2(): the edit list is computed from `track`, which holds only gps and mini_gps points, but the samples written are `measurements`, which also hold accl, gyro and magn. If the IMU data start before the first GPS point, media time 0 is the first IMU sample while the empty edit is as long as the first GPS time, so every measurement is delayed by the difference.

**fix**

In camm_sample_generator2, delete the block 'Multiplex points for creating elst' (track = [...], sort, negative-time filter, elst = ...) and, after `measurements` has been built, sorted and filtered:
+        elst = _create_edit_list_from_points(
+            [measurements], movie_timescale, media_timescale
+        )

Tested: output equals input for first GPS point at 0, 1 and 3 s with IMU data from 0 s; GPS-only tracks give the same results as before; `pytest tests/unit -k "camm or upload or mp4"`: 319 passed, 2 skipped (together with the drift fix). The type annotation of _create_edit_list_from_points (Sequence[Sequence[geo.Point]]) needs widening to TelemetryMeasurement; I did not run mypy.

**realism**

GoPro uploads with MAPILLARY__EXPERIMENTAL_ENABLE_IMU=YES where the first used GPS point is later than the start of the video, for example because the GPS had no lock yet. The option is off by default and marked experimental, so this is clearly weaker than the drift finding. It fits as a second commit in the same PR, or can be left out.

**duplicates**

Searched open and closed issues and PRs for: elst, 'empty edit', 'camm edit list', IMU, camm_builder, 'video GPS shifted'. Found only the feature PRs #692 and #694 and the epoch fixes #828, #842, #846 by title. No report of this found.
