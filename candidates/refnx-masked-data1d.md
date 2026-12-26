BUG: respect the mask when copying or synthesising a Data1D

Two problems with masked datasets:

- `Data1D(data)` copies `data._mask`, but `__init__` then resets it to `None`, so masked points come back in the copy.
- `Data1D.synthesise` adds noise to all points of `_y`, but combines the result with the *masked* `x` and `y_err`. The new dataset has the right number of points, but its y-values are taken from the start of the full dataset instead of from the unmasked points.

```python
x = np.linspace(1, 10, 10)
data = Data1D((x, 100 * x, np.full(10, 1e-3)), mask=x > 5)
data.synthesise().x      # 6, 7, 8, 9, 10
data.synthesise().y      # about 100, 200, 300, 400, 500; should be 600 ... 1000
len(Data1D(data))        # 10, should be 5
```

`synthesise` gives the same result as before for datasets without a mask. The two new tests fail without the fix.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
