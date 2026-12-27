Fix MCF files of mixtures and their 1-4 scaling factors

### PR Summary:

`write_mcf` works on a subtopology for each species, and two things went wrong there.

**The 1-4 scaling factors were lost.** They were read from the subtopology, which always has the defaults, so every MCF file got `0 0 0.5 1` for both LJ and charges. A topology with factors of 0.0 and 0.8333 was written with 0.5 and 0.5, without any warning. They now come from the full topology, using the factors of the molecule if it has its own.

**Topologies with more than one species could not be written correctly** (`test_top_with_mixture` was empty):

| call | before | now |
|---|---|---|
| `write_mcf(top, ["a.mcf", "b.mcf"])` | second species written to `a_1.mcf` | `a.mcf`, `b.mcf` |
| `write_mcf(top, "mix.mcf")` | `ValueError`, the length of the string was compared with the number of species | `mix_0.mcf`, `mix_1.mcf`, as documented |
| `top.save("mix.mcf")` | `TypeError`, a `Path` has no `len()` | `mix_0.mcf`, `mix_1.mcf` |

The writer also looked only for molecule number 0 of each species. Topologies whose molecules are numbered through (as read from a GRO file), and rigid molecules, ended in `ValueError: not enough values to unpack`. It now takes the first molecule of each species. For this, `create_subtop` also accepts a `Molecule` label.

**Validation**

- 5 of the 6 new test cases fail without the change. The sixth checks that a wrong number of filenames still raises.
- Full suite on Windows, Python 3.13: 935 passed, 17 failed, 5 skipped, and `test_hoomd.py` and `test_networkx.py` could not be imported (hoomd and ipywidgets are not installed). The same 17 fail without the change.
- ruff check and ruff format are clean. The files were not run through Cassandra itself.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

### PR Checklist
------------
 - [x] Includes appropriate unit test(s)
 - [x] Appropriate docstring(s) are added/updated
 - [x] Code is (approximately) PEP8 compliant
 - [ ] Issue(s) raised/addressed?
