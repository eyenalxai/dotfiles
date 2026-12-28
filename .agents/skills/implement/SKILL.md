---
name: implement
description: "Implement one approved ticket or change with tdd, code-review, pr, and pr-brief. Canonical single-ticket worker contract."
disable-model-invocation: true
---

# Implement

Build one approved ticket or change and deliver a reviewable PR, or a small stack of dependent layers. Route a frontier of 2+ ready tickets to `implement-spec`.

If passed a ticket reference without prior context, load `rata`, fetch the ticket from Linear, and refer to it by linked title (never bare ID). Ask if ambiguous.

## 1. Check the gate before the first edit

Read the mission record and gate decisions.

```text
Is every authorizing gate approved (plus Fog decision gates if Fog)?
├── No  -> Stop and ask at the gate. Never make "just a small edit" or treat a draft as approval.
└── Yes
    ├── Does the edit stay inside the approved rule changes and file pattern?
    │   ├── No  -> Stop and reopen the gate. Never widen scope silently.
    │   └── Yes -> Proceed.
```

The bar in the approved ticket or gate is the whole bar. Never add unapproved files, skills, scripts, or test harnesses.

## 2. Branch and PR base

```text
Does the work depend on an unmerged branch?
├── Yes
│   ├── One unmerged blocker      -> Branch from the blocker's branch and set it as PR base.
│   └── Multiple unmerged blockers -> Wait until all but one merge, then stack on the last.
└── No
    ├── Agreed layered change     -> Open one stacked PR per layer (bottom on main, each above on the branch beneath).
    └── Cohesive change / ticket  -> One branch and PR targeting main (or mission base commit).
```

Keep every stack base branch until all layers above it merge; deleting a base branch closes stacked PRs on GitHub.

## 3. Build and verify (worker build contract)

`implement-spec` workers execute steps 1 through 3 only, then push and open the PR; the crew chief runs step 4.

- **Tests first at seams:** before changing behavior at an approved code seam, load `tdd`. Skip `tdd` on prose/markdown changes (see `tdd` for seam rules).
- **Domain skills:** load `api-design` when designing or changing module or API interfaces; load `effect` for Effect v4 TypeScript.
- **Checks and cleanup:** run typechecks and targeted tests regularly, and the documented repo check suite once at the end (if none exist, note it in the PR; never invent a harness). Load `simplify` once tests pass only if the diff introduced redundant wrappers, duplicate state, or unnecessary indirection.
- **New decisions:** if implementation uncovers a missing decision, stop and walk it with the owner via `decisions` (or report the blocker to the crew chief if running as a worker).
- **Clean branch before push:** verify `git log --oneline <base>..HEAD` contains only this layer's commits, commit cleanly, push, and open the GitHub PR against its base branch (`Closes <ticket>` on the PR finishing the issue; `Refs <ticket>` on lower layers).

## 4. Review and handback (standalone only)

Skipped by `implement-spec` workers.

1. Commit first, then load `code-review` against each PR's base branch. Fix documented standards breaches and spec gaps (routing structural cleanup findings to `simplify`), re-run checks, and commit fixes on top.
2. Load `pr` to shape each PR body and push.
3. Load `pr-brief` to present each PR in chat (bottom-up for stacks). Wait for the owner to review and merge bottom-up.
