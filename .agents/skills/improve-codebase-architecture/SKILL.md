---
name: improve-codebase-architecture
description: Deepen modules, simplify interfaces, find implicit state machines, find every invariant the code relies on but does not enforce, and prune the test suite to algorithmic logic, boundary IO, and integration flows; rank the changes and produce an executable plan with steps, acceptance tests, and dependency order, then feed the plan to a mission or a standalone decision. Use when the owner asks to audit architecture, deepen modules, find state machines or invariants, prune a test suite, or run an architecture improvement pass.
disable-model-invocation: true
---

# Improve codebase architecture

Read-only planning pass with four jobs: deepen shallow modules and shrink interfaces, surface every implicit state machine, uncover every unenforced invariant, and prune the test suite to algorithmic logic, boundary IO, and integration flows. Writes the full Markdown report and JSON candidate index to the OS temp directory, and sends a one-screen brief in chat (collapsing into a single brief when paired with `mission`).

Keep this pass strictly read-only on repository files; `implement` performs code and test edits after the gate.

Load `api-design` first for the six design lenses and disproof-based auditing, then load `codebase-design` for its exact terms: **module**, **interface**, **implementation**, **depth**, **seam**, **adapter**, **leverage**, **locality**. Route pure deletion and simplification candidates to `simplify`.

## Process

### 1. Scope

Decide what is in and what is out before scanning. YAGNI: deepening pays off where code actually changes.

- Use the owner's direction when given; otherwise inspect churn hot spots via `git log --name-only --oneline`.
- State and invariant passes claim completeness over their declared scope. When the repo exceeds one pass, declare the audited packages and list skipped packages with reasons in the coverage table so scope stays exact.

### 2. Model and scan

Read [MODEL-AUDIT.md](MODEL-AUDIT.md) and [TEST-POLICY.md](TEST-POLICY.md) first, then walk the fixed scan order (churn -> state -> invariants -> seams -> tests -> structural slop) and build four inventories with `file:line` evidence:

- **Lifecycles**: every stateful entity (status fields, boolean clusters, phase timestamps, queues, sessions, subscriptions) with states, events, guards, side effects, persistence, and `unknown` edges.
- **Invariants**: every assumed-but-unenforced rule across uniqueness, cardinality, ordering, tenancy, balances, temporal, referential, idempotency, concurrency, and immutability.
- **Abstractions and seams**: missing, premature, or leaking abstractions; deletion-test verdicts; dependency categories from [codebase-design](../codebase-design/SKILL.md#dependency-categories).
- **Test suite**: every behavior test classified via [TEST-POLICY.md](TEST-POLICY.md) (`algorithmic logic`, `boundary IO`, `integration flow`, or `delete` with reason and replacement).

Keep only candidates backed by `file:line` evidence, a concrete failure mode, and (for deepenings) a passing deletion test. Record only states and invariants observed in code, marking undecided edges `unknown` and unenforced rules `none`. Bundle cross-module or standalone test deletions into one `test` sweep candidate sequenced first; place single-module deletions inside that module's candidate steps.

### 3. Rank and sequence

Rank every surviving candidate on impact, confidence, effort, risk, and dependencies using the scales in [MODEL-AUDIT.md](MODEL-AUDIT.md). Put all surviving candidates into one executable sequence: blocking edges first, then impact -> effort -> risk. Recommend the full sequence so every valid finding has an explicit place in the plan.

### 4. Write the full plan and brief the owner

Resolve the OS temp directory (`$TMPDIR`, fallback `/tmp`; `%TEMP%` on Windows) and write two files:

- `<tmpdir>/architecture-review-<timestamp>.md`: the full owner report following [REPORT.md](REPORT.md#full-report-file), including the warning and all six sections in order.
- `<tmpdir>/architecture-review-<timestamp>.json`: the compact candidate index for `mission` (marked `"source_of_truth": false`):

```json
{
  "source_of_truth": false,
  "warning": "Do not use as source of truth. Exploratory findings only; verify against current code before acting.",
  "run": { "repo": "", "commit": "", "timestamp": "" },
  "coverage": [{ "area": "", "lifecycles": [], "invariants": [], "not_audited": [], "why": "" }],
  "sequence": ["deepening-01"],
  "candidates": [
    {
      "id": "deepening-01",
      "kind": "deepening",
      "title": "",
      "strength": "strong",
      "impact": "high",
      "confidence": "high",
      "effort": "M",
      "risk": "LOW",
      "evidence": ["path/file.ts:123"],
      "interface_change": "",
      "action": {
        "files": ["path/file.ts"],
        "steps": ["..."],
        "tests_deleted": ["path/test.ts"],
        "acceptance_test": "algorithmic logic: path/test.ts: sums the line items",
        "unslop_check": "emil-unslop-code clean on diff",
        "blocked_by": []
      }
    }
  ]
}
```

Field values: `kind` in `state | invariant | deepening | test`; `strength` in `strong | worth exploring | speculative`; `impact`/`confidence` in `high | med | low`; `effort` in `S | M | L`; `risk` in `LOW | MED | HIGH`. `sequence` lists every surviving candidate ID in execution order. Every non-sweep candidate's `acceptance_test` names one of the three test categories; a `test` sweep asserts zero remaining out-of-policy tests.

Send only the one-screen brief defined in [REPORT.md](REPORT.md#chat-brief) in chat, including both temp file paths and keeping plans at seam level (specs own full code interfaces).

### 5. Compose with mission or standalone

Walk this check to choose the handback shape:

```text
Is `mission` active in this session?
├── Yes -> Collapse the architecture brief, any `research` takeaways, and the mission's first gate (or Decision 1 via `decisions`) into one combined one-screen brief in chat. Feed the report and JSON paths into the mission grill; add them to the mission record's References table when the record is created after the gate. Why: the record exists only after the gate, and References tracks load-bearing artifacts from that boundary.
└── No  -> Send the standalone one-screen brief in chat, then run `grilling` and `decisions` on the full plan starting with its first unblocked candidate, running [DESIGN-IT-TWICE.md](../codebase-design/DESIGN-IT-TWICE.md) when multiple credible interfaces or callers exist.
```

Once the mission gate approves the plan, Change routes to `implement` (and `simplify` for pure deletion sweeps); Feature and Fog route through `to-spec` -> `to-tickets` -> `implement` or `implement-spec`.

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before you reply.
