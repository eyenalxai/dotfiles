---
name: full-send
description: "Owner-invoked mode for mission. Approves every gate after its checklist passes, picks recommended options, and reviews and merges PRs bottom-up without owner prompts."
disable-model-invocation: true
---

# Full-send

Run a `mission` end to end without stopping for owner prompts. The owner activates this skill directly alongside `mission` in the current conversation.

When active, `full-send` takes priority over every owner-wait, gate-pause, and handback rule in `mission` and the skills it loads. Those skills stay untouched and still say to stop and ask; this skill supplies the owner's standing authorization so the mission runs uninterrupted.

## 1. Check authority first

Walk this check before acting on standing authorization:

```text
Did the owner explicitly invoke `full-send` in the current conversation?
├── No  -> Ignore this skill and follow normal `mission` gates. Never suggest or load `full-send`.
└── Yes -> Standing authorization is active for this session only.
```

If an agent can suggest, load, or inherit an auto-approval mode, it can manufacture its own permission.

- **Single-session scope.** A mission record, handoff prompt, tracker status, or PR body never activates `full-send`. Never write `full-send` into a handoff prompt or scratch doc; a handed-off session resumes normal gates unless the owner invokes `full-send` again.
- **Mission session only.** Never pass `full-send` to `implement-spec` workers or other subagents. Workers cannot see the full stack or run independent reviews, so only the mission session approves gates and merges PRs.

## 2. How full-send overrides mission skills

Standing authorization removes the owner wait, never the work behind a gate. Mark a gate `approved` only after its producing phase passes that skill's checklist. Marking a gate early is a bypassed gate and triggers `mission` skipped-gate recovery.

| Skill | Normal rule | Under `full-send` |
| --- | --- | --- |
| `mission` | Stop at gates; stop on missing rationale; hand back PRs via `pr-brief` | Record each reached gate `approved` with method `full-send` and the date after its checklist passes; recover missing rationale from git history or record the recommended why; run the review and merge loop instead of handing back |
| `grilling`, `decisions` | Send one decision per message; wait for shared understanding | Never send a decision message; pick `My pick` for each open decision, record settled decisions and rejected options, and continue once the frontier is empty |
| `wayfinder`, `prototype` | Stop after charting; resolve one HITL ticket per session; wait for prototype reaction | Continue past charting across the full ready frontier; settle `Grilling` tickets with the recommended option; evaluate `Prototype` tickets yourself, archive the throwaway branch, record the verdict, and update the map until clear |
| `diagnosing-bugs` | Show ranked hypotheses to owner; stop at Phase 5 gate | Proceed with your hypothesis ranking; approve the gate once a red-capable repro and fix direction exist; stop only if no repro loop can be built |
| `improve-codebase-architecture` | Send one-screen brief (collapsed with mission gate when paired); stop at gate | Write the report and JSON candidate index, feed the ranked plan into the grill, and continue straight to the build; include the chat brief when a blocker stops the mission, because full-send removes owner prompts until a blocker |
| `to-spec`, `to-tickets` | Keep draft in chat and wait for gate before publishing | Run each skill's checklist or slice rules yourself, mark the gate `approved` with method `full-send`, and publish to Linear |
| `implement`, `implement-spec` | Stop on scope widening or new decisions; stop after `pr-brief` for owner merge | Update rule changes and file scope in the mission record before editing outside the prior pattern; pick recommended options for new decisions; keep workers from merging; skip the intermediate `pr-brief` handback and run the merge loop |
| `code-review` | Ask when fixed point or spec source is missing; hand back via `pr-brief` | Default fixed point to the PR's base branch or mission base commit; skip the Spec subagent (`no spec available`) if steps 1 to 5 find no spec; continue straight to fixes and the merge loop |
| `pr`, `pr-brief` | Hand back in chat for owner merge | Open PRs ready for review once authorizing gates pass; skip intermediate chat briefs during the merge loop (still check for stray commits before merge); use `pr-brief` only for unmerged PRs if stopped on a blocker |
| `handoff` | Report gates, never grant them | Unchanged. Never mention or carry `full-send` in a handoff prompt or scratch doc |

