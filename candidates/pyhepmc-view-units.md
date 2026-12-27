Use the units of the event in to_dot and accept events without energy

`pyhepmc.view.to_dot()` (also used by `savefig()` and the notebook view) has three problems:

- **Wrong units in the tooltips.** Momenta and masses are always labelled `GeV` and vertex positions `mm`, whatever the units of the event. An electron of 5 GeV in an event stored in MeV and cm shows `FourVector(0, 0, 5e+03, 5e+03) GeV`, and its vertex `FourVector(1, 2, 3, 4) mm`. The edge labels were already converted correctly.
- **An event without particles raises** `ValueError: max() iterable argument is empty`, so displaying `GenEvent()` in a notebook ends in a traceback.
- **An event whose particles all have zero energy raises** `ZeroDivisionError`.

The tooltips now name the units of the event and keep the values as they are stored. Empty events give an empty graph, and without a positive energy the lines get the minimum width. The output for events in GeV and mm does not change.

**Tests:** four unit combinations, an empty event and a zero-energy event; 5 of these 6 cases fail without the change (GeV with mm passes, as expected).

I have no C++ compiler here, so I ran the Python files of `main` on the compiled core of the 2.16.1 wheel (Windows, Python 3.13, without `dot`): 110 passed, 8 skipped, 7 failed. The same 7 tests fail without this change; they are in `test_from_hepevt.py` and `test_io.py` and cover the parent ranges and the LHE reading, which need the newer C++ code. `ruff check` and `ruff format` are clean; mypy could not be run here.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
