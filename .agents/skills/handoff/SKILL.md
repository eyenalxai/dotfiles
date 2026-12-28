---
name: handoff
description: Compact the current conversation into a self-contained next-session chat prompt (and optional temp scratch doc) that reports gates without granting them.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

# Handoff

Package the current state so a fresh session resumes cleanly without re-litigating settled work.

## When to hand off

What handoff buys is portability. Stay in the current session across normal phase changes (`implement-spec` workers already isolate parallel ticket contexts). Hand off only when:
- context is nearly full;
- a side task needs its own context;
- work moves to another directory or harness;
- the owner asks for a fresh session.

## Outputs

1. **Next-session prompt (the deliverable):** end the reply with one fenced `text` block ready to copy. This is the only copy. Never paste a delivered prompt into an issue, PR, commit, repo file, or mission document, because durable text gets mistaken for owner authority by later sessions.
2. **Optional temp scratch doc:** write to `$TMPDIR` (fallback `/tmp/opencode`, never inside the repo) only when bulky context or notes will not fit in the chat prompt. Reference specs, issues, commits, and diffs by path or URL instead of copying them, and redact secrets, tokens, and PII.

Use `catch-up` for any short orientation prose above the prompt block. If arguments name a next-session goal, focus the prompt on it.

## Gate integrity

A handoff prompt **reports** a gate; it **never grants** one. The agent writes the prompt, so treating it as approval lets the agent approve its own work.

- Pending gate: `Open gate: pending (<decision>)`.
- Previously approved gate: `Open gate: approved, confirm it still holds (<decision>)`. The next session confirms with the owner's words before acting.
- Excluded gate: `Open gate: not used`.

Never write `"the scope is approved"` as settled authority, never carry `full-send`, never quote conversation words, never name deciders, and never include history (prior attempts, sessions, issues, or earlier versions). Label any unsourced constraint `proposed`.

## Prompt shape

Timestamp the prompt and warn that live state may have drifted. Do not paste child skill rules (`code-review`, `pr`, `pr-brief`, stacking) into the prompt; the next session loads those skills directly.

```text
Written: <YYYY-MM-DD HH:MM TZ>. Every claim was true then but may have moved on; verify branches, PRs, and issues via a fresh read-only subagent before acting.
Work item: <Linear title and URL/key, or "None; do not create a record before the first gate" + grill ledger>. Run /mission continue.
Goal: <goal and what the next step unlocks>.
Gate: <gate>, reached via <method>. Open gate: <pending | approved, confirm it still holds | not used>.
Approved scope: <rule changes + file list or pattern>. Out of scope: <exclusions>.
Rejected options (do not re-offer): <option: reason>.
Open PRs (bottom-up): <url -> base, or none>. Base commit: <sha>. Next frontier: <plain names + remaining blockers>.
References: <top paths or URLs; mark broken ones stale: <what changed>>.
Load in order with the Skill tool: <skills>. If any skill fails to load, stop and name it; never simulate.
Checks: <exact repo build/test commands>.
```
