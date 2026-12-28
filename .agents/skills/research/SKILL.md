---
name: research
description: Investigate a question against pinned source code and primary docs via swarm, and capture cited findings marked not source of truth.
---

# Research

Follow every claim back to the source that owns it. Only cite files or URLs opened in this session.

## Fan out with `swarm`

Load `swarm` whenever a question spans multiple files, dependencies, options, or domains (reserve direct inline reads for one known file or symbol). Slice Stage 1 into disjoint read-only lenses: codebase reality, pinned dependency source, primary specs and docs, prior art, edge cases and failure modes, and UX or integration constraints.

- Load `first-principles` when testing whether a claimed tool, API, or library limitation is real.
- When paired with `wayfinder`, run parallel research subagents immediately to ground the map and resolve `Research` tickets.

## Code before web (software questions)

1. **Check disk first.** Read the manifest and lockfile for the exact pinned version. Inspect repo code, examples, installed dependency source, vendored copies, or any path the owner named. Pinned source is what actually runs.
2. **Fetch upstream if missing or minified.** Clone or fetch the upstream repo to `$TMPDIR` / `/tmp/opencode` at the pinned tag or commit.
3. **Trace the execution path.** Start at the entry point and read the implementation, types, tests (edge cases prose omits), and changelog (when behavior changed).
4. **Cite file, line, and version or commit** for every claim so a later session can open the exact proof.

For non-code questions (pricing, hosted API terms, quotas), use official first-party docs and state that the answer rests on prose. Use secondary write-ups only as leads to primary sources, and mark any claim backed solely by secondary evidence `secondary` with what it cites.

## Findings files

Answer directly in chat when persistence is unnecessary. Write a findings file (to `$TMPDIR` / `/tmp/opencode`, or a throwaway `research/<name>` branch when shared across sessions; never commit project docs to `main`) only when findings must persist across steps or sessions.

Every findings file follows this shape, in neutral current-state language with secrets, tokens, and PII redacted:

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
