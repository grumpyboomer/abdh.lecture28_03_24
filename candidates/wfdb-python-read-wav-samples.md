Read .wav samples as stored in read_wav

`read_wav` changes the samples it reads:

- 16-bit files: every sample is divided by `2 * adc_res`, so by 32. A stored 1000 is returned as 31, 32767 as 1023, and 1 and 31 both become 0.
- 8-bit files: the unsigned bytes are read as 16-bit pairs, so `d_signal` has half as many rows as `sig_len`, with meaningless values.

WFDB's `wav2mit` does not change the samples at all. It writes a header that reads the .wav data from byte 44 as format 16 (16-bit files) or format 80 (8-bit files), with the gains and ADC zeros that `read_wav` already copies. This PR makes `read_wav` return the values such a header gives: `<i2` samples for 16-bit files, and the bytes minus 128 (format 80) for 8-bit files. Only the sample decoding changes; the rest of the returned record is as before.

To reproduce on `main`:

```python
import numpy as np, wfdb
from wfdb.io.convert import wfdb_to_wav, read_wav

wfdb.wrsamp("rec", fs=250, units=["mV"], sig_name=["a"], fmt=["16"],
            adc_gain=[200.0], baseline=[0], d_signal=np.array([[1000], [1], [31]]))
wfdb_to_wav("rec")
print(read_wav("rec.wav", delete_file=False, record_only=True).d_signal.ravel())
# main: [31  0  0]   this PR: [1000    1   31]
```

Tests (new class `TestReadWav` in `tests/io/test_convert.py`):

- a 16-bit and an 8-bit two-channel file written with the standard `wave` module: `read_wav` returns the stored values, and the same values as `rdrecord` gives for a minimal header that reads the file as format 16 or 80 from byte 44, as `wav2mit` writes it;
- a file written by `wfdb_to_wav` (record 100) is read back unchanged.

All 3 fail on `main` (values divided by 32; `cannot reshape array of size 3 into shape (2)` for the 8-bit file) and pass with the change.

Checks run on Windows, Python 3.13:

- `pytest tests/io/test_convert.py`: 83 passed, 1 skipped, 1 failed (`TestWfdbToMat::test_missing_samples_preserved`, which cannot import soundfile's `_cffi_backend` DLL at this folder's path length; it fails the same on `main`).
- `pytest -m "not network"`: 2610 passed, 30 skipped, 67 failed, 1 error, against 2607 passed and the same 67 failed and 1 error on `main`. The failures are the same tests on both, from the same DLL import error (FLAC and archive tests).
- `ruff format --check .` and `ruff check .` (0.17.6): clean.
- The docs build was not run; no docstring changed.

This change was prepared with AI assistance (Claude), and I checked the behaviour against WFDB's `wav2mit.c`.
