<!--
Work item issue (mission record). Create or claim only after the first gate.
Exception: on Fog, wayfinder creates the map first and that map becomes the record.
On a Feature spec issue, append only the operational sections below (Gates, Outputs,
Next step, plus optional References) so they never collide with to-spec's Problem
Statement, Implementation Decisions, or Out of Scope.

Rules:
- Neutral current state only: no quotes, no decider names, no history.
- Snapshot at boundaries only (gate, handoff, scope change, error fix).
-->

# <title>

Status: active
Path: direct | spec | fog
Scope: change | bug | trivial | feature | fog
Goal: <one sentence>

## Problem

<Plain statement of the failure or need. Omit when appending to a to-spec Feature issue.>

## Gates

Keep only the gates for this scope (mark any shown excluded gate `not used`, never `skipped`). Status: `pending` | `approved` | `not used`.

| Gate | Method | Document | Status | Date |
| --- | --- | --- | --- | --- |
| <Scope and understanding / Scope and spec / Decisions / Tickets / PR> | <method> | <link> | pending | |

## Decisions

Settled decisions only (grill ledger stays in chat until the gate). Omit when appending to a to-spec Feature issue.

- <decision>. Why: <reason>. Rejected: <alternative, or "none: <reason>">.

## Rejected options

- <option>: <reason>. Do not re-offer.

## References *(optional; use for multi-session work)*

| Reference | Why | Path or URL |
| --- | --- | --- |

Verify via read-only subagent at session resume; mark broken entries `stale: <what changed>`.

## Outputs

- spec: <link or n/a>
- tickets: <links or n/a>
- PRs: <links, bottom-up merge order for stacks>

## Next step

- Action: <skill to load and what it unlocks>
- Gate: <gate and status>
