Keep contact ids, shanks and annotations in Probe.to_3d and to_2d

`Probe.to_3d()` and `Probe.to_2d()` copy only the geometry and the wiring. The contacts get new ids, all shanks become one, and the annotations are lost, without a warning:

```python
from probeinterface.generator import generate_multi_shank

probe = generate_multi_shank(num_shank=2, num_columns=1, num_contact_per_column=3)
probe.set_contact_ids(["c0", "c1", "c2", "c3", "c4", "c5"])
probe_3d = probe.to_3d()
probe_3d.contact_ids        # ['0' '1' '2' '3' '4' '5']
len(probe_3d.get_shanks())  # 1
```

`to_2d()` also resets the orientation of rotated contacts, so `probe.to_3d(axes="xz").to_2d(axes="xz")` does not give the same probe back.

This is what #421 reported for `Probe.copy()`. As in #428, both methods now go through `to_dict` / `from_dict` and replace only the geometry, so contact ids, shank ids, contact sides, annotations and contact annotations are kept.

- `device_channel_indices` are still kept, as before. The docstrings said they are not copied, although the code copies them; I corrected the docstrings.
- `to_2d()` keeps the orientation of the contacts if they lie in the chosen plane. Otherwise it resets it, as it always did.

Tests, on Windows with Python 3.13: 224 passed, 1 skipped, 1 failed. The failure is `test_list_probes`, because GitHub's API limit for anonymous requests was used up here. The three cases of `test_to_3d_and_to_2d_preserve_identity` fail without the change; the other new test records the unchanged behaviour outside the plane. black 26.12.0 and codespell are clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
