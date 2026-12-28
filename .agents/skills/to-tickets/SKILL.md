---
name: to-tickets
description: Break a plan, spec, or the current conversation into tracer-bullet tickets, each declaring its blocking edges, and publish them to Linear.
disable-model-invocation: true
---

# To tickets

Cut an approved spec into tracer-bullet vertical slices, each declaring the surface it owns and its blocking edges, then publish them to Linear.

## Gate check

- **Inside a mission:** runs only on Spec (Feature) or Fog, **after** the scope and spec gate is approved (plus Fog decision gates). If pending, stop and ask; cutting tickets from an unapproved spec multiplies unapproved work. Direct scopes never use `to-tickets`.
- **Standalone:** the owner's request is approval; the published spec is the source.

## Process

### 1. Gather context and surfaces

If running standalone (not already oriented by `mission`), launch a fresh read-only subagent to read `docs/agents/issue-tracker.md` and `docs/agents/triage-labels.md`, fetch the spec via `rata`, and map affected modules, routes, schemas, commands, and prefactoring seams. Match codebase terminology.

### 2. Cut the slices

- **Vertical, never horizontal.** Each slice cuts a thin, working, verifiable path across all layers (schema, logic, API/UI, tests).
- **One fresh context window.** Size each ticket so one worker builds, tests, and verifies it cleanly.
- **Disjoint surface ownership.** Name the module, route, schema, or command each ticket owns. If two ready tickets edit the same surface, add a blocking edge so parallel workers never collide.
- **Prefactor first.** Put enabling refactors in an earlier blocking ticket so behavior changes stay legible.
- **Honest blocking edges.** Add an edge only when a ticket genuinely needs another's interface or surface.

**Wide-refactor exception:** when one mechanical change breaks too many call sites for vertical slices to stay green, use **expand, migrate, contract**: (1) **Expand** (add new beside old, keep CI green), (2) **Migrate** (caller batches by blast radius, blocked by Expand), (3) **Contract** (delete old once zero callers remain, blocked by every Migrate batch). If batches cannot stay green individually, share one integration branch blocking a final integrate-and-verify ticket.

### 3. Present the graph (Tickets gate)

Show a numbered list with **Title**, **Surface owned**, **Blocked by**, and **Delivers** (end-to-end verifiable behavior). Present the gate via `decisions` to confirm granularity, surface splits, and blocking edges. Once approved, record the approval neutrally in the mission record's Tickets gate (no quotes, no decider names, no history).

### 4. Publish

Load `rata` and publish in dependency order (blockers first) so real IDs exist before wiring edges. Never modify or close the parent spec. Create each ticket as a child of the spec labeled `Ready For Agent` with native blocking edges (use a body `## Blocked by` section only if a tracker lacks native edges).

Never include specific file paths or code snippets (except a trimmed prototype snippet capturing a decision sharper than prose, marked as from a prototype).

```markdown
## Parent
<Link to parent spec issue; omit if standalone.>

## What to build
<End-to-end behavior from the owner's perspective.>

## Surface owned
<Module, route, schema, or command.>

## Acceptance criteria
- [ ] Criterion 1
- [ ] Criterion 2
```
