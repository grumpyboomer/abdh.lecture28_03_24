Fix the attributes of GPIB and USB sessions

## Summary

Some VISA attributes of simulated GPIB and USB sessions are wrong:

| Resource | Attribute | Before | After |
|---|---|---|---|
| `GPIB2::8::INSTR` | `interface_number` | 0 | 2 |
| `GPIB2::8::INSTR` | `termchar` | 2 (the board number) | 10 (line feed, the VISA default) |
| `USB1::0x1111::0x2222::SN::3::INSTR` | USB interface number | 1 (the board number) | 3 |
| `USB1::0x1111::0x2222::SN::3::INSTR` | `manufacturer_id`, `model_code` | `'0x1111'`, `'0x2222'` | 0x1111, 0x2222 as integers |

With the bundled definitions, the last one means that code reading the ids fails:

```python
rm = pyvisa.ResourceManager("@sim")
rm.open_resource("USB0::0x1111::0x2222::0x1234::0::INSTR").manufacturer_id
# ValueError: invalid literal for int() with base 10: '0x1111'
```

The GPIB session stored the board under `termchar` instead of `interface_number`. The USB sessions used the board for both interface numbers and kept the ids as text. Ids that are not numbers are still kept as they are written, so existing definition files with such names can be opened as before.

## News fragment

- [x] Fragments in the `gpib` and `usb` sections
- [x] Chosen fragment type: `bugfix`

## Testing

`pytest pyvisa_sim` on Windows with Python 3.13: 140 passed. All 9 new test cases fail without the change. `ruff check`, `ruff format --check` and `mypy` are clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
