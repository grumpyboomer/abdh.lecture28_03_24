Fix reading captures of Non-Conforming Datasets

`read_samples_in_capture()` returns the wrong samples for Non-Conforming Datasets that reference another file, such as every WAV or BLUE file opened with `sigmf.fromfile()`:

```python
meta = sigmf.fromfile("test.wav")     # 22050 samples, 44 header bytes
len(meta.read_samples())              # 22050
len(meta.read_samples_in_capture(0))  # 22028, and they start 22 samples too late
```

The capture byte boundaries count from the start of the file, header included, but `_read_datafile()` adds `data_offset`, which already skips that header. So the header is skipped twice. There is no error, and if the file has enough trailing bytes the length even looks right.

`get_capture_byte_boundaries()` was also wrong for the last capture when the dataset size is given (archives and BLUE files): that size already excludes the trailing bytes and the skipped header, but the trailing bytes were subtracted again and the header was not added.

Now the boundaries are the positions in the dataset file in all cases, and `read_samples_in_capture()` takes off the header that `data_offset` already skips. `.sigmf-data` files with `core:header_bytes` are read as before.

**Tests**
- `test_read_capture` checks a two-capture NCD as an object, `.sigmf-meta`, `.sigmf` and `.sigmf.zip`. `test_capture_byte_boundaries` now also compares a recording with trailing bytes to its archive. Both fail without the fix.
- With the WAV and BLUE files of `example_nonsigmf_recordings`, `read_samples_in_capture(0)` now equals `read_samples()` for all 11. Before, it differed for the 10 that contain samples.
- I ran the suite on Windows with Python 3.13 only. Windows cannot delete or overwrite mapped files, so I used a local pytest plugin (not in this PR) that ignores cleanup errors and reads files instead of mapping them: 147 passed, 2 failed. `test_uncompressed_archive_uses_memmap` fails because of that plugin and passes without the file reading part. The Signal Hound `test_fromfile_ncd` also fails without this change, as my checkout of the sample XML has CRLF line endings.
- `ruff format` is clean, and `ruff check` reports the same 64 findings as `main`.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
