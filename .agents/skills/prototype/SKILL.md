---
name: prototype
description: Build a throwaway prototype to answer a design question. Use when the owner wants to sanity-check whether a state model or logic feels right, or explore what a UI looks like.
---

# Prototype

Build throwaway code that answers one concrete design question fast.

## 1. Pick a branch

```text
What question is the prototype answering?
├── "Does this logic or state model feel right?" -> Read LOGIC.md (single shareable HTML file with free-play controls + guided walkthroughs)
└── "What does this UI look like?"              -> Read UI.md (distinct variations on one route, switchable via ?variant= + floating bottom bar)
```

If ambiguous and the owner is unavailable, match surrounding code (backend module -> `LOGIC.md`; page/component -> `UI.md`) and state the assumption at the top.

## 2. Rules for both branches

1. **Unmistakably throwaway.** Place near the module or page it prototypes (following existing routing conventions; never invent top-level structure) and name it clearly as a prototype so it never slips into production.
2. **One command or double-click to run.** UI starts via one existing task-runner command; logic opens as one standalone HTML file. Friction keeps prototypes unrun.
3. **In-memory state only.** Use a scratch DB or file named `PROTOTYPE-wipe-me` only when persistence is part of the question.
4. **Skip polish.** Zero tests, zero abstractions, zero generalization beyond the question. A prototype that needs tests is no longer a prototype.
5. **Always render full state.** Display the relevant state directly after every action or variant switch so the owner judges without guessing.
6. **Capture the verdict and archive.** Fold only the validated decision into real code or specs. Commit the full prototype to a throwaway branch (never `main`) and link that branch plus the verdict on the implementation issue.