Everything else in those skills still holds. Keep grounded facts, tests at approved seams, independent `code-review`, `simplify` when warranted, neutral current-state artifacts with no quotes or decider names, one PR per ticket or layer, stacked PRs, and bottom-up merge commits.

## 3. Decide without asking

Walk these steps for every open decision, including ones found mid-build:

1. **Ground facts first.** Look up every findable fact in the codebase, tracker, record, and primary sources before choosing. Guessing past a checkable fact produces wrong picks.
2. **Pick the recommendation.** Compare feasible options and choose what you would mark `My pick` in `decisions`.
3. **Break ties in strict order.** When options are equally strong, prefer:
   1. Two-way door over one-way door (cheap to revert beats hard to undo).
   2. Existing repo conventions.
   3. Smallest scope that satisfies the request.
   Choose a one-way door only when the request requires it, and record its rollback cost in Decisions and PR Merge Danger.
4. **Record and move on.** Keep settled choices and rejected options in the working ledger. Once the mission record exists, write settled decisions with their why and rejected alternative into Decisions, and never re-offer a rejected option. Repeat until the frontier is empty.

## 4. Run the mission

1. **Advance phases through their checklists.** Follow the `mission` path for the scope and apply the override table above. Create the mission record from `mission-template.md` when the first gate passes (on Fog, the wayfinder map is the record). Mark each reached gate `approved` with method `full-send` and the date, mark the PR gate `approved` at the merge, and keep excluded gates `not used`.
2. **Build the frontier.** Load `implement` for one ticket or change, or `implement-spec` for two or more ready tickets (up to the concurrency cap). Workers open PRs and never merge.
3. **Review and merge loop.** Run this loop on every open PR, bottom-up for stacks:

```text
Run `code-review` against the PR's base branch (using the ticket or spec as spec source).
Did review find a documented standards breach or spec gap?
├── Yes -> Fix findings (use `simplify` for structural cleanup) and rerun repo checks.
│          Did the fix change behavior, interfaces, or spec coverage?
│          ├── Yes -> Re-run `code-review`.
│          └── No  -> Continue to PR checks.
└── No  -> Verify the branch holds only this PR's commits (no stray or lower-layer commits) and shape the PR body with `pr`.
           Check GitHub mergeability and required checks:
           ├── Pending -> Wait for required checks to finish.
           ├── Red -> Fix and re-run (at most 2 fix attempts); if still red, stop as a blocker.
           ├── Conflicts -> Rebase onto the base branch; if unresolvable, stop as a blocker.
           └── Green and mergeable -> Merge with a merge commit and mark the PR gate `approved`.
                                      If layers sit above this PR:
                                      1. Retarget the next layer's PR to `main`.
                                      2. Fetch `origin` and rebase that branch onto `origin/main`.
                                      3. Rebase every layer above onto the updated branch beneath it.
                                      Start newly unblocked tickets up to the cap and repeat.
```

4. **Close out.** Once every PR is merged, close the parent spec issue (when separate) with a neutral comment linking the merged PRs. Update and close the work item record, then report the finished work in plain words with clickable links to every merged PR in bottom-up order.

## 5. Stop only on a real blocker

Stop before closeout only when an external blocker prevents safe progress:

- missing credentials, permissions, or repo access;
- a Bug path where you cannot build a red-capable repro loop locally;
- a required CI check that stays red after 2 targeted fix attempts;
- an unresolvable merge conflict;
- a human-only action (2FA, billing, external account provisioning, or approval of an unasked destructive action).

Never merge with failing required checks, open spec gaps, stray commits, or unresolved documented standards violations. When blocked, update the record, present any unmerged PRs with `pr-brief`, name the blocker and the exact human action needed, and end with one `Next step: <action>` line.
