---
name: to-spec
description: "Turn the current conversation into a spec and publish it to Linear after the gate in a mission. Synthesize the discussion; never interview."
disable-model-invocation: true
---

# To spec

Synthesize the settled discussion and codebase understanding into a spec. Never re-interview the owner; grilling already settled the decisions, and asking again reopens them.

## Process

1. **Confirm repo context.** If running standalone (not already oriented by `mission`), launch a fresh read-only subagent to read `docs/agents/issue-tracker.md` and `docs/agents/triage-labels.md`, load `rata`, and verify repo terminology. Match names already in the codebase.
2. **Record testing seams.** Prefer existing seams over new ones and place each seam at the right dependency boundary. Record them in **Testing Decisions**; never ask for a separate seam approval because the scope and spec gate covers them.
3. **Draft the spec** using the template below. Write in neutral current state only: never quote conversation words, name deciders, or carry history.
4. **Gate and publish:**
   - **Inside a mission:** keep the spec as a chat proposal until the scope and spec gate is approved via `decisions`. After approval, load `rata` and publish to Linear with the `Ready For Agent` label. On a Feature, append only the non-colliding operational sections from `skills/mission/mission-template.md` (`Gates`, `Outputs`, `Next step`, optional `References`) to this same issue. On a Fog, publish the spec separately and link it from the map.
   - **Standalone:** the owner's request is the approval.

## Spec template

```markdown
## Problem Statement
<The problem from the owner's perspective.>

## Solution
<The solution from the owner's perspective.>

## User Stories
One story per in-scope actor and outcome:
1. As an <actor>, I want <capability>, so that <benefit>.
Move untestable stories to Out of Scope; tickets are cut directly from these stories.

## Implementation Decisions
Settled technical decisions:
- modules to build or change
- interface, schema, and contract changes
- architectural and interaction decisions
Never include specific file paths or code snippets (they rot fast). One exception: a trimmed prototype snippet capturing a decision sharper than prose (state machine, reducer, schema, type shape), marked as from a prototype.

## Testing Decisions
- external behaviors tests must verify (never internals)
- approved seams and modules under test
- existing test prior art in the codebase

## Out of Scope
Excluded items with reasons, plus every rejected option so it never resurfaces as a ticket.

## Further Notes
Remaining constraints or context an implementer needs.
```

After publishing, load `to-tickets` to cut the ticket graph.
