---
name: pr
description: "Shape a PR body with the authorizing gate, visual summary, evidence, unlock, and merge danger, then hand back via pr-brief."
metadata:
  credits:
    skill: show-me
    author: Dex Horthy
    organization: Humanlayer
    url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
    notes: "VISUALS.md adapts the diagram, tree, and diff-sketch shapes from show-me for PR bodies."
---

# PR

Author a crisp GitHub PR body that lets the owner decide the merge fast. `pr` writes the PR body; `pr-brief` writes the chat walkthrough.

## Pre-checks before opening or pushing

1. **Clean branch check:** confirm `git log --oneline <base>..HEAD` holds only this PR's commits (no stray work or lower-layer commits from an un-rebased stack). Fix before pushing.
2. **Authorizing gate check:** read the mission record (if any).
   - **Approved:** state decisions neutrally in `## Why`. Merge approves the PR gate.
   - **Pending:** open as a **draft**, label it a **proposal** in `## Why`, never write `"approved"`, and note in Merge Danger that merging acts as a decision rather than a second approval.

Rules for every PR body:
- Neutral current state only: never quote conversation words, name deciders, or carry issue or mission history.
- For large changes governed by a rule plus file pattern, state the rule and pattern rather than a per-file list.
- Use codebase terminology, skip preambles, and end with `Closes <issue>` (finishes issue) or `Refs <issue>` (leaves issue or parent spec open).
- **Stacked PRs:** target the bottom layer at `main` and each layer above at the branch beneath it. In `## Why`, state layer position and link the PR below; in `## What this unlocks`, name the next layer.

## Template

```markdown
## Why
<Problem in plain terms, route taken, rejected alternative (or `no alternative: <reason>`), issue/mission link, and neutral gate status.>

## Summary
<Smallest visual that makes the change obvious: diagram, tree, or diff sketch. See VISUALS.md.>

## Evidence
- **Before:** <screenshot, command output, or failing test>
- **After:** <screenshot, command output, or passing test>

## What this unlocks
<Concrete next capability, ticket, or decision.>

## Merge Danger
**Door:** <one-way | two-way> *(two-way = cheap to revert; one-way = destructive, migration, or hard-to-reverse contract)*
**Blast Radius:** <one-word scope: Local | API | Schema | Consumers>
<Ramifications plus gate risk: second approval vs unapproved decision.>
```

See [VISUALS.md](VISUALS.md) for visual shapes.

## Handback

Load `pr-brief` to present the PR in chat (bottom-up for stacks). Keep head SHAs in the PR.
