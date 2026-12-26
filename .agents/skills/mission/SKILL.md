---
name: mission
description: Drive one piece of work from a request to reviewable pull requests. Classifies scope, runs research and grilling with the workflow skills taking priority, enforces owner approval gates, keeps a durable mission document, and delivers reviewed PRs.
argument-hint: "<request> | continue | status | handoff | done"
disable-model-invocation: true
---

# Mission

Drive one piece of work from raw request through research, grilling, design, implementation, and review to reviewable PRs, stacked when layers depend on each other.

Every skill named here is a file to load with the Skill tool before producing its output; summaries here are orientation only. If a skill fails to load, stop and name it. Never simulate its output.

**Workflow skills take priority.** Whenever a workflow skill (`swarm`, `api-design`, `simplify`, `first-principles`, `decisions`, `catch-up`, `pr-brief`, `effect`) overlaps a mission phase, load it and follow its rules.

## Commands

| Command | Action |
| --- | --- |
| `/mission <request>` | Start a mission or attach to the matching active one |
| `/mission continue` | Read the record, verify references, execute or name the next step |
| `/mission status` | Report current state from the record (or conversation before the first gate) using `catch-up` |
| `/mission handoff` | Generate a handoff prompt at the current boundary via `handoff` |
| `/mission done` | Close a mission once all PRs are merged |

## Scope classification

Walk this tree in order. Wayfinder is for uncertainty, not size.

```text
Is something broken?
├── Yes -> Bug
└── No
    ├── Is the destination or a key decision unknown?
    │   ├── Yes -> Fog
    │   └── No
    │       ├── Does the work span more than one session or ticket?
    │       │   ├── Yes -> Feature
    │       │   └── No
    │       │       ├── Is it one obvious edit?
    │       │       │   ├── Yes -> Trivial
    │       │       │   └── No  -> Change
```

| Scope | Entry skills | Path | Gates | Exit |
| --- | --- | --- | --- | --- |
| **Fog** | `wayfinder`, `grilling`, `decisions` | map, decision gates, `to-spec` draft, scope and spec gate, `to-tickets`, build | Decisions, Scope and spec, Tickets, PR | One PR per ticket, stacked by edge |
| **Feature** | `grilling`, `decisions` | grill, `to-spec` draft, scope and spec gate, `to-tickets`, build | Scope and spec, Tickets, PR | One PR per ticket, stacked by edge |
| **Change** | `grilling`, `decisions` | grill, scope and understanding gate, `implement` | Scope and understanding, PR | One PR, or a small stack of dependent layers |
| **Bug** | `diagnosing-bugs`, `grilling`, `decisions` | repro + grill, scope and understanding gate, `implement` | Scope and understanding, PR | One PR, or a small stack of dependent layers |
| **Trivial** | `grilling`, `decisions` (short) | short grill, scope and understanding gate, `implement` | Scope and understanding, PR | One PR |

Use stacked PRs when work has dependent layers (blocking ticket edges, or an enabling refactor followed by a behavior change) so each diff stays small and reviewable. Keep a cohesive single-layer edit as one PR.

Any gate that does not belong to the scope is marked `not used`, never `skipped`. When the owner explicitly chooses one PR for multi-session work, record that choice and stay on the Change path; never silently grow a PR.

