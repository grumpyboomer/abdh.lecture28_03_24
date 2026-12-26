Return only the specified branch if several namespaces were loaded

If an annotation reader is created with two or all three `namespaces`, `get_id2gos()` ignores the namespace it is asked for and returns every loaded annotation, without a warning:

```python
obj = GafReader("test.gaf", namespaces={"BP", "MF"})
obj.get_id2gos("BP")   # BP and MF annotations
obj.get_id2gos("MF")   # the same dict
```

So gene sets meant for one branch contain GO terms of the others, for example when they are passed to `GOEnrichmentStudy` or `TermCounts`. It works if no `namespaces` are given (all are loaded) or only one. `get_ns2assc()` is not affected, so `find_enrichment --ns BP,MF` is not either.

`_get_1ns_assn()` handled "nothing specified" and "one namespace", and returned all associations for everything else. It now selects the specified branch. A branch that was not loaded gives an empty dict and a warning. Other values, such as `'all'`, still return all loaded annotations.

**Tests:** the new `tests/test_anno_several_namespaces.py` reads small GAF and gene2go files and needs no download. 5 of its 7 cases fail without the change; the other two load all branches with `namespaces=None`, which already worked. I added it to `CI_TESTS` and a line to the changelog. The tests in `CI_TESTS`, plus three more about annotations, gave 221 passed and 9 skipped on Windows, Python 3.13. I left out the three files that download NCBI's gene2go (`test_i96_goea_ncbi.py`, `test_ncbi_entrez_annotations.py`, `test_rpt_gene2go_evidencecodes.py`).

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
