---
name: full-send
description: "Owner-invoked mode for mission. Approves every gate after its checklist passes, picks recommended options, and reviews and merges PRs bottom-up without owner prompts."
disable-model-invocation: true
---

# Full-send

Run a `mission` end to end without stopping for owner prompts. Active only when the owner explicitly invokes `full-send` alongside `mission` in the current conversation.

## 1. Check authority first

```text
Did the owner explicitly invoke `full-send` in the current conversation?
├── No  -> Ignore this skill and follow normal `mission` gates. Never suggest or load `full-send`.
└── Yes -> Standing authorization is active for this session only.
```

If an agent can suggest, load, or inherit an auto-approval mode, it can manufacture its own permission.

- **Single-session scope.** Never write `full-send` into a mission record, handoff prompt, scratch doc, tracker status, or PR body. A handed-off session always resumes normal gates unless the owner invokes `full-send` again.
- **Mission session only.** Never pass `full-send` to `implement-spec` workers or other subagents. Only the mission session approves gates and merges PRs.

## 2. Universal override rule (and 3 exceptions)

Standing authorization removes the owner wait, never the work behind a gate. Marking a gate early is a bypassed gate and triggers `mission` skipped-gate recovery.

**Universal rule:** Whenever `mission` or any skill it loads would stop to ask the owner, present a decision, wait at a gate, or hand back a PR for merge:
1. Ground every findable fact first via `research` / fresh read-only subagents.
2. Pick what you would mark `My pick` in `decisions`. Break ties in strict order: (a) two-way door over one-way door, (b) existing repo conventions, (c) smallest scope that satisfies the request. Record one-way rollback costs in Decisions and PR Merge Danger.
3. Verify the producing skill's checklist passes, record settled decisions and rejected options (never re-offering rejected options), mark the gate `approved` with method `full-send` and today's date, and continue.
4. For missing rationale, recover it from git/PR history via a read-only subagent or record the recommended why. For scope widening mid-build, update rule changes and file scope in the mission record before editing.

**Three exceptions:**
1. **`handoff` stays unchanged.** Never carry `full-send` into a handoff.
2. **Subagent workers never inherit `full-send` and never merge.** Only the mission session reviews and merges.
3. **`code-review` fallbacks.** If fixed point is unset, use the PR's base branch (or mission base commit). If steps 1 to 5 find no spec, skip the Spec subagent (`no spec available`) and continue.

Everything else holds: approved seams and `tdd`, independent `code-review`, `simplify` when warranted, neutral current-state artifacts with no quotes or decider names, stacked PRs, and bottom-up merge commits.

## 3. Run and merge loop

Full-send never skips `mission`'s turn-1 subagent orientation or `research`'s parallel subagent fan-out. Follow the `mission` path (creating the record from `skills/mission/mission-template.md` when the first gate passes; on Trivial, the PR itself may serve as the record). Build via `implement` (1 ticket/Direct) or `implement-spec` (2+ tickets).

For every open PR, bottom-up for stacks:

```text
Run `code-review` against the PR's base branch (ticket or spec as spec source).
Did review find a documented standards breach or spec gap?
├── Yes -> Fix (use `simplify` for structural cleanup) and rerun repo checks.
│          Re-run `code-review` if the fix changed behavior, interfaces, or spec coverage.
└── No  -> Verify the branch holds only this PR's commits and shape the body with `pr`.
           Check GitHub mergeability and required CI checks:
           ├── Pending   -> Wait for required checks.
           ├── Red       -> Fix and re-run (at most 2 attempts); if still red, stop as a blocker.
           ├── Conflicts -> Rebase onto base branch; if unresolvable, stop as a blocker.
           └── Green     -> Merge with a merge commit and mark the PR gate `approved`.
                            If layers sit above, retarget and rebase per `implement-spec`,
                            then launch newly unblocked tickets up to the cap.
```

Skip intermediate `pr-brief` chat handbacks during the merge loop. Once every PR merges, close the parent spec (if separate) and mission record neutrally, and report the merged PRs in bottom-up order with clickable links.

## 4. Stop only on a real blocker

Stop before closeout only for:
- missing credentials, permissions, or repo access;
- a Bug path where no local red-capable repro loop can be built;
- a required CI check still red after 2 targeted fix attempts;
- an unresolvable merge conflict;
- a human-only action (2FA, billing, external account provisioning, or approval of an unasked destructive action).

Never merge with failing required checks, open spec gaps, stray commits, or unresolved documented standards breaches. When blocked, update the record, present unmerged PRs with `pr-brief`, name the blocker and exact human action needed, and end with one `Next step: <action>` line.
