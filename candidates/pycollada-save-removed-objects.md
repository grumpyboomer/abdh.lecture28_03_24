Remove deleted objects completely when saving

Objects deleted from a document can come back after saving. With the standard library's ElementTree (lxml is optional), deleting neighbours leaves every second one in the file:

```python
del mesh.geometries[0:3]      # geometry0 to geometry3 were loaded
del mesh.scene.nodes[0:3]
mesh.write("out.dae")
# out.dae contains geometry1 and geometry3, node1 and node3
```

`Collada.save()`, `Scene.save()` and `GeometryNode.save()` remove children from an XML element while iterating over it, which skips the next child. They now iterate over a copy.

`Collada.save()` also handled only the first library of each type, while loading reads all of them (a document may have several `<library_geometries>`, for example):

- Objects deleted from a second library stayed in the file, with both backends.
- With ElementTree, objects of a second library were written to both libraries, so each load and save added another copy.
- With lxml, the second library was left empty, which the schema does not allow.

All objects of one type are in one list, so they are now saved to the first library, and the other libraries of that type are removed. Attributes and `<asset>` or `<extra>` elements of those other libraries are therefore not kept; for the first library `<asset>` and `<extra>` were already dropped.

The full suite passes with both backends (325 tests and 35 subtests, Python 3.13 on Windows), and the required flake8 check passes. Of the 8 new cases, 4 fail on `754c556` with lxml and 7 without it.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
