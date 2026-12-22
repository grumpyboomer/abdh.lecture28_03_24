core: write char bytes above 0x7f and array info values in write_ulog

`ULog.write_ulog` fails on two kinds of valid input, leaving a partial file:

- A `char` field (or `char[]` element) holding a byte above 0x7f, such as UTF-8 text or a byte after the terminating zero. The value is read as `np.int8`, so it is negative, and `chr()` raises `ValueError: chr() arg not in range(0x110000)`. `Data.get_string_field` already expects such bytes (it decodes them with replacement), but the log cannot be written back. The writer now packs the byte that was read (`struct.pack('<b', value)`), which also keeps bytes that are not valid UTF-8.
- An info message of an array type other than `uint8_t[]`, such as `int32_t[2]` or `float[3]`, raises `KeyError: 'int32_t[2]'`. The reader keeps these values as raw bytes (the `else` branch of `_MessageInfo`), so the writer now writes them back as they are, as it already did for `uint8_t[]` (#81). Basic types are packed as before.

Tests (in `test/test_ulog.py`, built with the existing `_build_ulog` helper):
- `test_write_char_fields_with_any_byte`: a `char[4]` and a `char` field with bytes `c3 a9 00 ff` and `80`, written to memory and read back; the dataset is equal and `get_string_field` still gives `'é'`.
- `test_write_array_info_messages`: `int32_t[2]` and `float[3]` info messages and a continued `uint16_t[2]` info-multiple message are written and read back equal.

Both tests fail on current `main` (07efc5b) with the errors above and pass with the change.

Checks run on Windows, Python 3.13, numpy 2.x:
- `pytest test/test_ulog.py test/test_extract_message.py`: 22 passed.
- The rest of the suite: `test_db.py`, `test_migration.py` and `test_px4.py` have the same failures on this machine with and without the change (Windows paths / symlinks), and `test_cli.py` and `test_px4_events.py` could not be collected because the `libevents` submodule could not be cloned here. I rely on CI for those.
- `pylint` (4.2.1) on the changed files: the same messages before and after; no new ones.

This change was prepared with the help of an AI assistant (Claude); I reviewed it and the test results above.
