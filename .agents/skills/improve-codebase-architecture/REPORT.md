# Report and brief format

Specification for `improve-codebase-architecture` outputs: a one-screen brief sent in chat (matching `pr-brief`) and the full owner report written to `<tmpdir>/architecture-review-<timestamp>.md` alongside `<tmpdir>/architecture-review-<timestamp>.json`.

Follow the plain-Markdown rules in [catch-up](../catch-up/SKILL.md), [decisions](../decisions/SKILL.md), and [pr-brief](../pr-brief/SKILL.md).

## Chat brief

Send this one-screen brief in chat after writing the full report and JSON candidate index to the OS temp directory. The owner gets what changes, how big the plan is, how solid the evidence is, and the next call in ten seconds, while the report file carries every table, diagram, and plan block.

```markdown
### <Architecture plan title in plain words> · <repo> @ <short-sha> · <standalone | mission: <Scope>>

**Do not use as source of truth.** Exploratory findings only; verify against current code before acting.

**What changes for people:** one sentence naming the concrete user or maintainer outcome once the plan lands.
**Ask:** <confirm full ordered plan | pick starting slice | mission gate or Decision 1> -> My pick: <choice>.
**Research:** <key takeaways and contradictions when a research pass ran>

**Plan:** <N> candidates · state <n> · invariant <n> · deepening <n> · test <n> · tests <before> -> <after>
`state ███░░░░░░░ invariant ████░░░░░░ deepening ██░░░░░░░░ test █░░░░░░░░░`

| Area | Kind | Findings | What |
| --- | --- | --- | --- |
| Playback core | state, invariant | 5 | ... |

<mermaid: one `flowchart LR` dependency map, areas as subgraphs, execution steps as nodes, arrows for execution order. Mark the first unblocked step ★ and highest-risk seams in red.>

**Confidence:** `high ████████░░ medium ██░░░░░░░░` (counts for the levels shown), one line on verification depth (direct source checks, live checks, and what stays `unknown`).

**Risk:** blast radius and highest-risk seam in one line, plus any un-audited areas.

**Full plan:** `<tmpdir>/architecture-review-<timestamp>.md` · `<tmpdir>/architecture-review-<timestamp>.json`
```

### Chat brief rules

- Keep chat to this single one-screen brief; store transition tables, invariant rows, full candidate blocks, plan blocks, and first-step interface sketches in the temp report file so the session stays scannable.
- Give each non-zero plan category and each confidence level its own ten-block bar (`█` filled, `░` empty), filled proportionally so candidate mix and confidence read at a glance. Show only non-zero levels because an empty segment adds noise and leaves the picture unchanged. Map JSON `med` to `medium` here so the label matches `pr-brief`.
- Lead with plain words in the brief; keep `file:line` citations and internal symbol names inside the temp report file and JSON index so the brief stays readable in chat and citations stay with the full report.
- Put `**Confidence:**` and `**Risk:**` on separate lines so both stand out immediately.
- When `mission` is active, collapse the architecture brief, research takeaways when a research pass ran, and the mission's first gate (or Decision 1 via `decisions`) into this one brief. Set the heading tag to `mission: <Scope>`, list decisive research takeaways and contradictions under `**Research:**` when a research pass ran, fold research verification depth into `**Confidence:**`, and put the mission gate call or Decision 1 in `**Ask:**`. Why: pairing architecture and research with a mission yields one owner-facing handback.

## Full report file

Write `<tmpdir>/architecture-review-<timestamp>.md` with these rules:

- Open with one bold line naming the repo, commit, and date, followed by the warning: **Do not use as source of truth.** Exploratory findings only; verify against current code before acting.
- Separate sections with bold labels and single blank lines so mobile spacing stays tight.
- Render the six sections in order: Coverage (including the test inventory summary), State machines, Invariants, Test suite, Deepening candidates, and Full recommended sequence.
- Lead with plain English and reserve paths, `file:line` evidence, and symbol names for tables and candidate blocks.
- Keep table cells short for phone readability and stick to the fixed audit columns.
- Keep plans at seam level; specs own implementation code.

## Vocabulary and specificity

