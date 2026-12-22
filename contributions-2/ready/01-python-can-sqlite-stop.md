# Write all queued messages when SqliteWriter stops

## Summary of Changes

`SqliteWriter.stop()` promises that all messages added before the call are written. When more than `MAX_BUFFER_SIZE_BEFORE_WRITES` (500) messages were queued, the writer thread wrote one batch, saw the stop event and dropped the rest without an error.

```python
writer = can.SqliteWriter("log.db")
for i in range(5000):
    writer.on_message_received(can.Message(arbitration_id=i))
writer.stop()
writer.num_frames  # 501
```

`python -m can.logconvert` is affected too: converting a log of 5000 messages to `.db` stored 2505 of them in one run.

- The thread now stops only once its queue is empty. `stop()` already prevents new messages from being queued.

## Related Issues / Pull Requests

- None found

## Type of Change

- [x] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Refactoring
- [ ] Other (please describe):

## Checklist

- [x] I have followed the [contribution guide](https://python-can.readthedocs.io/en/main/development.html).
- [x] I have added or updated tests as appropriate.
- [x] I have added or updated documentation as appropriate.
- [x] I have added a [news fragment](doc/changelog.d/) for towncrier.
- [ ] All checks and tests pass (`tox`).

## Additional Notes

I ran pytest on Python 3.13, black, ruff, and pylint on the changed module, but not the whole `tox` matrix. The new test fails without the fix.

AI assistance was used to find, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
