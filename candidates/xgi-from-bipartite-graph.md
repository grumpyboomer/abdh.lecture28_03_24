xgi: from_bipartite_graph() swaps nodes and hyperedges (tested, not submitted, for the user)

**Why no PR was opened:** the maintainer (leotrs) wrote on xgi #747 that AI help with the code is fine if it is disclosed, but that PR descriptions and comments should be written in the contributor's own voice (formal policy pending, issue #749). So the user must understand the change and write the text. These are notes, not a PR text.

- Base: branch `dev` (e218543). PRs must target `dev`. Patch: `xgi-from-bipartite-graph.patch`. No fork was made, nothing was pushed.
- Bug: `from_bipartite_graph()` expects every undirected edge as (node, hyperedge). NetworkX gives (u, v) in the order in which the nodes were added to the graph. If the hyperedges (bipartite=1) were added first, the result has nodes and hyperedges swapped, without an error; if they were added alternately, it is a mixture. `_is_bipartite()` accepts both directions, so it does not notice.
- Example: `G.add_nodes_from(["e1", "e2"], bipartite=1); G.add_nodes_from([1, 2, 3], bipartite=0)` with edges 1-e1, 2-e1, 2-e2, 3-e2 gives hyperedges {1: {e1}, 2: {e1, e2}, 3: {e2}} instead of {e1: {1, 2}, e2: {2, 3}}.
- Second bug, same function: hyperedges without nodes are dropped, so a hypergraph with an empty edge does not survive `to_bipartite_graph()` and back.
- Checks (Windows, Python 3.13): both new tests fail without the change; whole suite 493 passed, 10 skipped; doctests of xgi/convert and xgi/core 40 passed; black and isort clean; 1500 random graphs of each kind (Graph, DiGraph), nodes added in random order, agree with a reference. Notebooks not run.
- Duplicates: no issue or PR on this found on 2026-12-27.
