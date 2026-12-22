# Claude Code task · Open source contributions

Work through this assignment now. Use the available GitHub, terminal and web tools. Keep a private progress file so you can resume after interruptions. I will review and submit the PRs myself.

## Load the evidence

Find Contribution-Guide.md and Open-Source-Contributions.zip next to this file. If the GitHub interface hides binary files, use an authenticated checkout of the supplied branch or download the archive with gh api using the raw media type and the exact ref. Verify the ZIP SHA-256 against aa9de26eb130186c68f25ece6f3df5b451e0d9f1a91580b06c9aa350295c8ece. Inspect paths before extracting in a fresh directory. If I supplied an extracted copy, work from START-HERE.md and folders 00 through 19. Review prepare.py before use. Read each patch, info.json, PR draft and test log. Prior tests used reconstructed checkouts with limited coverage.

## Produce reviewable fixes

1. Verify the GitHub identity is grumpyboomer before any remote writes. Check the current default branches, contribution rules, AI policies, templates, open and closed PRs, related issues and recent commits for niklasf/python-chess, lichess-org/berserk and f1tenth/f1tenth_gym. Record URLs. Skip duplicates, unsupported behavior changes and work that conflicts with project rules.
2. Start with 01 (Crazyhouse pocket history), 06 (timezone offsets across midnight) and 13 (LiDAR origin at two headings). Then assess every remaining ID. For each, explain the user impact and verify expected behavior against the project's own documentation or tests.
3. Use a clean checkout per independent change. Compare upstream with the recorded revision. Apply the regression test alone and verify it fails for the expected reason. Then apply or adapt the implementation, rerun the test and run relevant surrounding tests, lint and type checks. Run full suites where feasible. Record commands, versions, commit hashes, failures and skips. Never label a missing dependency as a reproduced bug. If upstream moved, recheck the bug and port the minimal fix only if still needed.
4. Review diffs for compatibility, unnecessary changes and missing edge cases. Combine changes when they fix the same underlying issue. Commit validated fixes on separate topic branches locally. Where authorized, use my own forks for the reviewed branches. Never overwrite existing work or push to upstream. Keep private notes, logs and handoff files out of project branches.
5. Find additional unclaimed, maintainer-welcomed issues in these projects. Implement and test as many substantive fixes as you can verify. Avoid artificial splits and bulk submissions. Respect maintainers' preferences about discussing a change first.

## Return the work

Give me a table covering all 20 IDs and new candidates with a decision, evidence, test result, branch or patch location and next action. For each ready fix include the exact diff, a short explanation I can verify, a project-specific PR title and body, accurate AI disclosure and a compare link or individual submission command. Rank the strongest first. If a tool is unavailable, continue independent work and identify exactly what remains blocked. Do not open PRs, contact maintainers, sign agreements or merge changes on my behalf.
