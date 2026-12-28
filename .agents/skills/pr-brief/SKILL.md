---
name: pr-brief
description: "Walk the user through a PR, branch, or PR stack on one screen: verdict, size bar, Mermaid change map, confidence, and risk."
---

# PR brief

One PR per brief. The reviewer should know what it does, how big it is, and where it lands in ten seconds before reading detail. For a stack, brief each layer separately in bottom-up merge order against its own base branch.

## Gather (never guess)

Suggested reruns are not proof. Inspect the PR ref directly (`HEAD_REF` defaults to `HEAD`, or `origin/<head-branch>` when briefing wave PRs after worktree cleanup):

```sh
BASE=$(gh pr view <n> --json baseRefName -q .baseRefName)   # or main for a local branch
HEAD_REF="HEAD"                                             # or origin/<head-branch>
git fetch origin "$BASE"
B=$(git merge-base "origin/$BASE" "$HEAD_REF")
git log --oneline "$B..$HEAD_REF"        # every commit must belong to this PR
git diff --numstat "$B" "$HEAD_REF"      # bucket by top folder under src/, plus tests, docs/scripts, config
```

Diff against the PR's own base branch so lower stack layers never inflate the commit list or size bar. If the commit list contains stray commits (unrelated work, commits already in base, or un-rebased lower layers), call it out as a blocker on line 1 and stop.

## Format

```markdown
**<PR title in plain words>** · `<branch> -> <base>` · <ready | in review | needs you>

**PR:** [PR #12345](https://github.com/<owner>/<repo>/pull/12345) · <preview link if any>
**Stack:** layer <N> of <M> · <merges first | after [PR #<prev>](<url>)> · unlocks <next layer> *(stacked PRs only)*

**What changes for people:** one sentence.
**Ask:** ship / review / pick an option -> My pick: ...

**Size:** app +58 -35 · tests +316 -95 · docs +27 · 24 files
`app ██░░░░░░░░ tests ████████░░`        (ten blocks split by share of lines)

| Area | Files | Lines | What |
| --- | --- | --- | --- |
| Voice | 3 | +46 -24 | ... |

<mermaid: one `flowchart LR` map, areas as subgraphs, changed files as nodes, arrows for the call path added or fixed. Mark new files ★ and fixed spots in red. 12 nodes max.>

<mermaid: sequence diagram before -> after only when behavior changes over time (sync, gestures, animation).>

**Confidence:** high / medium / low, one line on why (review depth, live check; skip generic "tests pass" filler).

**Risk:** blast radius in one line, plus what is not verified.
```

## Rules

- Always link the PR as a clickable URL under the title line (never bare `#12345`, and never start a line with `#`).
- Plain Markdown compatible with desktop and phone: bold title line (no `###` heading), compact tables, Mermaid <= 12 nodes.
- Plain words first; put file names only in the table and Mermaid map.
- Put **Confidence** and **Risk** on separate lines. Include a video, preview link, or benchmark only when one exists.
- Leave out anything that does not help the reviewer decide.
