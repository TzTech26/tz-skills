# Fundamentals

The numbers to fill the token block with. Sources: NN/g, WCAG 2.2, Refactoring UI (via published notes),
Butterick's Practical Typography, Radix, Material, Okabe-Ito.

## Hierarchy

- Rank every element; the most important is the largest or highest-contrast. At most about 2 large elements and
  3 text sizes per view (body 14-16px, subheads 18-22px, headings up to about 32px in apps; more on marketing).
- Weight and colour do more than size and do not move the layout. De-emphasize secondary text (smaller, muted)
  rather than shouting the primary.
- Hierarchy must survive in grayscale: value and saturation contrast, not hue alone.
- Buttons: one filled primary per view or section; secondary outlined or tonal; tertiary text; destructive red
  filled only at the confirm step.

## Spacing and alignment

- Scale: 4, 8, 12, 16, 24, 32, 40, 48, 64 (neighbors at least about 25% apart). Nothing off-scale except 0 and
  1px hairlines.
- Proximity: space inside a group is smaller than between groups (8 inside, 24 between is a good start). Headings
  sit closer to what they introduce than to what came before.
- Matching components have identical padding. Start with too much whitespace and remove it.
- Left edges snap to a few columns; near-misses (1-7px) look like mistakes.

## Typography

- 4-6 sizes per screen from a hand-picked scale (12 14 16 18 20 24 30 36 48 60 72), 2-3 weights (regular and
  semibold cover most needs), at most 2 families plus a mono for code or data.
- Body lines 45-75 characters (`max-width: 65ch`); line height about 1.5 for body, tighter (1.1-1.25) for large
  headings, looser for small text. All caps gets about +0.05em tracking and is for short labels only.
- Pair on one axis of contrast (serif display with sans text, or a geometric display with a humanist text).
  System fonts suit dense tools; marketing pages, headings and game titles deserve a chosen face.
- Tabular figures (`font-variant-numeric: tabular-nums`) for counters, prices, tables and timers.
- Licences: most Google Fonts are SIL OFL 1.1 (bundling in apps and games is fine; selling the font alone is not).

## Colour

- Build each hue as a ramp by varying lightness only (OKLCH: keep chroma and hue, step L from about 0.97 to
  0.25, lower chroma at the ends to stay in gamut).
- Neutrals: 8-10 steps tinted slightly toward the accent hue; never pure `#000` text on pure `#fff`.
- About 60% neutral, 30% secondary surface, 10% accent. The accent marks the primary action, selection and one
  key figure.
- Semantic colours (success green, warning amber, error red) only on status elements, never as decoration, and
  never as the only signal (add an icon or text).
- Contrast: text 4.5:1, large text (24px, or 18.5px bold) 3:1, borders/icons/focus rings/chart marks 3:1; no
  rounding (4.49 fails).
- Grey text on a coloured surface looks dirty; use a tint of the surface's hue instead.
- Dark mode: surface about `#121212` or a tinted equivalent, accents desaturated, higher elevation = lighter
  surface, no glows.

## Depth

- Pick one separation method per context: background step (sections), hairline (dense lists and tables), shadow
  (floating layers only).
- Shadow scale of 3-5 levels, y-offset only, blur about 2x offset, 4-12% opacity of a tinted near-black, often a
  tight contact shadow plus a soft ambient one. Flag anything over 25% opacity or coloured.

## Shape

- Controls radius r, containers about 2r, full only for pills (tags, chips, toggles, counters). At most three
  non-pill radii.
- Nested corners: inner = outer - (padding + border), not below 0.
- Radius sets tone: 0-4px formal or technical, 8-12px neutral, 16px+ casual or playful. Choose for the brief.

## Icons

- One family, one stroke width, 16px inline and in buttons, 20-24px standalone; switch to solid below 16px.
- Licences: Lucide ISC; Tabler, Phosphor, Heroicons MIT; Material Symbols Apache-2.0 (check each repo before
  shipping).
- Icon-only buttons need an accessible name and a tooltip; navigation icons get labels.

## Charts

- One highlight colour against greys for "the line that matters"; Okabe-Ito for real categories; pair colour
  with shape or dash; label directly; 6-8 categories at most before grouping into Other.

## Motion

- Durations: about 100 ms for small feedback, 200-300 ms for panels and dialogs, 400 ms at most for large moves.
  Exits shorter than entrances.
- Easing: ease-out (decelerate) to enter, ease-in (accelerate) to exit; never linear for movement (fine for
  opacity and spinners). Material curves: standard `cubic-bezier(0.2, 0, 0, 1)`, decelerate `(0, 0, 0, 1)`,
  accelerate `(0.3, 0, 1, 1)`.
- Respect `prefers-reduced-motion`: swap movement for fades. Anything that moves on its own for more than 5
  seconds beside content needs a pause control (WCAG 2.2.2).
- Animate transform and opacity, not width, height, top, left or large blurs.

## Copy

- Buttons: verb plus object ("Save changes", "Book a cut"), at most about 4 words. Labels 1-3 words. Headings
  say what the section gives.
- No invented numbers, no three-adjective taglines, no filler verbs. Paragraphs of 2-3 sentences on marketing
  pages.

## Character

- One or two signature details drawn from the subject, repeated consistently. Real photos of the real thing beat
  illustration, which beats stock, which beats abstract blobs.
- Grain or texture at 3-6% opacity, kept off text, contrast re-checked with it in place.
