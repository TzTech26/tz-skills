# The 18 tells

Each tell is a default that costs a generator nothing to produce. The fix is nearly always the same move: keep
one instance where it means something, remove the rest, and put the richness into content instead of chrome.
Treat counts as the signal; one instance is rarely a problem.

Web detection uses CSS and Tailwind names; Roblox detection uses GUI objects. `scripts/slop-scan.mjs` and
`scripts/UiScan.luau` automate the checks marked (auto).

## 1. Gradient and glow buttons

- **Why it reads as slop:** effects on the chrome instead of the content; the purple-to-blue (or pink) gradient
  at 135 degrees is the single most repeated generated look.
- **Detect (auto):** `linear-gradient` or `bg-gradient-to-*` on buttons; coloured `box-shadow` with large blur.
  Roblox: `UIGradient` under buttons, bright `UIStroke` or a glow ImageLabel behind them.
- **Instead:** flat accent fill for the one primary button; a gradient, if any, is a small tone shift inside one
  hue (5-10% lightness). No coloured glows.
- **Fine when:** the gradient is the brand mark itself; in games, one limited-time offer or the single main
  call to action ("Play", "Claim").

## 2. Emoji as icons

- **Why:** emoji render differently on every platform, clash in style and weight, and read as placeholders.
- **Detect (auto):** emoji code points in labels, nav items, headings, badges ("Beta 🚀"); Roblox: emoji in
  `Text`.
- **Instead:** one icon set, one size per context (16px inline, 20-24px standalone), one stroke weight, icon
  colour = the text colour of its role. Delete icons that add nothing.
- **Fine when:** the emoji is user content (chat, reactions), not interface.

## 3. Heavy shadows

- **Detect (auto):** blur 24px or more, opacity above about 20%, `shadow-xl`/`2xl`, the same big shadow under
  every card, a thin border plus a wide shadow on one element.
- **Instead:** shadows only on things that float (menus, dialogs, popovers, a dragged item): y-offset only,
  blur about twice the offset, 4-12% opacity, neutral colour. Static surfaces separate by a background step or
  a hairline. Dark themes: lighter surfaces, no shadows.

## 4. Boring layouts

- **Detect:** most text centered; a hero that is headline + paragraph + two buttons, centered; three or more
  sections in a row with the same heading-paragraph-button shape; three equal cards with an icon on top; a
  1-2-3 steps row that is not a real sequence; a stat banner row.
- **Instead:** left-aligned text for anything longer than a line; an asymmetric split (content plus a real
  visual taking half or more); unequal columns (7+5, 8+4); vary section rhythm by importance. For apps: the
  layout follows the task (list-detail, canvas plus inspector), not a landing-page stack.
- **Note:** swapping to another trend (bento everywhere) is not a fix.

## 5. Verbose and dense

- **Detect:** helper text that repeats its label; subheadings that restate the heading; round or unverifiable
  numbers ("+40% faster", "10,000+ users", "98% accuracy"); several equal-weight stat chips; "Learn more" and
  "Get started" three times; filler words (empower, unlock, seamless, leverage).
- **Detect (auto, Roblox `wordy`):** a label with more than two sentences or 160 characters. Also, by reading: a
  description whose first sentence already answers the question, followed by how it works, a second wording of
  the same thing, or a reassurance nobody asked for. The extra part is often only a tail: a clause after a comma,
  or a one-word sentence for drama.
- **Instead:** delete what the user does not need to act; one key figure with its comparison ("vs last month");
  real data or clearly sample data, never invented claims; progressive disclosure for detail.
- **Example (graphics setting):** a three-sentence description explained that Auto picks a preset and adjusts
  it, then explained how dynamic resolution trades pixels for frame rate, then added that the setting is saved
  per device. The first half of the first sentence was the whole job: "Picks the best preset for this device
  and adjusts it as you play." The rest repeated it or stated what players already assume.
- **Example (tails, one game):** "Shadows restart their run. Harder." is done after "run." "Shadow looping mode,
  where your shadows never stop" is done after "mode". "Leaderboards for every level" keeps its ending, because
  "for every level" is a fact.
- **Fine when:** a confirm dialog for something that cannot be undone, or a rule the player must know to play
  (one sentence each).

## 6. Cards in cards

- **Detect (auto, Roblox):** a rounded, bordered or shadowed container inside another; more than about six
  bordered containers on one screen; a settings list where every row is its own card.
- **Instead:** group with spacing, dividers or one background tint. Cards only for independent repeated objects
  (products, files, players). If nesting is unavoidable, inner radius = outer radius - padding.

## 7. Glassmorphism

- **Why:** text over a translucent panel inherits whatever is behind it, so contrast fails unpredictably.
- **Detect (auto):** `backdrop-filter` / `backdrop-blur`, 3+ uses; translucent white panels over gradients.
  Roblox: semi-transparent panels over a busy 3D scene with no plate behind text.
- **Instead:** opaque surfaces. At most one glass element (a sticky bar over imagery), contrast checked against
  every background it can sit over, with a solid fallback.
- **Fine when:** system materials (visionOS, Windows Mica) or a sci-fi game whose art calls for it.

## 8. Rounded everything

