---
name: diagnosing-bugs
description: Diagnosis loop for hard bugs and performance regressions. Use when the owner says "diagnose"/"debug this", or reports something broken/throwing/failing/slow.
---

# Diagnosing bugs

Build a tight, red-capable feedback loop before theorizing. Guessing from code without a repro is the exact failure this skill prevents. Skip a phase only for an explicit reason.

If the issue turns out to be a claimed tool, API, or library limit rather than broken behavior, load `first-principles`. When broad codebase or primary-source evidence is needed before Phase 3, load `research`.

## Redact every secret

Before showing any command, output, or artifact, replace secrets, credentials, and auth headers with `<REDACTED>`. Drive scripts from env vars and quote only signal lines from traces. If redacted output is insufficient, stop and ask.

## Phase 1: build a tight feedback loop

**This phase decides the diagnosis.** Spend disproportionate effort here to build a fast, deterministic, red-capable command, trying shapes in order:

1. Failing test at the bug's seam (unit, integration, or e2e).
2. Curl/HTTP script against a local dev server.
3. CLI invocation on a fixture diffed against expected stdout.
4. Headless browser script asserting on DOM, console, or network.
5. Replay of a captured trace, request, or event log in isolation.
6. Minimal throwaway repro harness calling the buggy path directly.
7. Property/fuzz loop (1,000 random inputs) for intermittent wrong output.
8. Bisection script for `git bisect run` when a regression appeared between known states.
9. Differential loop comparing old vs. new versions or two configs.
10. HITL bash script (`scripts/hitl-loop.template.sh`) only when a human must click.

**Tighten it:** cache setup, assert on the exact reported symptom (never "did not crash"), pin time, RNG, filesystem, and network. Target seconds, not minutes. For flakes, amplify until reproducible (100x loop, concurrency, narrow timing); a 50% flake is debuggable, a 1% flake is not.

**Cannot build a loop?** Stop. List what you tried and ask for (a) repro access, (b) a redacted artifact (HAR, logs, core dump, video), or (c) permission for temporary production instrumentation.

**Exit check:** one command already executed (redacted output shown) that fails on the exact symptom, deterministically and unattended. **No red-capable command, no Phase 2.**

## Phase 2: reproduce and minimize

Confirm the loop reproduces the exact symptom across runs, then shrink inputs, callers, config, and steps until removing any remaining element turns the loop green. Every remaining element must be load-bearing. Do not enter Phase 3 until both reproduced and minimized.

## Phase 3: hypothesize

Generate **3 to 5 ranked, falsifiable hypotheses** before probing (one guess anchors you). Each must state a concrete prediction: *"If `<cause>` is responsible, then `<change Y>` eliminates the symptom or `<change Z>` worsens it."* If you cannot state the prediction, the hypothesis is a vibe: discard or sharpen it.

Show the ranked list to the owner so domain knowledge can prune it; proceed with your ranking if the owner is away.

## Phase 4: instrument

Map each probe to a hypothesis and change **one variable at a time**, taking the split that cuts the most remaining problem space.

- **Tool order:** debugger/REPL breakpoint first, targeted boundary logs second. Never "log everything and grep".
- **Tag every debug log** (`[DEBUG-a4f2]`) so cleanup is one grep. Untagged logs survive; tagged logs die.
- **Check the method and the premise:** when a check fails unexpectedly, suspect the observation method before the system. When two or more fixes sharing one premise fail the same gate, write the premise down and attack it instead of trying fix #3.
- **Performance regressions:** skip logs. Establish a baseline measurement (timing harness, profiler, query plan) and bisect.

## Phase 5: fix and regression test

**Gate check first.** Read the mission record or conversation. A Bug path requires the **scope and understanding gate** (repro + fix direction) before editing production code; diagnosis is not approval.

Write the regression test **before** the fix at an honest seam exercising the real call-site failure chain. If no honest seam exists, do not fake a shallow unit test; report the missing seam as a finding.

1. Turn the minimized repro into a failing test at that seam and watch it fail (a check you have never seen fail proves nothing).
2. Apply the root-cause fix and watch it pass. Belt-and-suspenders that "might help" is a hypothesis, not a fix; it does not ship. Fix the pattern, not just one instance.
3. Re-run the Phase 1 loop against the original, unminimized scenario.

## Phase 6: cleanup checklist

- [ ] Original Phase 1 repro passes cleanly.
- [ ] Regression test passes (or missing seam is documented).
- [ ] Zero `[DEBUG-...]` logs remain (`grep` verified).
- [ ] Throwaway repro harnesses deleted or moved to a marked debug location.
- [ ] Winning hypothesis stated in the commit or PR body for future debuggers.
