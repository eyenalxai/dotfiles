---
name: swarm
description: "Run a multi-stage parallel research swarm via Code Mode `agent()`/`llm()` or parallel `subagent` calls: optional pre-scout, wide parallel workers, one lossless strong synthesis pass, and optional post-review spikes."
---

# Swarm

Spend cheap parallel compute for wide breadth across **disjoint** angles, then run one strong lossless pass for truth. Use Code Mode `execute` with `agent()` and `llm()` when available (keeping raw worker dumps on disk so the main context stays light); when the harness exposes the `subagent` tool directly instead, launch the same wide parallel fan-out with `subagent` calls in a single turn.

## Pipeline (Stage 0 and Stage 3 are optional; always run Stage 2)

1. **Stage 0, optional pre-scout (walking in cold):** When the real tracks are still unclear, launch 3 to 6 quick `explore` workers in parallel to map the terrain, then emit the concrete list of disjoint tracks for Stage 1.
2. **Stage 1, wide parallel deep swarm (`5` to `30` workers):** Fan out aggressively across every real unknown in one parallel batch so all angles finish in a single wall-clock round (use a direct read only when one known file or symbol settles the question). Assign each worker one crisp, non-overlapping lens: codebase reality, pinned dependency source, primary specs and docs, prior art and postmortems, correctness and edge cases, API and module boundaries, simplify / delete half, adversarial / negative search, live data and economics, physical floor, hot-path perf and UX, plus 1 to 2 wildcards. Write raw reports to disk (`artifacts/.../worker-<name>.md` or scratch temp files).
3. **Stage 2, one lossless strong pass:** Pass every complete raw worker report straight into **one strong model** (or synthesize all raw outputs yourself when running via top-level `subagent` calls). Spot-check high-impact fast-worker claims against real files and numbers, resolve contradictions, and emit the synthesis (plus any open hypotheses or spikes to test).
4. **Stage 3, optional verification / prototype / profile swarm:** When Stage 2 surfaces load-bearing guesses, risky fixes, or performance claims, launch another parallel batch of workers to run focused spikes, prototypes, benchmarks, or profiles against the real system. Feed measurements back to the strong pass once if they contradict the synthesis, then stop once evidence settles the question.

## Rules

- **Maximize parallel breadth:** Launch every disjoint track together in one batch (`Promise.allSettled` in Code Mode, or parallel `subagent` tool calls in one message) so independent investigations run concurrently.
- **Keep worker outputs dense:** Put concrete numbers, `file:line` or URLs, and contradictions at the top of each report; keep bulky dumps on disk.
- **Respect runtime limits:** In Code Mode, batch up to 16 concurrent `agent()` calls (100 total) and 32 concurrent `llm()` calls (500 total) per script using `Promise.allSettled` so one failure leaves the rest intact. With top-level `subagent` calls, launch all independent tracks in parallel in one turn and batch beyond 15 to 20 if needed.
- **Keep the strong pass lossless:** Pass full worker outputs into Stage 2 so the synthesis sees every detail and catches contradictions across workers.
- **Verify fast-worker claims before reporting:** Gate every fast-worker number, quote, or comparison through Stage 2 or direct source inspection before delivering it to the owner.
- **Mark findings exploratory:** Start every raw report, synthesis, or artifact written to disk right below the title with: `> **Do not use as source of truth.** Exploratory swarm findings only. Verify every claim against current code, pinned source, or primary documentation before relying on it.`
