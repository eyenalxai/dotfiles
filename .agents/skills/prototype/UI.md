# UI prototype

Generate **radically different UI variations** on one route, switchable via a `?variant=` param and a floating bottom bar. If the question is about logic or state rather than appearance, use [LOGIC.md](LOGIC.md).

## Host route (two sub-shapes)

A prototype is easier to judge against real app chrome, data, and density than in an empty vacuum:

- **Sub-shape A (default, existing page):** render variants inside the existing route gated by `?variant=`, keeping existing data fetching, params, and auth above the switcher. Use this whenever any existing page can host the surface (including new sections, cards, or flow steps).
- **Sub-shape B (last resort, new page):** only when no existing page can host it. Add one throwaway route under the project's existing routing convention (include `prototype` in the path or filename so a stray merge stands out; never invent top-level structure) using the same `?variant=` pattern.

## Process

1. **State the question and pick N.** Default to **3 variants** (cap at 5). Put the one-line plan in a top-of-file comment so the question stays checkable later.
2. **Generate structurally different variants.** Export clear components (`VariantA`, `VariantB`, `VariantC`) using the project's styling/component system and real page data. Variants must disagree on layout, hierarchy, and primary affordance, not colors or copy; three tweaked card grids are wallpaper, not a UI prototype. Do not share a `<Layout>` wrapper across variants (each variant owns its layout), and stub mutations instead of hitting real backends.
3. **Wire the switcher.** Read `?variant=` (default `A`) above the variant components and render one shared floating bottom bar (`PrototypeSwitcher`) located in shared UI:
   - Fixed bottom-center pill, visually distinct from page UI, gated to non-production builds (`NODE_ENV !== 'production'` or equivalent).
   - Shows previous arrow, current key + exported variant name (`B (Sidebar layout)`), and next arrow (wrapping around).
   - Updates the URL via the framework router (`router.replace` / `navigate`) so links are reload-stable; binds `←`/`→` keys while ignoring focused `<input>`, `<textarea>`, or `[contenteditable]`.
4. **Hand over and clean up.** Share the URL and `?variant=` keys. Once a variant wins, rewrite it cleanly into production code (never promote throwaway prototype code directly) and archive all variants plus the switcher on a throwaway branch per [SKILL.md](SKILL.md):
   - **Sub-shape A:** fold the winner into the host page; drop losing variants and the switcher from `main`.
   - **Sub-shape B:** promote the winner to a real route; drop the throwaway route and switcher from `main`.
