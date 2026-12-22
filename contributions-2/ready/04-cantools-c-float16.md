# c_source: convert 16 bits floating point signals

The Python codec supports 16 bits floating point signals, but the generated C code does not. It declares them as `double`:

- unpack copies 8 bytes from a `uint16_t` variable, which reads out of bounds (gcc reports it with `-Warray-bounds`)
- pack sends the low 2 bytes of the `double`

This declares them as `float`, like 32 bits signals, and adds `pack_float16()`/`unpack_float16()` helpers that are emitted only when a message needs them. Generated code for other databases is unchanged.

I compared the helpers with NumPy's half precision: all 65,536 values for unpack, and over 613 million `float` values for pack, including subnormals, infinities, NaN and rounding ties, at `-O0` and `-O3`.

The Python and C test suites, ruff and mypy pass. A new DBC file with its generated source covers this in both.

AI assistance was used to find, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

