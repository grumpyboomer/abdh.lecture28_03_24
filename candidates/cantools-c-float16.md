c_source: convert 16 bits floating point signals

The Python codec supports 16 bits floating point signals, but the generated C code does not. It declares them as `double`:

- unpack copies 8 bytes from a `uint16_t` variable, which reads out of bounds (gcc reports it with `-Warray-bounds`)
- pack sends the low 2 bytes of the `double`

This declares them as `float`, like 32 bits signals, and adds `pack_float16()`/`unpack_float16()` helpers that are emitted only when a message needs them. Generated code for other databases is unchanged.

I compared the helpers with NumPy's half precision: all 65,536 values for unpack, and over 613 million `float` values for pack, including subnormals, infinities, NaN and rounding ties, at `-O0` and `-O3`.

Before rebasing, the Python and C test suites, ruff and mypy passed. A new DBC file with its generated source covers this in both.

After rebasing onto master 705bdc1 (Windows, Python 3.13, no C compiler here, so the C tests and the NumPy comparison were not rerun): `pytest tests` 649 passed, 23 skipped, with the plot tests left out (matplotlib's DLLs cannot load at this computer's path length); `ruff check src tests` clean; `test_generate_c_source` fails without the `c_source.py` change and passes with it. mypy was not rerun (its compiled build cannot load here either).

AI assistance was used to find, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

