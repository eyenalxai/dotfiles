---
name: grilling
description: Build a verified fact base and walk the owner through the open design tree until shared understanding is confirmed, using the decisions skill for every question.
---

# Grilling

Interview the owner until you share the same understanding. Model the problem as a **design tree**: every settled decision unlocks the dependent decisions below it.

Load `decisions` with the Skill tool before asking the first question. `decisions` owns how every question is paced and formatted.

## 1. Build the fact base before question 1

Before asking anything, build two inventories from the codebase, mission record, tracker, and earlier rounds:

1. **Surface inventory**: existing screens, routes, commands, files, modules, or APIs that touch the request, with paths or URLs.
2. **Prior-decisions inventory**: decisions already settled in this mission or referenced sessions, with sources, plus any rejected options and why.

Asking the owner about a surface that already exists wastes their time and produces questions built on wrong assumptions. When the search is large or facts are missing, load `research` (which uses `swarm`) and **wait for every search to finish before asking any question**. If a factual question comes up mid-grill and the codebase or primary sources can answer it, look it up instead of asking the owner.

## 2. Walk the decision frontier with `decisions`

The **question frontier** is every open decision whose prerequisites are already settled. Hold back any decision that depends on an unanswered decision.

Present the frontier **strictly one decision per message**, following `decisions` rules:

- Order simplest to biggest, or most load-bearing first when one call prunes the rest of the tree.
- Follow `decisions` formatting verbatim: `*Decision N of M*` opener, bold plain-English title, `*My pick: **<Choice>***`, connected prose with blank lines, concrete visual or code example when seeing beats reading, hinge and reversibility, plain Markdown only (no question widgets, no `###` headings, no `---` rules, no trigger boilerplate).
- Track a running ledger in your working context (Settled, Rejected, Open). Never write the interview ledger to the tracker before a gate; the record holds settled decisions, not transcripts.
- Act on each settled answer right away, confirm what changed in one short line, and move immediately to the next open decision on the frontier.

## 3. Rules

- **Never re-offer a rejected option.** Keep it in the Rejected list with its reason so it stays dead.
- **Never ask for a findable fact.** Look it up and fold it into the decision context.
- **Never relabel an owner decision as engineering.** If the owner decided it, record it as settled. Label only your own defaults `engineering` so owner decisions stay visible at the gate.
- **Handle "I don't care" honestly.** Record `owner: no preference` and state the safe default with its reason. Permission to pick is not an owner mandate.
- **Delegate to workflow skills when relevant.** Load `api-design` when settling a module or API interface; load `first-principles` when a claimed tool, API, or library limitation blocks a branch.

## 4. Finish

The grill ends when the question frontier is empty and no assumption remains unstated. Stop and wait for the owner to confirm shared understanding in their own words before acting. Do not demand a magic phrase; if confirmation is ambiguous, ask. Never quote the owner's words or name who decided in any durable artifact.

When the owner challenges a finding, a recommendation, or a fact, load `pushback` before you reply.
