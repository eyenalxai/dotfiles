# Issue tracker: Linear

Issues, specs, and tickets for this repo live in Linear. Pull requests live on GitHub.

Linear team: Nizam (NIZAM)

Load the `rata` skill with the Skill tool before the first Linear operation, and follow the `rata` skill for every Linear read and write. This file records repo conventions only; the `rata` skill owns the Linear interface.

## Conventions

- **One record per mission**: the work item issue is the mission document. Create or claim it after the first gate; a wayfinder map is created when the fog path starts and becomes the record. Never create a separate `Mission:` issue. Update the record at gates, handoffs, scope changes, or to fix a false record, not after each decision. Why: a second issue duplicates the work, and per-decision updates bury the current state.
- **Neutral language**: never reproduce the user's words, mention the user, or name who decided in an issue, comment, or PR. State decisions in neutral, general language. Why: a quote or a name turns one message into durable text the next session can read as authority.
- **Current state only**: no prior attempts, prior sessions, prior issues, prior missions, or earlier versions in the record. Why: history invites the next session to reopen a settled decision.
- **Specs and tickets**: a spec is a Linear issue; its tickets are its child issues. Wire blocking edges between tickets. Add the `Ready For Agent` label to tickets unless instructed otherwise. Close a finished spec with a comment that points at the result.
- **Publishing and fetching**: when a skill says publish to the issue tracker, create a Linear issue. When it says fetch the relevant ticket, read it from Linear. Load the `rata` skill for both.
- **Labels**: use the exact names and colors in `docs/agents/triage-labels.md`. A wayfinder map is one Linear issue labeled `Map`; each child ticket carries one of `Research`, `Prototype`, `Grilling`, or `Task` and no other labels.
- **Wayfinding operations**: use native blocking edges for map children. Claim a ticket by assigning it before work starts. Resolve it with a comment, close it, and add a one-line context pointer to the map's Decisions so far.
- **Priorities**: urgent breaks production or blocks a release; high blocks other work; medium is the fallback; low is nice-to-have.

## Pull requests

Pull requests live on GitHub. Link each PR to its Linear issue from the branch name, PR title, or PR body, and close the issue with a closing word such as `Closes <issue-key>` when the PR completes it. Use `Refs <issue-key>` when the issue stays open. Keep one issue per PR; when a PR spans issues, name each one after `Closes`.

Use stacked PRs when work has dependent tickets or separable layers, such as an enabling refactor before a behavior change; keep a cohesive edit as one PR targeting `main`. Base the bottom PR on `main` (or the mission's base commit) and each layer above on the branch beneath it so every PR shows only its own diff. Merge bottom-up. After each merge, retarget the next PR to `main`, rebase it onto `origin/main`, and rebase each layer above onto the updated branch beneath it. Keep each base branch until every PR stacked on it merges, because GitHub closes PRs whose base branch is deleted.
