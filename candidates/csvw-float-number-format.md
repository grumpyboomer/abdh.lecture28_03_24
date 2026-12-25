Apply number formats to float, double and number

`decimalChar`, `groupChar` and number patterns only work for `decimal` and the integer types. With `double`, `float` or `number`, a column like this one cannot be read:

```python
>>> from csvw import Datatype
>>> dt = Datatype.fromvalue({'base': 'double', 'format': {'decimalChar': ',', 'groupChar': '.'}})
>>> dt.read('1.234,5')
ValueError: invalid lexical value for float: 1.234,5
>>> dt.formatted(1234.5)
'1234.5'
```

Reading ignored both characters, and writing ignored the format altogether, so written values may not match their own description. It also affects data packages, because `number` fields with a `decimalChar` are converted to this datatype. The [CSVW spec](https://www.w3.org/TR/tabular-data-model/#formats-for-numeric-types) defines these formats for all numeric types.

The three float types now use the same code as `decimal`: I moved the pattern check, the separator handling and the pattern formatting into small functions that both call. Values without a format, and infinities and NaN, are written as before.

Things to know:

- Writing with a pattern now rounds to it (`0.00` writes `0.123` as `0.12`), as `decimal` does. Before, `0.123` was written, and reading it back failed because it does not match the pattern.
- A few patterns still cannot read what they write, also as with `decimal`: `0.00;0.00-` for negative numbers, and `0.0E0` for exponents of two digits. Large floats with such a pattern could be read back before, because it was ignored on writing.
- Babel rounds with the current decimal context, which raised `InvalidOperation` for values like `1e27`. The pattern formatting now uses a larger precision, so this works for `decimal` too.

Tests: the full suite with the W3C test files gives 883 passed, 16 xfailed, 1 failed on Windows with Python 3.13 (852, 16 and 1 without the change). The failure is `test_csvwdescribe`, which needs the `frictionless` command, not installed here. 27 of the 31 new cases fail without the change. I also compared 60,000 random values and formats: `double` and `decimal` agree whenever `decimal` can read the value, and `decimal` itself gives the same results as before, except for the large values that used to raise.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