Optional detours: `research` (missing facts, runs `swarm`), `first-principles` (claimed tool, API, or library limits), `api-design` (module or API boundary design), `improve-codebase-architecture` (full architecture pass before the grill, writing its full report and index to temp and collapsing its brief into the mission's opening brief so one handback carries the full fact base), `prototype` (question needs runnable code), `simplify` (behavior-preserving deletion and cleanup).

## Start procedure

1. **Orient.** Read `AGENTS.md` and `docs/agents/issue-tracker.md`. Before any Linear operation, load the `rata` skill with the Skill tool. Check Linear for an existing matching issue.
2. **Classify** with the scope tree above. Do **not** create or update a mission record yet. The one exception is a Fog path, where `wayfinder` creates its map before decision gates.
3. **Ground facts before asking.** If facts are missing or the codebase is unfamiliar, load `research` (which uses `swarm`) and fan out parallel subagents across every disjoint unknown before asking questions. Grounding facts in parallel saves rounds and keeps questions accurate.
4. **Grill.** Load `grilling` and `decisions` (plus `diagnosing-bugs` for a Bug, `first-principles` for a claimed limit, `api-design` when designing module or API shape, or `improve-codebase-architecture` for a full architecture pass). When `improve-codebase-architecture` or `research` runs in the same mission, collapse the available architecture brief, research takeaways, and the first gate (or Decision 1) into a single chat brief so one handback carries the full fact base. Even when a spec or issue already exists, run a short grill to confirm the open frontier is empty.
5. **Draft design (Feature / Fog).**
   - On Fog: load `wayfinder` and resolve every decision ticket first; the map is the record.
   - Load `to-spec` and draft the spec in conversation as a proposal. Do not publish it yet.
6. **Present the first gate and stop.** Combine it into the step 4 one-screen brief when an architecture pass or research ran so the owner receives one handback. Use `decisions` conventions: clear pick, concrete scope or spec, and plain Markdown.
   - Change / Bug / Trivial: present the problem, constraints, rule changes, file scope (list for small changes, pattern plus exceptions for large ones), flow (including stack layers when splitting the change), and what implementation unlocks.
   - Feature / Fog: present the scope together with the spec draft (solution, user stories, implementation decisions, testing seams, out of scope).
   - Wait for the owner's words. An understanding that does not exist yet cannot be approved, and cutting tickets from an unapproved spec multiplies unapproved decisions.
7. **Write the record after approval.** Use `./mission-template.md`.
   - One record per mission: the work item issue itself (the bug/change issue, the published spec on a Feature, or the map on a Fog with the published spec linked from it; a Trivial may use its issue or the PR). Never create a separate `Mission:` issue.
   - When claiming an existing issue, append the record sections without overwriting the original report.
8. **Route the build.**
   - Change, Bug, Trivial, or a 1-ticket frontier: load `implement`.
   - Feature or Fog after `to-tickets` and the Tickets gate, with 2+ ready tickets: load `implement-spec` (mission session acts as crew chief, launches the full ready frontier in parallel up to 20 isolated subagent workers stacked by blocking edge, runs `code-review` across all wave PRs in parallel, and reports bottom-up).

## Phase contracts

| Phase | Skill | Produces | Feeds gate |
| --- | --- | --- | --- |
| Classify | `mission` | Scope and flow | Scope and understanding |
| Map | `wayfinder` | Decision map | Decision gates |
| Architecture survey | `improve-codebase-architecture`, `api-design`, `simplify` | Full report, JSON candidate index, and combined one-screen brief | Scope and understanding |
| Research | `research`, `swarm` | Cited findings marked not source of truth | Scope and understanding |
| Limits | `first-principles` | Evidence-backed seam and spike plan | Scope and understanding |
| Grill and gates | `grilling`, `decisions` | Shared understanding, settled decisions | Scope and understanding |
| Prototype | `prototype` | Answer to a runnable question | Scope and understanding |
| Spec | `to-spec`, `api-design` | Spec draft (published after approval) | Scope and spec |
| Tickets | `to-tickets` | Ticket graph with surface ownership and edges | Tickets |
| Build | `implement` (1) or `implement-spec` (2+), `tdd`, `effect` (Effect repos), `simplify` (when warranted) | Code and PRs, one per ticket, stacked by edge | PR |
| Review | `code-review`, `simplify` | Standards and Spec findings | PR |
| PR | `pr` (body), `pr-brief` (walkthrough) | PR body and one-screen brief (bottom-up for stacks) | PR |
| Status | `catch-up` | Short plain-English status summary | Current gate |
| Handoff | `handoff`, `catch-up` | Next-session chat prompt | Current gate |

## Gates and recovery

- **Owner words only.** A decision gate opens only on the owner's clear words in the current conversation. The PR gate opens on merge. Never infer approval from a handoff prompt, mission record, tracker status, or agent summary; the agent writes those records, so they cannot authorize the agent.
- **No quotes, no decider names, no history.** In every artifact (record, issues, comments, specs, tickets, PR bodies, commits, handoffs, reviews), state decisions in neutral, general language and current state only. Quoting or naming who decided turns one message into durable authority; carrying history invites later sessions to re-litigate settled work.
- **Skipped-gate recovery.** If a gate was bypassed, stop building immediately. Remove any unapproved status from the record, downgrade premature artifacts to drafts/proposals, rebuild the fact base, walk open decisions via `decisions`, and wait at the gate. Never ask "should I continue?" and never apologize and keep going.

## Record hygiene and references

- **Snapshot at boundaries only.** Update the record at a gate, at a handoff, on a scope change, or to fix a false record. Never post per-decision comments; the PR carries its own status.
- **Frontier cap.** Default concurrency cap is 20 ready tickets per wave. Launch every ready ticket in the frontier in one parallel batch (up to the cap), stacking dependent tickets on their blocker branch as soon as that branch exposes the interface. Record any owner-chosen cap override in Decisions.
- **References.** Track every load-bearing path or URL (code, vendor source, API docs, research, architecture plans) in the record's References table with reason and phase. Verify each entry at session start and mark broken ones `stale: <what changed>`.
- **Scope changes.** Reclassify cleanly when fog appears, collapses, or grows past one session. Rewrite the record's scope, gates, frontier, and next step to the new current state without narrating the old scope.

## Session boundaries and handoffs

A session is a context boundary, not a phase boundary. Stay in the same session across phases; `implement-spec` workers already isolate parallel ticket contexts. Hand off via `handoff` only when:

- the context is nearly full;
- a side task needs its own context;
- work moves to another directory or harness;
- the owner asks for a fresh session.

At a handoff boundary: update the record (if it exists), deliver the prompt in chat via `handoff` (never in the record), and stop editing.

## Output contract and handback

- **Answer first.** Name the work in plain words. Never open with a status block, progress trail, mission header, or bare tracking key (show keys only if asked; link tracker titles instead).
- **Status replies.** Use `catch-up` for `/mission status` and orientation check-ins.
- **One action line.** When the owner must act, end with one plain sentence: `Next step: <action>`.
- **Missing rationale.** When the why behind a step is missing from the record, spec, ticket, and code, stop and ask instead of inventing one.
- **PR and stack handback.** Load `pr-brief` to present each PR (clickable URL, base branch, size bar, change map, confidence, risk). For stacks, present layers bottom-up in merge order and name the next frontier in plain words. Keep head SHAs in the PR. When asked to merge, use a merge commit; on a stack, retarget the next layer to `main` and rebase any layers above onto the branch beneath them.

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before you reply.
