---
name: implement-spec
description: "Crew chief for a frontier of two or more tickets: isolated workers following implement, stacked per-ticket PRs, code-review, and bottom-up pr-brief handback."
disable-model-invocation: true
---

# Implement spec

Run a frontier of 2+ ready tickets as **crew chief**: claim ready tickets, spawn one isolated worker subagent per ticket, review each PR, and report the stack bottom-up for the owner to merge. A 1-ticket frontier routes to `implement`.

The mission session loads this skill and acts as crew chief. Before any Linear operation, load the `rata` skill with the Skill tool. Never hand off for a phase change; workers already isolate ticket contexts. If the harness cannot isolate checkouts, run tickets sequentially in one checkout and say so; parallel edits in one directory conflict.

## Gate check

Read the mission document first. Both the **scope and spec gate** and the **tickets gate** must be approved (plus **decision gates** on a Fog path). If any gate is pending, stop and ask. Building a graph on an unapproved decision multiplies the mistake across every ticket.

## Steps

1. **Load the graph.** Read the spec, tickets, mission record, and concurrency cap (default 20 unless Decisions overrides it). Each ticket delivers one PR, branched from `main` when independent or stacked on its blocker's branch when dependent.
2. **Optional shared exploration.** If several tickets touch unfamiliar areas, launch parallel exploration subagents to write shared notes outside the repo (e.g., OS temp dir). One shared pass is faster than repeating the same search in every worker.
3. **Claim the frontier.** Assign every ready ticket to yourself in Linear before spawning workers so another session stays off them. Release the claim if a worker fails before opening a PR.
4. **Prepare branch bases** using the rule in `implement`:
   - No blockers: branch from `main` (or the mission's named base commit).
   - One unmerged blocker: branch from the blocker's branch once that branch exposes the needed interface so dependent layers run in parallel.
   - Multiple blockers: wait until all but one merge, then branch from the last.
5. **Launch the full frontier in parallel** (up to 20 workers per wave), one isolated worker subagent per ready ticket in its own worktree/checkout. Launch the whole ready batch together in one turn so independent tickets progress concurrently. Give sparse pointers only (its ticket, the relevant spec section, shared notes, base branch). Each worker follows the `implement` build contract:
   - confirm its checkout is based on its target base branch;
   - load `tdd` when the ticket has a code seam (plus `api-design`/`effect` where relevant, and `simplify` if cleanup is warranted);
   - commit to its layer, rebase onto its base branch, and open one GitHub PR against that base with `Closes <ticket>` (or report the branch and blocker if it cannot open a PR).
6. **Review every wave PR in parallel.** Load `code-review` against each layer's base branch with the ticket as spec source. Launch Standards and Spec review subagents concurrently across every open PR in the wave, using fresh review subagents independent from the implementing workers. Fix findings (using `simplify` for structural cleanup) and shape each PR body with `pr`.
7. **Clean up worktrees.** Remove worker worktrees once branches are pushed and PRs are open, but **keep all branches** until merged (deleting a base branch closes stacked PRs above it).
8. **Report bottom-up and stop.** Load `pr-brief` to present each PR in merge order (clickable URL, base branch, size bar, change map, confidence, risk). Name the next frontier in plain words (keep head SHAs in the PR). Wait for the owner to merge bottom-up.

## After a merge

When a stack's bottom PR merges, retarget the next layer's PR to `main`, fetch `origin`, and rebase that branch onto `origin/main`. Then rebase each layer above onto the updated branch beneath it so every open PR shows only its own diff. If the merge unblocks new tickets, start them up to the cap (stay in this session if context holds; otherwise hand off). If asked to merge, use a merge commit.

Once every ticket is merged, close the parent spec issue with a neutral comment linking the merged PRs (ticket PRs close tickets, not the spec).

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before you reply.
