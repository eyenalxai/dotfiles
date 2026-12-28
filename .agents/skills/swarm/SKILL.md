---
name: swarm
description: "Run a multi-stage parallel subagent fan-out with lossless strong-pass synthesis: optional pre-scout, wide parallel workers, strong synthesis, and optional verification spikes."
---

# Swarm

Spend cheap parallel compute for wide breadth across **disjoint** tracks, then run one lossless strong pass for truth. Use a direct read only when a single known file or symbol settles the question.

## Pipeline (Stage 0 and Stage 3 are optional; always run Stage 2)

1. **Stage 0, pre-scout (walking in cold):** Launch 3 to 6 quick read-only `explore` workers in parallel to map unfamiliar terrain, then emit the disjoint Stage 1 tracks.
2. **Stage 1, wide parallel workers (`5` to `20+` tracks):** Launch every independent track together in one parallel batch so all angles finish in one round. Start every worker **with a fresh context window** and assign it one crisp, non-overlapping lens (passed by the caller, or sliced by module, constraint, failure mode, and an inversion/adversarial pass).
3. **Stage 2, one lossless strong pass:** Pass every complete raw worker output into **one strong synthesis pass** (or synthesize all raw outputs yourself when running top-level `subagent` calls). Spot-check high-impact fast-worker claims against real files and numbers, resolve contradictions, and emit the synthesis plus any open hypotheses to test.
4. **Stage 3, verification spikes (optional):** When Stage 2 surfaces load-bearing guesses, risky fixes, or performance claims, launch a parallel batch of workers to run focused spikes, benchmarks, or proofs against the real system. Feed results back once if they contradict Stage 2, then stop once evidence settles the question.

## Runtime and rules

- **Runtime dispatch:** Use Code Mode `execute` (`Promise.allSettled`, batch up to 16 concurrent `agent()` / 32 `llm()`) when `agent()`/`llm()` are exposed; otherwise launch parallel top-level `subagent` calls in one turn (batch beyond 15 to 20). Read-only workers return dense findings directly (numbers, `file:line` or URLs, contradictions at the top); file-writing workers dump bulky raw reports to `$TMPDIR` (fallback `/tmp/opencode`), never inside the repo.
- **Keep Stage 2 lossless and verified:** Pass complete worker outputs into synthesis and verify fast-worker numbers, quotes, and comparisons against primary source before reporting.
- **Exploratory banner on every disk dump:** Start every raw worker dump or synthesis file written to disk right below the title with:
  `> **Do not use as source of truth.** Exploratory findings only. Verify every claim against current code, pinned source, or primary documentation before relying on it.`
