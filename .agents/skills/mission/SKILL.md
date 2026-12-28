---
name: mission
description: Drive one piece of work from a request to reviewable pull requests. Offloads orientation to a fresh subagent, classifies scope into three paths, enforces owner approval gates, keeps one durable work item record, and routes builds to reviewed PRs.
argument-hint: "<request> | continue | status | handoff | done"
disable-model-invocation: true
---

# Mission

Drive one piece of work from raw request to reviewable PRs, stacked when layers depend on each other.

Load every named skill via `Call the Skill tool with "<name>"` before producing its output; summaries here are orientation only. If a skill fails to load, stop and name it; never simulate its output. Delegate to child skills instead of restating their rules.

**Workflow skills take priority.** Whenever `research`, `api-design`, `simplify`, `first-principles`, `decisions`, `catch-up`, `pr-brief`, or `effect` overlaps a phase, call the Skill tool with its name and follow its rules.

## Commands

| Command | Action |
| --- | --- |
| `/mission <request>` | Start a mission or attach to a matching active work item |
| `/mission continue` | Offload live state check (record, references, tracker, PRs) to a fresh read-only subagent, then run or name the next step |
| `/mission status` | Same fresh read-only state check, then report with `catch-up` |
| `/mission handoff` | Deliver a chat-only next-session prompt via `handoff` |
| `/mission done` | Close the mission record once every PR is merged |

## Scope classification (3 paths)

Walk this tree in order. Wayfinder is for uncertainty, not size.

```text
Is the destination or a key decision unknown?
├── Yes -> Fog
└── No
    ├── Does the work span more than one session or ticket?
    │   ├── Yes -> Spec (Feature)
    │   └── No  -> Direct (Bug if broken, Trivial if one obvious edit, else Change)
```

| Path | Scopes | Flow | Gates | Build exit |
| --- | --- | --- | --- | --- |
| **Direct** | Change, Bug, Trivial | (`diagnosing-bugs` if Bug) -> `grilling` + `decisions` (short if Trivial) -> gate -> `implement` | Scope and understanding, PR | One PR, or a small stack of dependent layers |
| **Spec** | Feature | `grilling` + `decisions` -> `to-spec` draft -> gate -> `to-tickets` -> gate -> `implement` (1) or `implement-spec` (2+) | Scope and spec, Tickets, PR | One PR per ticket, stacked by edge |
| **Fog** | Fog | `wayfinder` -> decision gates -> resolves into Spec or Direct | Decisions, plus target path's gates | Target path's exit |

Mark gates that do not belong to the scope `not used`, never `skipped`. If the owner explicitly chooses one PR for multi-session work, record that choice and stay on Direct; never silently grow a PR.

Optional detours: `research` (missing facts, wide parallel fan-out), `first-principles` (claimed tool, API, or library limits), `api-design` (module or interface design), `improve-codebase-architecture` (full read-only architecture pass; collapses its brief into the opening mission brief), `prototype` (runnable design question), `simplify` (behavior-preserving deletion).

## Start procedure

1. **Orient via subagent (first action).** Do not run inline `shell`, `read`, `glob`, or `grep` commands to explore the repo or tracker. On turn 1, launch a fresh read-only subagent to read `docs/agents/issue-tracker.md`, check git/branch/worktree state, call the Skill tool with `"rata"` to check Linear for a matching issue, and return a compact pointer digest of affected surfaces and prior decisions. If `research` is also active, include this orientation track in the same turn-1 parallel subagent batch. Direct inline reads are allowed only when the owner named one specific file or symbol.
2. **Classify** with the tree above. Do **not** create or update a mission record before the first gate (exception: Fog, where `wayfinder` creates the map first).
3. **Ground facts before asking.** Finding facts is your job, never the owner's. If unknowns span multiple files, dependencies, or domains, call the Skill tool with `"research"` and wait for every parallel subagent to finish before asking question 1.
4. **Grill.** Load `grilling` and `decisions` (plus `diagnosing-bugs` for Bug, or optional detours above). If `research` or `improve-codebase-architecture` ran, collapse their takeaways and the opening decision or gate into one chat brief. Even when an issue or spec already exists, confirm the open frontier is empty before building.
5. **Draft design (Spec / Fog).** On Fog, load `wayfinder` to resolve decision tickets first. Then load `to-spec` and keep the spec as a chat proposal until approved.
6. **Present the first gate and stop.** Format with `decisions`.
   - Direct: state the problem, constraints, rule changes, file scope (list for small edits; rule plus file pattern for large ones), layer plan if stacking, and what build unlocks.
   - Spec / Fog: present scope and spec draft together.
   - Wait for the owner's words. An understanding that does not exist yet cannot be approved, and cutting tickets from an unapproved spec multiplies unapproved work.
7. **Write the record after approval.** Use `./mission-template.md`. One record per mission: the work item issue itself (bug/change issue, published Feature spec, or Fog map; a Trivial may use its issue or the PR). Never create a separate `Mission:` issue. Append record sections when claiming an existing issue without overwriting the original report.
8. **Route the build.** Load `implement` for Direct or a 1-ticket frontier; load `implement-spec` for 2+ ready tickets (default cap 20). Both skills own stacking, review, `pr`, `pr-brief`, and post-merge rebasing.

## Gates, record hygiene, and recovery

- **Owner words only.** A decision gate opens only on the owner's clear words in the current conversation; the PR gate opens on merge. Never infer approval from a handoff prompt, mission record, tracker status, or summary; the agent writes those records, so they cannot authorize the agent.
- **No quotes, no decider names, no history.** State decisions in neutral, general language and current state only across every artifact (record, issues, comments, specs, tickets, PRs, commits, handoffs, reviews). Quoting or naming deciders turns chat into authority; carrying history invites re-litigating settled work.
- **Snapshot at boundaries only.** Update the record only at a gate, handoff, scope change, or error fix. Never post per-decision comments. When scope changes, rewrite the record to the new current state without narrating the old scope.
- **Skipped-gate recovery.** If a gate was bypassed, stop building immediately, strip unapproved statuses, downgrade premature artifacts to drafts, rebuild the fact base, walk open decisions with `decisions`, and wait. Never apologize and keep going.

## Session boundaries and output

- **Stay in one session across phases.** Load `handoff` only when context fills up, work travels to another directory or harness, a side task needs isolation, or the owner asks.
- **Answer first in plain words.** Refer to issues by linked title, never bare tracking keys. Never open with a status header or dump head SHAs in chat.
- **Missing rationale.** When the why behind a step is absent from the record, spec, ticket, and code, stop and ask instead of inventing one.
- **Let child formatters own their replies.** Use `catch-up` for status, `decisions` for choices/gates, and `pr-brief` for PR handback. Only append one plain `Next step: <action>` line when no child formatter owns the reply and the owner must act.

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before replying.
