---
name: first-principles
description: "Break through an apparent tool, API, or library limit by reasoning from first principles instead of settling for a workaround."
---

# First principles

A "can't" is a hypothesis, not a fact. Before accepting a limitation, find the exact layer where it lives, then decide from evidence whether to work within it, go under it, or rebuild that layer.

## 1. State the limitation precisely

Write one falsifiable line: what we want, what blocks it, and who claimed it (docs, an error, an agent's assumption, folklore).

## 2. Research both ends via `research` (`swarm`)

Load `research` (which fans out fresh read-only workers via `swarm`) across three disjoint angles:
- **Primary sources:** actual source code, papers, specs, and release notes at the pinned version.
- **Prior art:** how competing or upstream projects solved it, and what issues ask for.
- **The mechanism:** trace the data path to the exact `file:line` or spec clause where the limit is enforced.

Done when you can point to the exact line where the limit lives, or prove it does not exist.

## 3. Find the seam

Ask in order:
1. Is the limit real, or only in the wrapper or API surface we call?
2. Is there a lower layer we control (decoder loop, raw buffers, protocol, build step) where the goal becomes direct?
3. Would a small purpose-built layer beat the general one? Name what ours omits and its rough size; agents make focused rewrites cheap.

Done when you have 2 to 3 candidate approaches, at least one going under or replacing the blocking layer.

## 4. Plan from evidence and recommend

Synthesize the Stage 2 evidence into a phased plan with a **measurable go/no-go gate** (an eval, benchmark, or test) and a **short spike** that proves or kills the riskiest assumption first.

Report to the owner: the limitation, the `file:line` where it really lives, the recommended approach with evidence, and the gate. Run the spike when it stays in your lane; bring outward or costly changes to the owner first.
