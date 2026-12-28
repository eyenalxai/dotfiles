# Design it twice

Parallel subagent pattern for comparing competing interfaces on a chosen deepening candidate (the first interface is rarely the deepest). Uses the vocabulary and dependency categories in [SKILL.md](SKILL.md).

## Process

### 1. Frame the problem for the owner

Write a concise problem-space brief the owner reads while subagents run:
- Constraints any valid interface must satisfy.
- Dependencies and their category from [SKILL.md](SKILL.md#dependency-categories).
- A rough code sketch grounding the constraints (not a proposal).

### 2. Spawn competing subagents in parallel

Launch 3 (or 4) subagents simultaneously, each **with a fresh context window**. Pass sparse technical pointers (file paths, coupling, dependency category, what sits behind the seam) plus `api-design` and [SKILL.md](SKILL.md). Assign each a distinct constraint:

- **Agent 1:** Minimize the interface (1 to 3 entry points; maximize leverage per entry point).
- **Agent 2:** Maximize flexibility and extension across callers.
- **Agent 3:** Optimize for the 80% caller so the default call is trivial.
- **Agent 4 (when cross-seam I/O applies):** Design around explicit ports and adapters.

Require each subagent to return: interface (types, methods, invariants, ordering, error modes), realistic caller usage, hidden complexity, dependency/adapter strategy, and honest tradeoffs.

### 3. Present and recommend

Present viable designs sequentially in prose (side-by-side tables invite skimming), contrast them by **depth**, **locality**, and **seam placement**, and end with **one concrete recommendation** (or hybrid) and why. Be opinionated: the owner wants a strong read, not an unranked menu.
