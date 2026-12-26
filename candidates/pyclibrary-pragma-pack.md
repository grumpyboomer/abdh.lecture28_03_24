Apply #pragma pack to the right structures

## Summary

The packing set by `#pragma pack` can end up on the wrong structure, which gives a wrong memory layout without any error. For example, `B` is read with the default packing here, and `C` too:

```c
#pragma pack(4)
struct A { char a; int b; };
#pragma pack(push, 1)
struct B { char a; int b; };
#pragma pack(pop)
struct C { char a; int b; };
```

There are two causes:

- **Line numbers.** Directives inside a skipped `#if` block and pragmas other than `pack` did not leave an empty line behind, so everything after them moved up and no longer matched the line numbers stored for the pragmas. A few skipped `#define`s are enough. The comparison was also off by one, so a structure on a single line got the packing of the pragma on the next line.
- **push and pop.** `push` stored the new packing instead of the current one. After `pack(4)`, `pack(push, 1)`, `pack(pop)` the packing was the default instead of 4, a plain `pack(push)` reset it, and a `pop` too many raised an `IndexError`. Now `push` saves the current packing, `pop` restores it, and a `pop` without a matching `push` is ignored.

**This changes two assertions of `test_pragmas`.** They expected 16 after `pack(pop, r2)` and the default after the last `pack(pop)`. The Microsoft page can be read that way, but clang gives the default and 4 for this sequence, so I followed it.

## News fragment

- [x] User-visible changes should add a Towncrier fragment under `newsfragments/<issue>.<type>.rst` unless the PR carries the `no-news-required` label.
- [x] Chosen fragment type: `bugfix`
- [ ] If the PR does not require a changelog entry, add the `no-news-required` label instead of creating a fragment.

## Testing

On Windows with Python 3.13:

- Full test suite: 77 passed. The eight new cases fail without the change, except one that already worked. ruff (check and format) and mypy are clean.
- Six random headers with 1094 structures between random `pack` pragmas and skipped blocks, compared with the sizes clang computes (`zig cc`, target x86_64-windows-gnu): no difference. The current code raises an `IndexError` on all six. I had no MSVC compiler to compare with.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
