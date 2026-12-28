# Logic prototype

One self-contained HTML file (plain HTML/CSS/JS, no bundler, framework, or server) that anyone can double-click and poke to feel **business logic, state transitions, or data shape**. If the question is about appearance, use [UI.md](UI.md).

## Process

1. **State the question visibly.** Write the state model and the exact question in a short intro paragraph at the top of the page (not hidden in a code comment) so it stays checkable async.
2. **Isolate the logic in a pure, liftable `<script>` module.** Choose the shape that fits the question (reducer, state machine, pure functions, or stateful module) and keep it completely DOM-free (no `document`, no button handlers inside it). The HTML page is throwaway; the pure module lifts into real code once validated.
3. **Build the shareable HTML shell** in **domain language** (for non-developers, not code identifiers), restrained layout with one accent color and no gimmicks:
   - **Title + question intro** (from step 1).
   - **Current state panel:** readable labeled fields (not raw JSON), re-rendered after every click with visible deltas.
   - **Free-play buttons:** one button per action, always clickable in any order.
   - **Guided walkthrough tabs:** ordered clickable step buttons for concrete scenarios (happy path, awkward edge case, attempted illegal transition), each resetting to a deterministic initial state when selected.
4. **Hand over, iterate, and capture.** Let the owner click through and add scenarios or actions as bugs in the idea surface. Once answered, lift the validated pure module into real code and archive the HTML file on the throwaway branch per [SKILL.md](SKILL.md). Never ship the HTML shell to production.
