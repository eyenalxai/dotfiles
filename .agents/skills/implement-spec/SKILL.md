---
name: implement-spec
description: "Crew chief for a frontier of two or more tickets: isolated workers following implement, stacked per-ticket PRs, parallel code-review, and bottom-up pr-brief handback."
disable-model-invocation: true
---

# Implement spec

Run a frontier of 2+ ready tickets as **crew chief**: claim ready tickets, spawn one isolated worker per ticket, run independent wave-wide review, and present the stack bottom-up for merge. Route a 1-ticket frontier to `implement`.

Delegate all hands-on work, including debugging, to fresh-context subagents communicating via sparse **context pointers** (ticket, spec section, shared notes, base branch) so the crew chief context stays light. Never hand off for a phase change. If the harness cannot isolate checkouts, run tickets sequentially in one checkout and say so.

## Gate check

Read the mission record first. Both the **scope and spec gate** and the **tickets gate** must be approved (plus Fog decision gates). If pending, stop and ask.

## Steps

1. **Load the graph.** Read the spec, tickets, mission record, and concurrency cap (default 20 unless Decisions overrides it). Load `rata` for Linear operations.
2. **Optional shared exploration.** If several tickets touch unfamiliar areas, launch parallel fresh read-only subagents to write shared notes to `$TMPDIR` / `/tmp/opencode` so workers do not repeat the same search.
3. **Claim the frontier.** Assign every ready ticket in Linear before spawning workers so concurrent sessions stay off them. Release the claim if a worker fails before opening a PR.
4. **Launch the full ready frontier in parallel** (up to cap), one isolated worker subagent **with a fresh context window** per ticket in its own worktree. Each worker follows the `implement` **worker build contract** (steps 1 to 3, including branch-base rules, `tdd`, checks, and opening one PR with `Closes <ticket>`). Dependent tickets with one unmerged blocker may start once that blocker's branch exposes the needed interface.
5. **Review every wave PR in parallel.** Only a verdict from an agent that did not write the code counts, because an author checks what it meant to build. Load `code-review` against each layer's base branch and `origin/<branch>` head ref, launching fresh Standards and Spec review subagents across every open PR in one parallel batch. Dispatch fresh fix workers for findings (using `simplify` for structural cleanup) and shape each PR body with `pr`.
6. **Report bottom-up and clean up.** Load `pr-brief` (passing each PR's `origin/<branch>` ref) to present every PR in bottom-up merge order and name the next frontier in plain words. Remove worker worktrees once branches are pushed and briefed, keeping all branches until merged. Wait for the owner to merge bottom-up.

## After a merge

When a bottom PR merges (using a merge commit), retarget the next layer's PR to `main`, fetch `origin`, rebase that branch onto `origin/main`, and rebase each layer above onto the updated branch beneath it so every open PR shows only its own diff. Start newly unblocked tickets up to the cap.

Once every ticket is merged, close the parent spec issue with a neutral comment linking the merged PRs.
