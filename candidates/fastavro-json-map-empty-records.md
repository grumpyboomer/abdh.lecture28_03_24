Read JSON maps whose values are empty records

`json_reader` raises `ValueError: no value and no default` when a map's values are an empty record, or a record whose last field is an empty record. The JSON written by `json_writer` for the same data is correct (the writer side was fixed in #909):

```python
import io
from fastavro import json_writer, json_reader

schema = {
    "type": "record",
    "name": "Root",
    "fields": [
        {"name": "m", "type": {"type": "map", "values": {"type": "record", "name": "Empty", "fields": []}}},
        {"name": "after", "type": "int"},
    ],
}
out = io.StringIO()
json_writer(out, schema, [{"m": {"a": {}}, "after": 7}])
out.seek(0)
list(json_reader(out, schema))  # ValueError: no value and no default
```

Cause: nothing is read for an empty record, so after the value is read, its record production is still unexpanded on the parser stack. The loop added in #938 only runs actions already on top of the stack, so the record's `RecordStart`/`RecordEnd` ran later, at the next `advance` (`MapEnd` or the next key), after the entry had been deleted. `_push_and_adjust` then looked the key up in the map, didn't find it and fell back to a default that doesn't exist. Arrays aren't affected.

Fix: in `iter_map`, also expand `Sequence` symbols while closing the entry, so the record's actions run while the entry is still the current object. Only a value that read nothing can leave a `Sequence` on top there, and it can only expand into actions.

Tests: added `test_map_of_empty_records` in `tests/test_json.py` (map of empty records, record ending in an empty record, map of maps of empty records, union of null and an empty record). All 4 cases fail without the change with the error above and pass with it.

Checks run (Windows, Python 3.13, pure Python, because the Cython extensions are not built here; `json_reader` always uses `_read_py`):
- `pytest tests --ignore=tests/test_block_reader.py`: 646 passed, 13 skipped (642 passed, 13 skipped before). `test_block_reader.py` was not run: it imports `zlib_ng`, whose DLL cannot load at this machine's path length.
- black 26.12.0 `--check`: changed files clean (two `.pyi` files are reported on main too).
- flake8 (`run-tests.sh` options): clean.
- mypy 1.18.2 `./fastavro`: the same 4 errors before and after (missing `backports`, `.pyi` names), none in `json_decoder.py`.
- A randomized round trip of 6000 nested schemas (records, maps, arrays, unions, many empty records) through `json_writer`/`json_reader`: 439 failed before the change, none after.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
