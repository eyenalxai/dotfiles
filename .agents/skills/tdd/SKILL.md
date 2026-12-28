---
name: tdd
description: Test-driven development. Use when the owner wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests.
---

# Test-driven development

Strict vertical red-to-green loop. Consult this before and during every cycle; checking test quality after writing code cannot fix a wrong seam or tautological assertion.

## When to run

```text
Does this change have an approved code seam (spec Testing Decisions, ticket criteria, or gate)?
├── No (prose/markdown only) -> Skip TDD; verify against the repo's writing standard.
├── Missing or ambiguous     -> Stop and ask; never invent a seam.
└── Yes                      -> Run the red-green loop at that seam.
```

Match test names to codebase concepts. See [tests.md](tests.md) for concrete good/bad pairs and [mocking.md](mocking.md) for boundary mocking rules. If the seam's interface shape itself is unclear, load `api-design` (and `codebase-design` for seam and depth terms).

## What makes a test worth keeping

Code can change entirely; tests should not. Tests exercise **public behavior through the approved seam**, never internal structure.

Reject three anti-patterns on sight:
- **Implementation-coupled:** mocks internal collaborators, calls private methods, or asserts on side channels (querying a DB directly instead of calling the interface). Breaks on internal refactors.
- **Tautological:** recomputes the expected value with the same formula as the code (`expect(add(a, b)).toBe(a + b)` or hand-mirrored snapshots). Expected values must come from independent literals, worked examples, or the spec.
- **Horizontal slicing:** writing all tests first, then all code. Bulk tests lock in imagined structure before you understand the behavior.

## The loop

Work in **vertical slices**, one behavior at a time:

1. **Red.** Write one failing test at the approved seam for the next slice of behavior. Run it and confirm it fails for the right reason (a check you have never seen fail proves nothing).
2. **Green.** Write the smallest implementation that makes that test pass. Do not anticipate later tests or add speculative abstractions.
3. **Repeat** for each vertical slice until every acceptance criterion is green.
4. **Leave refactoring for review.** Do not mix refactoring into a red-green cycle; mixing behavior and structure changes hides which one broke a test. Structural cleanup happens via `simplify` and `code-review`.
