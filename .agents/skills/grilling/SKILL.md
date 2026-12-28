---
name: grilling
description: Build a verified fact base via read-only subagents and walk the owner through the open design tree until shared understanding is confirmed, using the decisions skill for every question.
---

# Grilling

Interview the owner until you reach shared understanding. Model the problem as a **design tree**: every settled decision unlocks dependent decisions below it.

Load `decisions` with the Skill tool before asking question 1. `decisions` owns message pacing and formatting; do not restate or override its format.

## 1. Build the fact base before question 1

Finding **facts** is your job, never the owner's. The **decisions** are the owner's: put each to them and wait.

Before asking anything, launch a fresh read-only subagent (or load `research` when unknowns span multiple domains, dependencies, or files) to build two compact pointer inventories, and **wait for every search to finish before asking question 1**:

1. **Surface inventory**: existing screens, routes, commands, files, modules, or APIs touching the request, with paths or URLs.
2. **Prior-decisions inventory**: decisions already settled in the mission record, tracker, or referenced sessions, plus rejected options and why.

If a factual question comes up mid-grill, look it up via a fresh read-only subagent (or single-file read for one known symbol) instead of asking the owner.

## 2. Walk the frontier

The **frontier** is every open decision whose prerequisites are already settled. Hold back any decision that depends on an unanswered call.

- Present the frontier **strictly one decision per message** via `decisions` (order simplest to biggest, or most load-bearing first when one call prunes the rest of the tree). Word each call so a quick `"yes"` accepts your pick.
- Keep a running ledger in working context (Settled, Rejected, Open). Never write the interview ledger to the tracker before a gate.
- **Never re-offer a rejected option.** Keep it in Rejected with its reason so it stays dead.
- **Never relabel an owner decision as engineering.** Record owner calls as settled; label only your own defaults `engineering` so owner decisions stay visible at the gate.
- **Handle "I don't care" honestly.** Record `owner: no preference` with the safe default and why; permission to pick is not an owner mandate.
- **Load specialist skills when relevant:** `api-design` for module or interface shape; `first-principles` when a claimed tool, API, or library limit blocks a branch.

## 3. Finish

The grill ends when the frontier is empty, every fact is looked up, and nothing remains silently assumed. Stop and wait for the owner to confirm shared understanding in their own words before acting. Never quote conversation words or name who decided in any durable artifact.
