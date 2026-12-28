---
name: wayfinder
description: Chart a large, uncertain, multi-session effort as one map index with child decision tickets, resolving research and decisions until the path to build is clear.
disable-model-invocation: true
---

# Wayfinder

Chart foggy, multi-session work as one **map** issue with child **decision tickets**. Resolve tickets until the destination and path are clear enough for a build flow (`mission`, `implement`, or `implement-spec`).

The pull to just do the work is the signal you reached the edge of the map: produce decisions, not deliverables, unless the map's **Notes** explicitly sets an implementation target.

## Tracker, orientation, and rules

- **Orient via subagent.** On startup or resume, launch a fresh read-only subagent to read the tracker doc's "Wayfinding operations" section, load `rata`, load the map index (never dumping all closed child bodies upfront), and query open child issues. If a tracker is missing, stop and ask the owner to set one up.
- **Ground facts in parallel.** When paired with `research` or facing unknowns, load `research` (which uses `swarm`) and wait for parallel read-only workers before asking questions. Load `grilling` + `decisions` for owner calls, `prototype` for runnable questions, and `first-principles` for claimed limits.
- **Neutral current state.** State settled facts and decisions in neutral language reflecting current state only; never quote conversation words, name deciders, or carry history.
- **Refer by title.** Name maps and tickets by linked title (`[Title](url)`), never bare ID walls.
- **Labels and frontier.** Label the map `Map`; give each child ticket one type label (`Research`, `Prototype`, `Grilling`, or `Task`). Claim tickets before starting so concurrent sessions stay off them, and wire native blocking edges. The **frontier** is open, unblocked, unclaimed child tickets in map order.

## Ticket types

| Label | Mode | How it resolves |
| --- | --- | --- |
| `Grilling` | HITL (default) | Load `grilling` + `decisions` and resolve live; the agent never stands in for the owner's side |
| `Research` | AFK | Run in parallel via `research` (`swarm`), marked "Do not use as source of truth"; post findings on the ticket (push to a throwaway `research/<name>` branch only when too large for a comment). **Always blocks a `Grilling` ticket** so raw findings never silently drive decisions |
| `Prototype` | HITL | Load `prototype`, build a rough throwaway artifact, link it, and record the owner's verdict |
| `Task` | AFK or HITL | Prerequisite unblocking a decision (access, sample data). Run if AFK; hand a crisp checklist if HITL |

## Fog vs. ticket vs. out of scope

**Fog or ticket?** The test is whether you can state the exact question now, not whether you can answer it now.

```text
Is this work past the stated Destination?
├── Yes -> Out of scope (close any ticket, record one line with reason)
└── No
    ├── Can you phrase the exact question now (even if blocked)?
    │   ├── Yes -> Child ticket (wire blocking edges)
    │   └── No  -> Not yet specified (coarse fog; keep until frontier clears it)
```

## Map and ticket templates

**The map is an index, not a store.** Each decision lives once in its ticket; the map holds only a one-line gist and link. The map is not done until `Not yet specified` is empty.

```markdown
## Destination
<1 to 2 lines: what finishing this map produces (spec, locked decision, or target change).>

## Notes
<Domain, skills every session must load, standing preferences.>

## Decisions so far
- [<closed ticket title>](link): <one-line gist>

## Not yet specified
<Coarse fog still in scope, excluding decided, ticketed, or out-of-scope items.>

## Out of scope
<Ruled past Destination, with one-line reason and link if a ticket was closed.>
```

Child ticket body (sized to one session):

```markdown
## Question
<The exact decision or investigation this ticket resolves.>
```

## Mode 1: chart the map

Charting is one session's work; it hand-resolves nothing.

1. **Ground facts first** via `research` (`swarm`) across disjoint tracks when unknowns block good questions.
2. **Pin Destination and sweep breadth-first** with `grilling` + `decisions`. If no fog remains, stop and tell the owner this fits a direct `mission` (Spec or Direct) without a map.
3. **Create the map (`Map`)**, then **create all child tickets first** and **wire blocking edges in a second pass** (placeholder `#<n>` numbers auto-link to wrong issues).
4. **Fan out every unblocked `Research` ticket** in one parallel batch via `research`.
5. **Stop and hand back** the map, initial findings, and ready frontier.

## Mode 2: work through the map

Invoked with a map URL or number (ticket optional; default to the first frontier ticket). Resolve **one HITL ticket per session** so the call stays coherent, and fan out all unblocked `Research` tickets in parallel.

1. **Orient via subagent** (load map index + open child tickets; fetch specific closed bodies only on demand).
2. **Claim the ticket** before doing work, and resolve by its type label (loading skills named in `Notes`).
3. **Record resolution:** post a neutral resolution comment with asset links, close the ticket, and append a one-line gist + link to `Decisions so far`.
4. **Update the map:** graduate newly clear fog into child tickets (create-then-wire), clear those items from `Not yet specified`, and close or move invalidated/out-of-scope tickets. Expect concurrent edits on unblocked frontier tickets.

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before replying.
