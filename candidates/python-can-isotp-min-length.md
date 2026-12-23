Use the escape sequence for small single frames padded over 8 bytes

With `tx_data_min_length` over 8, a payload of up to 7 bytes is sent with its size in the first byte of a CAN message longer than 8 bytes. ISO-15765-2 forbids this, and the receiver in this library drops such a message with a `MissingEscapeSequenceError`:

```python
import isotp
frames = []
def layer(txid, rxid, rxfn, txfn, **params):
    address = isotp.Address(txid=txid, rxid=rxid)
    return isotp.TransportLayerLogic(rxfn, txfn, address=address, error_handler=print, params=params)

sender = layer(1, 2, lambda timeout: None, frames.append, can_fd=True, tx_data_length=64, tx_data_min_length=12)
receiver = layer(2, 1, lambda timeout: frames.pop(0) if frames else None, print)
sender.send(b"\x01\x02\x03")
sender.process()
print(frames[0].data.hex())
receiver.process()
print(receiver.recv())
```

| | frame sent | received |
|---|---|---|
| before | `03010203cccccccccccccccc` | nothing, `MissingEscapeSequenceError` |
| after | `0003010203cccccccccccccc` | `01 02 03` |

The sender picked the format from the size of the payload and the address prefix, before the padding. Now it also uses the escape sequence when the minimum length is over 8. Nothing changes with a minimum length of 8 or less, or `None`.

I found this by connecting two layers with random parameters, addressing modes and payload sizes. Before the change, 76 of 1500 exchanges failed, all with this error. After it, 2500 of 2500 were correct.

Tests on Windows with Python 3.13: 138 passed and 31 skipped (they need a Linux CAN socket). The new test fails without the change.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
