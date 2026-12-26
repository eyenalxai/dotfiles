---
name: setup-agent-skills
description: "Configure this repo for the agent skills: Linear issue tracking, GitHub pull requests, and the triage label vocabulary. Run once before first use of the other skills."
disable-model-invocation: true
---

# Setup agent skills

Scaffold the per-repo configuration the mission skills expect:

- **Issue tracker**: Linear for issues, specs, and tickets (`docs/agents/issue-tracker.md`).
- **Pull requests**: GitHub.
- **Triage labels**: category, state, and wayfinder label mapping (`docs/agents/triage-labels.md`, only when `triage` is installed).

Issue tracking is Linear and pull requests are GitHub. There is no tracker choice to make. Prompt-driven, not a blind script: explore first, confirm owner decisions, then write.

## Process

### 1. Explore

Inspect the repo directly; do not assume:

- `git remote -v` and `.git/config`: confirm the PR remote is on GitHub.
- `AGENTS.md` at repo root (exists? already has `## Agent skills`?).
- `docs/agents/`.
- Whether `rata`, `triage`, and `wayfinder` are installed alongside this skill (decides whether Linear access is ready and which label sections run).

### 2. Present findings and ask (one section at a time)

Summarize what exists and what is missing. Walk sections A and B sequentially (one answer before the next) so each choice stays clear. Lead every question with the recommended answer so the owner can accept in one word.

**Section A: GitHub remote and Linear access.**
- If `git remote -v` has no GitHub remote, ask for the GitHub URL, run `git remote add origin <url>`, and confirm `gh repo view` succeeds before proceeding.
- If `rata` is not installed, stop and ask the owner to install it. Linear operations in these skills load the `rata` skill; this setup does not embed its commands.
- If the repo's Linear team is not recorded yet, ask which Linear team it uses.

**Section B: Triage labels.** Skip entirely if `triage` is not installed (write nothing). Otherwise ask one question:
> Keep default labels (`Bug`, `Improvement`, `Feature`, `Needs Triage`, `Needs Info`, `Ready For Agent`, `Ready For Human`, `Cancelled`, `Duplicated`) and their colors? (recommended: **yes**)

Only collect overrides when the owner says no, so `triage` maps to existing Linear labels instead of creating duplicates. Reuse stock Linear workspace labels that already cover a role, such as `Bug`, `Improvement`, and `Feature`, and record them in the mapping table. When `wayfinder` is installed, also keep its labels from the template (`Map`, `Research`, `Prototype`, `Grilling`, `Task`).

### 3. Confirm before writing

Show drafts of the `## Agent skills` block for `AGENTS.md` and each `docs/agents/*.md` file to create. Let the owner edit before writing.

### 4. Write

Update or create `AGENTS.md` (editing `## Agent skills` in place while keeping surrounding content):

```markdown
## Agent skills

### Issue tracker

Linear for issues and specs; GitHub for pull requests. Load the `rata` skill for Linear operations. See `docs/agents/issue-tracker.md`.

### Triage labels

<one-line summary>. See `docs/agents/triage-labels.md`.
```

Omit `### Triage labels` and `docs/agents/triage-labels.md` when Section B was skipped.

Write `docs/agents/*.md` from the templates in this folder:
- [issue-tracker-linear.md](./issue-tracker-linear.md) (fill `<team name>` with the Linear team)
- [triage-labels.md](./triage-labels.md)

When Section B ran, load the `rata` skill and use it to create any missing Linear labels with the colors from the template. Reuse labels already present in Linear instead of creating duplicates.

### 5. Finish

Confirm setup is complete, list which skills consume the files, and note that `docs/agents/*.md` can be edited directly later (re-run this skill only to reset or change repo conventions).

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before you reply.