- **Detect (auto):** one radius on every component, or pills on panels and inputs; more than three distinct
  radii. Roblox: `UICorner` Scale 0.5+ (a pill) on panels.
- **Instead:** a radius system from the brief: controls r, containers about 2r, pills only for tags, chips and
  counters. Sharp (0-2px) is a valid choice for editorial, technical or premium looks; apply it everywhere.

## 9. Inconsistent spacing

- **Detect (auto, web):** spacing values off the 4px scale; matching components with different padding; text
  touching container edges; near-miss alignments (edges 1-7px apart). Its twin: identical padding on
  everything, so nothing groups.
- **Instead:** one scale (4 8 12 16 24 32 48 64); inside a group smaller than between groups (at least 1.5x);
  more space above a heading than below it; every container gets padding.

## 10. Basic fonts

- **Detect (auto):** Inter, Roboto, Arial, Open Sans, Helvetica or system-ui as both heading and body; the
  newer generated defaults (Geist, Space Grotesk, Instrument Serif); a serif italic accent word inside a sans
  headline; monospace on labels outside code. Roblox: `Legacy`, `Arial`, `SourceSans` or no FontFace set.
- **Instead:** a face chosen for the brief: one display face with character and one readable text face, or a
  single superfamily used with discipline. System fonts are right for dense tools; brand moments need a
  choice. Tabular figures for numbers that change.

## 11. No visual hierarchy

- **Detect:** three or more buttons with the same fill, weight and size; two equal calls to action side by side;
  everything bold.
- **Instead:** one filled primary, one outlined secondary at most, the rest as text buttons. The blur test
  (review.md) must land on the intended primary.

## 12. Default chart-library colors

- **Detect:** the library's stock series colours (Chart.js `#36A2EB`/`#FF6384` family, unstyled Recharts or
  Matplotlib defaults), a rainbow of equal series, decorative sparklines with no values.
- **Instead:** greys for context series and the accent for the one that matters; for real categories, an
  accessible set (Okabe-Ito: `#E69F00 #56B4E9 #009E73 #F0E442 #0072B2 #D55E00 #CC79A7`); direct labels on
  the lines instead of a legend; marks at 3:1 contrast.

## 13. Purple/indigo or muted amber/beige

- **Why:** Tailwind UI's indigo buttons filled the code models learned from; "AI beige" and cream-plus-terracotta
  are the second wave.
- **Detect (auto):** indigo/violet/purple utility classes or hex (`#6366f1`, `#4f46e5`, `#8b5cf6`, `#a855f7`),
  purple-to-pink gradients, beige page plus muted amber accent, pure `#000`/`#fff` backgrounds.
- **Instead:** an accent taken from the subject (the logo, the product, the game's art), a neutral ramp tinted
  toward it, and the accent kept to about 10% of the screen. Purple is fine when it is the brand.

## 14. Decorative gradient orbs

- **Detect (auto):** absolutely positioned, heavily blurred (`blur` 40px+ / `blur-3xl`) round shapes with
  saturated colour behind content.
- **Instead:** delete them. Put the visual weight into one real thing: a product shot, a photo of the place, a
  chart with real data, the game's own art.

## 15. No organic or textured shapes

- **What it means:** everything is a perfect rounded rectangle on a flat fill, so nothing feels made by hand or
  tied to its subject.
- **Instead:** one signature element drawn from the subject (a torn ticket edge, a hand-drawn underline, a
  stamp, a chalk texture, the game's material), real photography or illustration in one style, a subtle grain
  (3-6% opacity, off text). One idea, used consistently; do not stack textures.

## 16. Side borders on everything

- **Detect (auto):** a 3px+ coloured border on one side only (`border-l-4`), on 3+ elements; Roblox: thin
  coloured Frames along the left edge of rows.
- **Instead:** a full hairline, a background tint, an icon plus text, or nothing. Keep a side border for one
  real callout type (a warning in long-form docs) if at all.

## 17. Weird floating animations

- **Detect (auto):** `animate-bounce|pulse|ping` on non-live items, `infinite` keyframes, scroll fade-up on every
  section, hover lift on every card, `transition-all`. Roblox: tweens with `RepeatCount = -1` and `Reverses`
  bobbing buttons or panels.
- **Instead:** motion only on events: press (scale about 0.96, 80-150 ms), open (fade plus small rise, 150-250
  ms), reward (one pop, then stop). One easing family. Respect reduced motion.
- **Fine when (games):** a claimable reward or "new" badge pulses until acknowledged, then stops.

## 18. Neon on dark

- **Detect (auto):** near-black background with several saturated glows or glowing borders; cyan or magenta text
  on black; low-contrast grey body text on permanent dark mode.
- **Instead:** dark grey surfaces (not pure black), desaturated accents, elevation by lighter surfaces, hairline
  borders at 6-10% of the text colour, one restrained accent.
- **Fine when (games):** glow marks the top rarity tier or the single active objective.

## Sources

Krebs' measurement of about 1,500 Show HN sites (22% hit four or more of these tells), Pixelslop's pattern
catalog, Impeccable (Apache-2.0), Unslop (CC BY 4.0), Anthropic's frontend-design skill, Canatselis' "Spot the
Slop", NN/g on glassmorphism, Okabe-Ito. Full list with licenses in the repository's `SOURCES.md`.
