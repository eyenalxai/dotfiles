---
name: implement
description: "Implement one approved ticket or change with tdd, code-review, pr, and pr-brief. Canonical single-ticket worker contract."
disable-model-invocation: true
---

# Implement

Build one approved ticket or change and deliver a reviewable PR, or a small stack when the change separates into dependent layers. A frontier of 2+ ready tickets routes to `implement-spec` so the crew chief owns the graph and stack. This file is also the canonical single-ticket worker contract used by `implement-spec` workers.

If the owner passes a ticket reference, load the `rata` skill with the Skill tool, fetch the ticket from Linear, and refer to it by title in replies (never by bare id). If the reference is ambiguous, ask. Load the `rata` skill before any later Linear operation too.

## 1. Check the gate before the first edit

Read the mission document and gate decisions.

```text
Is every authorizing gate approved (plus Fog decision gates if Fog)?
├── No  -> Stop and ask at the gate. Never make "just a small edit" or treat a draft/proposal as approval.
└── Yes
    ├── Does the edit stay inside the approved rule changes and file pattern?
    │   ├── No  -> Stop and reopen the gate. Never widen scope silently.
    │   └── Yes -> Proceed.
```

Never add an unapproved file, skill, script, or test harness. Unasked work looks like progress while bypassing the owner's decision.

## 2. Branch and PR base

Pick the PR shape from the work's dependencies:

```text
Does the work depend on an unmerged branch?
├── Yes
│   ├── One unmerged blocker -> Branch from the blocker's branch and set it as the PR base so the PR shows only this layer's diff.
│   └── Multiple unmerged blockers -> Wait until all but one merge, then stack on the last (a PR targets one base branch).
└── No
    ├── Layered change agreed at the gate (e.g. enabling refactor, then behavior change) -> Open one stacked PR per layer, bottom layer on main and each layer above on the branch beneath it.
    └── Cohesive change, bug fix, or unblocked ticket -> One branch and PR targeting main (or the mission's base commit).
```

Keep every stack base branch until all layers above it merge, because GitHub closes PRs whose base branch is deleted.

## 3. Build and verify

- **Seams and tests:** load `tdd` via the Skill tool when the work has a code seam, and test only at the seams approved in the spec, ticket, or gate. Prose or markdown changes have no code seam; skip `tdd`, never invent a test harness, and verify against the repo's writing standard instead.
- **Domain and design skills:** load `api-design` when designing or changing module or API interfaces; load `effect` when editing Effect v4 TypeScript code.
- **Cleanup when warranted:** after tests pass, load `simplify` if the change introduced redundant wrappers, duplicate state, or unnecessary indirection. Skip it on small, already-clean edits.
- **Repo commands:** run the build and check commands the repo documents. If none exist, say so in the PR; never invent one.
- **New decisions:** if building reveals a missing decision, stop and walk it with the owner using `decisions` instead of guessing.
- **Review and PR:** once built, load `code-review` against each PR's base branch and fix the findings (routing structural cleanup findings to `simplify`), then load `pr` to shape each PR body. Push each branch and open its GitHub PR against its base branch (use `Closes <ticket>` on the PR that finishes the issue, and `Refs <ticket>` on lower layers of a layered change).

## 4. Handback

Load `pr-brief` to present each PR in chat (clickable URL, base branch, size bar, Mermaid change map, confidence, and risk). For stacks, present layers bottom-up in merge order. Put the verdict first in plain words (no status block, no bare tracking keys). Keep head SHAs in the PR; the owner reviews and merges (bottom-up for stacks).

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before you reply.
