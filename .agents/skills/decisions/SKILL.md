---
name: decisions
description: "Walk the user through open decisions strictly one per message in plain Markdown: pick at the top, spaced prose, concrete visuals, no question widgets or trigger boilerplate."
---

# Decisions

Walk the user through open decisions **strictly one per message** so they build the mental model fast and answer in their own words (often by voice, on desktop or phone).

Use `catch-up` for a status summary before making calls. When the decision is about a PR, stack, or branch to review or merge, load `pr-brief` first.

## The loop

1. **Order simplest to biggest** (or most load-bearing / time-sensitive first when one call prunes the rest of the tree).
2. **Send one decision per message.** Never bundle two unrelated calls into one turn.
3. **Act on the answer right away.** Confirm what changed in one short line, then move to the next open decision.
4. **Never re-ask** a settled decision, and never use a multiple-choice question widget.

## The shape

1. **Spacious three-line opener** (blank lines between each):
   - `*Decision N of M*` (omit when only one decision is open)
   - `**<Plain-English title>**`
   - `*My pick: **<Choice>***`
2. **Short connected paragraphs** separated by blank lines, written the way a teammate explains a call out loud. No robotic `Today:` / `Proposed:` / `Risk:` form fields.
3. **Show the real thing whenever seeing beats reading:** a concrete example from the user's problem, a compact Mermaid diagram, a 2 to 3 column comparison table, a type/interface shape, or a call graph. Keep prose and visual complementary; never repeat in text what the visual already shows.
4. **Name the hinge and reversibility naturally:** state the one tipping point that flips the choice (*"Only pick B if you need X"*) and whether it is two-way (cheap to revert) or one-way (hard to undo).
5. **End naturally.** Ask one plain question, or stop when the choice is obvious. Never append robotic `Say "1" or "2"` trigger boilerplate.

### Example

````markdown
*Decision 2 of 2*

**Ship the memory watchdog in dry-run mode first?**

*My pick: **Dry-run for 48h***

Last night two Python jobs inside an agent session spiked to 46 GB and froze the workstation. The watchdog tracks memory by process subtree and only watches processes spawned inside an agent's shell, so it can never touch the agent server itself.

```mermaid
flowchart LR
  A[agent shell] --> B[agent subtree]
  B -->|footprint > cap| C{mode}
  C -->|dry-run| D[log only]
  C -->|live| E[SIGTERM then SIGKILL]
```

Running dry-run first confirms it catches real spikes without false positives, and it is a two-way door since nothing gets killed until you flip live mode on. Only go straight to live if another overnight freeze is unacceptable tonight.

Start with dry-run, go straight to live, or leave it parked?
````

## Desktop and phone Markdown rules

- **Plain Markdown only.** No custom UI blocks, no question widgets, no `###` headings, no `---` rules, no emoji bullets, no em dashes, and no `>` blockquotes (except verbatim quotes from a person).
- **Never start a line with `#123`** (mobile renderers parse it as a heading; write `PR #123`). Never double-wrap inline code backticks.
- **Plain English everywhere.** Translate PR numbers, hashes, flags, and internal symbols into what changes for the user so they can answer cold.
