# Refuse writes to readonly coils in SimDevice.

`SimData(readonly=True)` has no effect on coils when the device uses separate blocks. The write succeeds and changes the value, while the same write to a readonly holding register is answered with ILLEGAL_ADDRESS.

```python
coils = [SimData(0, values=[True] * 8, datatype=DataType.BITS, readonly=True)]
device = SimDevice(1, simdata=(coils, [], [], []))
# client: write_coil(0, False) -> accepted
```

The runtime flags are kept per register, but a register can hold both readonly and writable coils. The runtime now keeps the readonly address ranges of the two bit blocks and checks them before a write. Shared blocks already worked and are not changed.

A related question, not changed here: coil addresses that are not defined, but lie between two defined ranges, can be read and written. The documentation says that undefined addresses give an exception. Is this intended for coils?

The new test covers writes that touch, overlap and avoid a readonly range. pytest, ruff and zuban pass on Python 3.13.

AI assistance was used to find, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

