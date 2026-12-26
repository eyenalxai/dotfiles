---
name: research
description: Investigate a question against pinned source code and primary docs using wide parallel subagents via the swarm pipeline, and capture cited findings marked not source of truth.
---

# Research

Investigate a question against primary sources and capture cited findings. Every findings file written by this skill is exploratory and carries a visible "do not use as source of truth" warning.

## Execution with `swarm`

Default to wide parallel subagent fan-out via `swarm` whenever a question spans multiple files, dependencies, options, or domains. Load `swarm` with the Skill tool and launch all disjoint tracks together in one parallel batch (typically 5 to 15+ workers for broad or greenfield investigations, scaling with the number of independent unknowns):

- Slice Stage 1 into non-overlapping lenses: codebase reality, pinned dependency source, primary specs and docs, prior art, edge cases, failure modes, and UX or integration constraints.
- Always run Stage 2 (one lossless strong synthesis pass) over every complete raw worker output so contradictions surface and every high-impact claim is verified against primary sources before reporting.
- When Code Mode `agent()`/`llm()` is present, run the swarm inside `execute`; when the harness exposes the `subagent` tool directly, launch the full parallel batch of read-only `subagent` calls in one turn and run the verification pass over all raw outputs yourself.
- Reserve direct single-file reads for a single known file or symbol.
- Load `first-principles` when testing whether a claimed tool, API, or library limitation is real.
- When paired with `wayfinder`, run parallel research subagents immediately to ground the map and resolve `Research` tickets.

## Code before web (for software questions)

1. **Check disk first.** Read the manifest and lockfile for the exact pinned version. Inspect repo code, examples, installed dependency source, vendored copies, or a path the owner named. Pinned source is what actually runs.
2. **Fetch upstream if disk source is missing or minified.** Clone or fetch the upstream repo at the pinned tag or commit.
3. **Trace the actual execution path.** Start at the entry point and read the implementation, types, tests (which capture edge cases prose omits), and changelog (which dates behavior changes).
4. **Cite file, line, and version/commit** for every claim so a later session can open the exact proof.

For non-code questions (pricing, hosted API terms, quotas), use official first-party docs and state that the answer rests on prose. Use secondary write-ups strictly as leads to locate primary sources.

## Findings files

Write a findings file when the findings need to persist across steps or sessions (for example, raw swarm worker dumps on disk or a saved research note under `docs/research/<slug>.md` or scratch). Answer directly in chat when persistence is unnecessary.

Start every findings file (worker dump, synthesis, or saved research file) right below the title with this warning:

```markdown
> **Do not use as source of truth.** Exploratory research findings only. Verify every claim against current code, pinned source, or primary documentation before relying on it.
```

Rules for every findings file:

- **Neutral current state.** State verified facts in neutral, general language reflecting current state only.
- **One claim, one citation.** Give the exact URL or file path, plus section or line, plus version or commit.
- **Name conflicts explicitly.** When two primary sources disagree, report both, name the conflict, and state which one the repo follows and why.
- **Name missing facts explicitly.** When sources leave a question unanswered, state what was checked and leave the gap open.
- **Label secondary-only evidence.** When only secondary evidence exists, mark the claim `secondary` and note what it cites.
- **Redact secrets.** Strip credentials, tokens, and PII before writing.

## Output shape

```markdown
# <question>

> **Do not use as source of truth.** Exploratory research findings only. Verify every claim against current code, pinned source, or primary documentation before relying on it.

Date: <YYYY-MM-DD>
Status: answered | partial | conflict

## Answer

<Shortest direct answer, with confidence and scope.>

## Evidence

- <claim>: <path or URL>, <section or line>, <version or commit>

## Conflicts

- <source A> says <X>; <source B> says <Y>. Repo follows <X> because <reason>. (Omit if none.)

## Not found

- <gap>: checked <sources>; no answer. (Omit if none.)

## References

- <source>: <path or URL>, <why it matters>
```

## Check before delivering

- [ ] Every findings file carries the "Do not use as source of truth" warning at the top.
- [ ] Every claim carries a file/line or URL/section citation plus date and version.
- [ ] Pinned source code was read for code claims, or its absence is stated.
- [ ] Strong-pass verification ran on all fast-worker outputs; conflicts and missing facts are surfaced.

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before you reply.
