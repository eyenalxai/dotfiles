---
name: codebase-design
description: Shared vocabulary, dependency-category seam strategy, and parallel DESIGN-IT-TWICE comparisons for designing deep modules.
---

# Codebase design

Shared vocabulary and seam strategy for **deep modules**: substantial behavior hidden behind a small interface, at a clean seam, tested through that interface. Load `api-design` first for the six design lenses; use this skill for deep-module terms, dependency-category seams, and parallel interface comparisons. Never apply it to naming or style debates.

## Vocabulary

- **Module**: anything with an interface and an implementation (function, class, package, or vertical slice).
- **Interface**: everything a caller must know to use the module correctly: types, invariants, ordering rules, error modes, config, and performance traits.
- **Implementation**: code hidden inside a module. Distinct from **Adapter**: a concrete implementation filling a role at a seam.
- **Depth**: leverage at the interface (behavior a caller or test exercises per unit of interface learned), **not** raw line-count ratio. Deep = small interface, big hidden behavior.
- **Seam** *(Michael Feathers)*: the place where behavior can be swapped without editing call sites; where a module's interface lives.
- **Leverage / Locality**: caller payoff (one implementation serving N callers and M tests) and maintainer payoff (fix once, fixed everywhere).

## Core principles

- **Depth belongs to the interface, not the internals.** Keep internal seams private; an exposed internal seam becomes a caller obligation.
- **The deletion test.** Imagine deleting the module. If complexity disappears, it was a shallow pass-through (delete it). If complexity spills across N callers, it earns its keep.
- **The interface is the test surface.** Tests cross the same seam callers cross. Replace old shallow unit tests once interface tests exist so internal refactors never break tests.
- **One adapter means a hypothetical seam; two adapters mean a real one.** Skip the port indirection until something genuinely varies across it (typically production and test).

## Dependency categories

Classify a candidate's dependencies before picking a seam and test strategy:

| Category | Examples | Seam and test strategy |
| --- | --- | --- |
| **In-process** | Pure logic, in-memory state, no I/O | Merge and test directly through the interface; no adapter needed |
| **Local-substitutable** | Postgres via PGLite, in-memory filesystem | Deepen behind the stand-in; keep the seam internal with no external port |
| **Remote but owned** | Internal microservices, queues, RPCs | Define a **port** at the seam; inject transport adapter in prod, in-memory adapter in tests |
| **True external** | Third-party APIs (Stripe, Twilio) | Inject an external port; supply a mock adapter in tests |

## Companion references

- **Survey a repo for candidates:** [improve-codebase-architecture](../improve-codebase-architecture/SKILL.md)
- **Compare competing interfaces in parallel:** [DESIGN-IT-TWICE.md](DESIGN-IT-TWICE.md)
