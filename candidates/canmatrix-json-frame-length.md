json/yaml: keep the frame length in the default export

The default JSON and YAML export does not write the length of a frame, so every frame comes back with 8 bytes:

```
a.dbc:                canconvert a.dbc a.json && canconvert a.json b.dbc
BO_ 1 Short: 2 A      BO_ 1 Short: 8 Vector__XXX
BO_ 2 Fd: 64 A        BO_ 2 Fd: 8 Vector__XXX
```

A shorter frame gets the wrong DLC, and a CAN FD frame ends up too small for its signals.

The default export now writes `"length"`, as `--jsonExportAll` already does and the loader already reads. It is one added key per message in the output.

Testing (Windows, Python 3.13, on development ac555c8):
- The new test covers JSON and YAML with 2 and 64 bytes. All 4 cases fail without the fix and pass with it.
- `tests/` with the fix: 808 passed, 1 skipped. Coverage was switched off for this run.
- mypy could not be run here (a local path-length problem).

#1052 (open) adds `length` to this export for multiplexed frames only. This change covers all other frames, and I can rebase it if #1052 is merged first.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
