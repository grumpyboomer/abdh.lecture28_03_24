A handler can return `("/address", arg1, arg2, ...)` to send a reply. Since 2.0.0, a reply with exactly four integers between 0 and 255 is sent as one MIDI packet instead of four integers.

```python
dispatcher.map("/color", lambda address: ("/reply", 1, 2, 3, 4))
```

| Handler returns | 1.10.3 | 2.0.0 | This PR |
| --- | --- | --- | --- |
| `("/reply", 1, 2, 3, 4)` | `[1, 2, 3, 4]` | `[(1, 2, 3, 4)]` | `[1, 2, 3, 4]` |
| `("/reply", 1, 2, 3, 400)` | `[1, 2, 3, 400]` | `[1, 2, 3, 400]` | `[1, 2, 3, 400]` |
| `("/reply", (1, 2, 3, 4))` | `[(1, 2, 3, 4)]` | `[(1, 2, 3, 4)]` | `[(1, 2, 3, 4)]` |

So the type of the reply also changes with the values: the same handler sends four integers as soon as one of them is above 255.

#245 made `build_msg()` treat a 4-tuple of bytes as a MIDI packet. The servers call it with `r[1:]`, which is a tuple as well. They now pass a list, which `build_msg()` documents as the way to send four separate integers. This is changed in all four places: the UDP, asyncio UDP, TCP and asyncio TCP servers. A MIDI packet can still be returned as in the last row.

Tests: one new test for each of the four servers fails without the change, and one more checks that a MIDI packet is still sent as one. The full suite passes (314 passed, on Windows with Python 3.13), and `ruff check`, `ruff format --check` and `mypy --platform linux` are clean. I also ran the cases in the table over real UDP and TCP sockets with the threading servers.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