Use these exact terms throughout: `module`, `interface`, `implementation`, `depth`, `deep`, `shallow`, `seam`, `adapter`, `leverage`, `locality`, `state`, `state machine`, `lifecycle`, `transition`, `invariant`, `test suite`, `test sweep`, `algorithmic logic`, `boundary IO`, and `integration flow`. Keep those terms for architecture vocabulary and use `component`, `service`, `unit`, `API`, and `boundary` for their literal code meanings so structural findings stay unambiguous.

Name the actual module and structural gain in every sentence (`locality: bugs concentrate in OrderIntake`) so every line depends on this repo's real structure.

## Coverage

Completeness table:

| Area | Lifecycles audited | Invariants audited | Not audited | Why |
| --- | --- | --- | --- | --- |

Follow with the test inventory summary from [TEST-POLICY.md](TEST-POLICY.md): category, count, files, keep or delete, replacements, and non-functional checks noted out of scope.

## State machines

One compact block per lifecycle:

- Bold title, strength (`strong`, `worth exploring`, or `speculative`), and `implicit` or `partly explicit`.
- Compact transition table for decision-bearing transitions, with `file:line` evidence.
- Two short before/after Mermaid `stateDiagram-v2` diagrams (dashed edges for unknown or unenforced transitions).
- One-sentence Problem and Recommended form naming the illegal states removed, illegal transitions rejected, and acceptance test category.
- One-line Interface change, the plan block, and Wins bullets (6 words max each).

## Invariants

Render one table using the [MODEL-AUDIT.md](MODEL-AUDIT.md) columns plus `Rank` (`impact / confidence / effort / risk`). Bold `none` under Current enforcement. Group by family when more than 8 rows exist, showing only families with findings. Place each invariant's plan block below the table.

## Test suite

When all tests fit the policy, write one line: `No tests outside the policy.`

When deletions exist, render one test sweep block: bold title, evidence, before/after counts (`120 -> 40`), one-sentence Problem and Solution, plan block with deletions grouped by module and replacements, and short Wins bullets.

## Deepening candidates

One block per candidate:

- Bold title with strength and dependency category (`in-process`, `local-substitutable`, `ports & adapters`, `mock`).
- `file:line` evidence.
- Two short before/after Mermaid diagrams (or one diagram with the broken step marked `✗`). Make each diagram self-explanatory; redraw any diagram that needs an explanatory paragraph.
- One-sentence Problem and Solution, one-line Interface change, one-line Deletion test, plan block, and Wins bullets (6 words max each).

## Plan block

Under each finding, render the action fields from the [candidate format](MODEL-AUDIT.md#candidate-format):

- **Files**: `path/a.ts`, `path/b.ts`
- **Steps**: seam-level steps
- **Tests deleted**: grouped by module with replacements, or `none`
- **Acceptance test**: `<category>: <test file>: <case>`, or `zero out-of-policy tests` for a test sweep
- **Unslop check**: `emil-unslop-code` clean on diff
- **Blocked by**: candidate IDs or `none`
- **Rank**: `impact / confidence / effort / risk (<why>)`

## Diagram patterns

Write all diagrams as fenced Mermaid blocks of 12 nodes max with short labels so they stay phone-readable. Use the smallest diagram that replaces prose; use a compact table for wider content.

- **`flowchart LR` / `sequenceDiagram`**: tangled call chains, dependency order, or multi-hop round trips. Quote edge labels in pipe form (`-->|"label"|`, `-.->|"leak"|`) so periods parse cleanly.
- **`stateDiagram-v2`**: lifecycles before and after; dashed edges for unknown or unenforced transitions.
- **Styling**: use Mermaid `classDef` for red leakage and dark deep modules, and repeat the meaning in the edge label or node text so color stays redundant.
- **Structure**: use subgraphs for module boundaries and call-tree collapse.
- **Size**: split into two before/after diagrams when one chart gets crowded.

## Full recommended sequence

Include every surviving candidate in the recommended plan. Ranking sets execution order so every valid finding has an ordered slot.

Open with an ordered list or Mermaid dependency chain in execution order, naming the first unblocked candidate as the starting point and placing every blocked candidate behind its blockers. Follow with a before/after interface sketch for the first step: entry points, invariants, ordering, error modes, and internals hidden behind the seam. Each candidate keeps its full plan block in its section above.
