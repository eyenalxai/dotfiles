---
name: research
description: Investigate a question against pinned source code and primary docs using multi-stage parallel read-only subagents and lossless strong synthesis, capturing cited findings marked not source of truth.
---

# Research

Follow every claim back to the source that owns it. Only cite files or URLs opened in this session.

## Turn-1 gate (parallel fan-out first)

**Do not run inline `shell`, `read`, `glob`, or `grep` commands to explore a multi-file or multi-domain question.** Your first action on turn 1 must be launching parallel read-only `subagent` calls (or Code Mode `execute` with `agent()`/`llm()` when exposed) so all disjoint tracks run concurrently and the main thread stays clean. Reserve direct inline reads strictly for a single file or symbol named by the owner.

## Pipeline (Stage 0 and Stage 3 optional; always run Stage 2)

1. **Stage 0, pre-scout (walking in cold):** Launch 3 to 6 quick read-only `explore` subagents in parallel to map unfamiliar terrain, then emit the disjoint Stage 1 tracks.
2. **Stage 1, wide parallel workers (`5` to `15+` tracks, scaling with independent unknowns):** Launch every independent track together in one parallel batch. Start every worker **with a fresh context window** and assign one non-overlapping lens: codebase reality, pinned dependency source, primary specs and docs, prior art, edge cases and failure modes, UX or integration constraints, plus an orientation track when paired with `mission`.
3. **Stage 2, one lossless strong pass:** Pass every complete raw worker output into one strong synthesis pass (or synthesize all raw outputs yourself when using top-level `subagent` calls). Spot-check high-impact fast-worker claims, numbers, and quotes against real files before reporting, and surface every contradiction.
4. **Stage 3, verification spikes (optional):** When Stage 2 surfaces load-bearing guesses, risky fixes, or performance claims, launch a parallel batch of workers to run focused spikes, benchmarks, or proofs against the real system. Feed results back once if they contradict Stage 2, then stop once evidence settles the question.

Runtime dispatch: use Code Mode `execute` (`Promise.allSettled`, batch up to 16 concurrent `agent()` / 32 `llm()`) when `agent()`/`llm()` are exposed; otherwise launch parallel top-level `subagent` calls in one turn (batch beyond 15 to 20). Read-only workers return dense findings directly (numbers, `file:line` or URLs, contradictions at the top); file-writing workers dump bulky raw reports to `$TMPDIR` (fallback `/tmp/opencode`), never inside the repo.

- Call the Skill tool with `"first-principles"` when testing whether a claimed tool, API, or library limitation is real.
- When paired with `wayfinder`, run parallel research subagents immediately to ground the map and resolve `Research` tickets.

## Code before web (software questions)

1. **Check disk first.** Read the manifest and lockfile for the exact pinned version. Inspect repo code, examples, installed dependency source, vendored copies, or any path the owner named. Pinned source is what actually runs.
2. **Fetch upstream if missing or minified.** Clone or fetch the upstream repo to `$TMPDIR` / `/tmp/opencode` at the pinned tag or commit.
3. **Trace the execution path.** Start at the entry point and read the implementation, types, tests (edge cases prose omits), and changelog (when behavior changed).
4. **Cite file, line, and version or commit** for every claim so a later session can open the exact proof.

For non-code questions (pricing, hosted API terms, quotas), use official first-party docs and state that the answer rests on prose. Use secondary write-ups only as leads to primary sources, and mark any claim backed solely by secondary evidence `secondary` with what it cites.

## Findings files

Answer directly in chat when persistence is unnecessary. Write a findings file (to `$TMPDIR` / `/tmp/opencode`, or a throwaway `research/<name>` branch when shared across sessions; never commit project docs to `main`) only when findings must persist across steps or sessions.

Every findings file (raw worker dump, synthesis, or saved note) follows this shape, in neutral current-state language with secrets, tokens, and PII redacted:

```markdown
# <question>

> **Do not use as source of truth.** Exploratory findings only. Verify every claim against current code, pinned source, or primary documentation before relying on it.

Date: <YYYY-MM-DD>
Status: answered | partial | conflict

## Answer
<Direct answer with confidence and scope. Note if pinned source was unavailable.>

## Evidence
- <claim>: <path or URL>, <section or line>, <version or commit>

## Conflicts *(omit if none)*
- <source A> says <X>; <source B> says <Y>. Repo follows <X> because <reason>.

## Not found *(omit if none)*
- <gap>: checked <sources>; no answer.

## References
- <source>: <path or URL>, <why it matters>
```

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before replying.
