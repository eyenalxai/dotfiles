---
name: code-review
description: "Review the changes between a fixed point and a head ref along two axes: Standards (repo coding standards) and Spec (originating issue/spec). Runs both axes in parallel fresh subagents and reports them side by side."
---

# Code review

Two-axis review of `<head-ref>` (default `HEAD`, or `origin/<branch>` for wave PRs) against a `<fixed-point>`, run in two parallel fresh-context subagents so neither axis biases the other:

- **Standards:** repo coding standards, `api-design` where interfaces change, and (for code diffs only) the Fowler smell baseline.
- **Spec:** matches the originating issue, ticket, or spec without gaps or scope creep.

Only a verdict from an agent that did not write the code counts, because an author checks what it meant to build.

## Process

### 0. Check the authorizing gate

Read the mission record if one exists. State neutrally whether the authorizing gate is approved or pending (no quotes, no decider names, no history). If pending, label the diff a **proposal**. Review is evidence; only merge approves the PR gate.

### 1. Pin the fixed point and head ref

Use the owner's or stack PR's base branch (`<fixed-point>`) and `<head-ref>` (default `HEAD`). If no fixed point was named, ask.

Confirm `git rev-parse <fixed-point>` succeeds and `git diff <fixed-point>...<head-ref>` is non-empty before spawning subagents (also check untracked files when reviewing `HEAD`). A bad ref or empty diff fails here, not inside two parallel subagents. Capture `git log <fixed-point>..<head-ref> --oneline`.

### 2. Locate spec and standards sources

- **Spec (first match wins):** (1) Linear key in commit messages fetched via `rata`; (2) path argument; (3) matching file under `specs/`; (4) mission record; (5) ticket body and acceptance criteria; (6) ask the owner (if confirmed absent, skip the Spec subagent and report `no spec available`).
- **Standards:** find repo convention files (`CODING_STANDARDS.md`, `CONTRIBUTING.md`, `AGENTS.md`, etc.) plus `api-design` when interfaces change. For **skill or prose diffs**, standards sources are `AGENTS.md`, `emil-writing-skills`, `emil-unslop-writing`, and sibling skills (skip the code smell baseline below).

**Code-diff Fowler smell baseline** (paste into the Standards subagent for code diffs only; repo standards override it, every smell is a labeled judgment call, skip linter/typechecker issues):
- **Mysterious Name** (name hides intent) | **Primitive Obsession** (raw primitive for domain concept) | **Data Clumps** (fields always travel together)
- **Feature Envy** (method reaches into another object's data) | **Message Chains** (`a.b().c().d()`) | **Refused Bequest** (subclass ignores parent)
- **Shotgun Surgery** (one change scatters across files) | **Divergent Change** (one file edits for unrelated reasons) | **Repeated Switches** (recurring type switch)
- **Duplicated Code** | **Speculative Generality** (unasked hooks/abstractions) | **Middle Man** (pass-through wrapper)

### 3. Spawn review subagents in parallel

Launch both subagents together in one turn, each **with a fresh context window**. For a multi-PR wave or stack, launch every PR's Standards and Spec pair together in one parallel batch:

- **Standards subagent:** pass diff command (`git diff <fixed-point>...<head-ref>`), commit list, standards-source paths, and (for code diffs) the smell baseline. Brief: report per `file:line` (a) documented standard breaches (cite file and rule) separately from (b) judgment-call smells. Skip linter/typechecker noise. Neutral language, no history. No findings is a valid result.
- **Spec subagent:** pass diff command, commit list, and spec path/contents. Brief: report (a) missing or partial requirements, (b) unasked scope creep, (c) wrong implementation, citing spec line and diff `file:line`. Neutral language, no history. No findings is a valid result.

### 4. Aggregate and route fixes

Present `## Standards` and `## Spec` side by side verbatim or lightly cleaned. Never merge or cross-rank findings across axes; a change can pass one and fail the other. End with one line: total findings per axis and the worst issue within each axis.

Route structural cleanup findings (dead wrappers, speculative generality, duplicate state) to `simplify` when fixing them. When presenting reviewed PRs, load `pr-brief` (bottom-up for stacks).
