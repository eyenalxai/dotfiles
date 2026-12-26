---
name: wayfinder
description: Chart a large, uncertain, multi-session effort as one map issue with child decision tickets, resolving decisions and research until the path to build is clear.
disable-model-invocation: true
---

# Wayfinder

Chart a large, uncertain effort as one **map** issue on the repo's tracker, with child **decision tickets**. Resolve tickets until the destination and path are clear enough for a spec or build flow.

## Scope and purpose

Use wayfinder for grand ideas and multi-session efforts where the destination, architecture, or key decisions need mapping before implementation begins.

Wayfinder is a mapping and decision flow. Its outputs are the map issue, child decision tickets, cited research findings, and resolved decisions. Implementation happens afterward in a build flow (`mission`, `implement`, or `implement-spec`) unless the map's **Notes** explicitly sets an implementation target.

If the path already looks clear after inspecting the request, stop and tell the owner that this fits a direct Feature or Change without a map, so the owner chooses the next flow.

## Working with `research` and other skills

- When paired with `research` (or when unknowns block good questions), load `research` and `swarm` and fan out parallel research subagents across every disjoint angle (codebase reality, pinned dependencies, primary specs, prior art, edge cases) so verified facts ground the map and grilling.
- Load `grilling` and `decisions` for owner calls, `prototype` for runnable questions, and `first-principles` when testing a claimed tool, API, or library limit.

## Tracker and writing rules

- Read the tracker doc's "Wayfinding operations" section first. If a tracker is missing, stop and ask the owner to set one up. Load the `rata` skill with the Skill tool before any Linear operation.
- **Neutral current state.** State settled facts and decisions in neutral, general language reflecting current state only.
- **Refer by title.** Name maps and tickets by title (with the URL inside the markdown link) in every owner-facing line and in `Decisions so far`.
- **Labels.** Label the map issue `Map`. Give each child ticket exactly one type label (`Research`, `Prototype`, `Grilling`, or `Task`) so decision tickets stay distinct from build tickets.
- **Claiming and blocking.** Assign a ticket to yourself before starting it so concurrent sessions stay off it. Wire native tracker blocking edges (use body references only if the tracker lacks native edges). The **frontier** is open, unblocked, unclaimed child tickets in map order.

## Ticket types

Every ticket is **HITL** (resolved live with the owner) or **AFK** (runs alone):

| Label | Mode | How it resolves |
| --- | --- | --- |
| `Grilling` | HITL (default) | Load `grilling` and `decisions` and resolve live with the owner |
| `Research` | AFK | Spawn a parallel subagent loading `research` (which uses `swarm`), mark findings "Do not use as source of truth", push to a throwaway `research/<name>` branch, and link it from the ticket |
| `Prototype` | HITL | Load `prototype`, build a rough throwaway artifact for the owner to react to, and link it as an asset |
| `Task` | AFK or HITL | Prerequisite unblocking a decision (provisioning access, migrating sample data). Execute directly if AFK, or hand the owner a precise checklist if HITL |

## Fog vs. ticket vs. out of scope

```text
Is this work past the stated Destination?
├── Yes -> Out of scope (close any ticket, record one line with reason)
└── No
    ├── Can you phrase the exact question now (even if blocked)?
    │   ├── Yes -> Child ticket (wire blocking edges)
    │   └── No  -> Not yet specified (fog; keep coarse until frontier clears it)
```

## Map and ticket templates

The map is a low-resolution index loaded once per session. Query open child issues for the live ticket list, and record each decision once in its ticket with a one-line gist and link on the map.

```markdown
## Destination

<1-2 lines: what the end of this map produces (spec, locked decision, or target change).>

## Notes

<Domain, skills every session must load, standing preferences.>

## Decisions so far

- [<closed ticket title>](link): <one-line gist>

## Not yet specified

<Coarse fog still in scope, excluding decided, ticketed, or out-of-scope items.>

## Out of scope

<Ruled past the destination, with one-line reason and link if a ticket was closed.>
```

Child ticket body (sized to one session; hold only the question so the ticket stays clean until resolved):

```markdown
## Question

<The exact decision or investigation this ticket resolves.>
```

## Mode 1: chart the map

Invoked with a loose or grand idea. Charting maps the terrain and finishes in one session.

1. **Ground facts first.** When paired with `research` or facing technical unknowns, launch a parallel batch of read-only research subagents via `research` and `swarm` across disjoint tracks so grilling starts from verified facts.
2. **Pin the destination.** Load `grilling` and `decisions` to settle the destination first; it defines scope.
3. **Sweep breadth-first.** Grill across the space to surface open decisions and first steps. If no fog remains, stop and tell the owner this fits a direct Feature or Change without a map.
4. **Create the map** (`Map`) with Destination, Notes, empty Decisions so far, and coarse fog in Not yet specified.
5. **Create tickets, then wire edges.** Create all specifiable child issues first so real IDs exist, then wire blocking edges and cross-references in a second pass (placeholder `#<n>` numbers can auto-link to wrong issues).
6. **Launch all `Research` tickets in parallel.** For every `Research` ticket just created, spawn a `research` subagent in one parallel batch (pushing findings to `research/<name>`, linked from the ticket).
7. **Stop and hand back.** Present the map, initial findings, and ready frontier to the owner.

## Mode 2: work through the map

Invoked with a map URL or number (ticket optional; if omitted, pick the first frontier ticket in map order). Resolve one HITL ticket per session so the decision stays coherent, and fan out all unblocked `Research` tickets in parallel.

1. **Load the map** (index only; fetch specific closed/related ticket bodies on demand).
2. **Claim the ticket** by assigning it before doing any work.
3. **Resolve by label.** Read its type label (`Research`, `Prototype`, `Grilling`, or `Task`) and load any skills named in the map's Notes (default to `grilling` + `decisions` when unsure).
4. **Record resolution.** Post the answer as a neutral resolution comment (link assets directly), close the ticket, and append the one-line gist + link to the map's `Decisions so far`.
5. **Update the map.** Graduate newly clear fog into child tickets (create-then-wire) and remove those items from `Not yet specified`. Close and move to `Out of scope` any ticket now past the destination. Update or close tickets invalidated by the decision.

Expect concurrent edits from other sessions working unblocked frontier tickets.

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before you reply.
