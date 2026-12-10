# Screenshot review

Run after every build pass, on screenshots at the smallest and largest target size. Write one line per item:
pass, or what is wrong and where. A quiet scanner is not a pass; this list is.

## Two quick tests

- **Blur test:** blur the screenshot (about 20 px). The thing that still stands out must be the intended primary
  (headline or main action), not a badge, an image or a decoration. At about 5 px the intended groups should
  still read as groups.
- **Grayscale test:** remove colour. If the primary action no longer stands out, hierarchy depends on hue alone.

How to run them:
- Web (Playwright): before the screenshot, inject `html{filter:blur(20px)}` or `html{filter:grayscale(1)}` with
  `page.addStyleTag`, take the shot, remove the tag.
- Images (Node with sharp): `sharp(png).blur(20)` or `.grayscale()`.
- Roblox: no built-in filter covers GUI. Look at the capture at small size (squint) and judge value contrast by
  eye; use `scripts/UiScan.luau` for the measurable parts. For alignment, print `AbsolutePosition` and
  `AbsoluteSize` of matching children across rows (label X, icon X, vertical centers) and compare the numbers.

## Checklist

1. **Primary:** one filled primary action per view; secondary and tertiary visibly quieter.
2. **Type:** at most 6 sizes, 3 weights, 2 families; body lines 45-75 characters; no default font.
3. **Spacing:** values on the scale; inside a group smaller than between groups; matching components padded the
   same; nothing touching an edge.
4. **Alignment:** left edges on a few columns, no near-misses.
5. **Colour:** at most 3 saturated hues outside images and charts; semantic colours only on status; neutrals
   tinted; accent about 10% of the screen.
6. **Contrast:** text 4.5:1 (large 3:1); borders, icons, focus rings 3:1.
7. **Depth:** one separation method per element; shadows only on floating layers; no coloured glows.
8. **Shape:** at most 3 non-pill radii; nested corners concentric; pills only on chips, tags, counters.
9. **Icons:** one family, one stroke, labelled; no emoji in the interface.
10. **States:** hover, focus (visible), pressed, disabled; empty, loading and error states for data.
11. **Motion:** 500 ms or less, eased, only on events, reduced motion respected, nothing idle-looping without a
    reason.
12. **Dark mode:** not pure black; desaturated accents; elevation by lighter surfaces.
13. **Copy:** verb-led buttons, short labels, no invented numbers, no paragraphs that repeat a heading. Read
    every description aloud: one sentence, and cut any sentence, trailing clause or one-word closer that explains
    the mechanism, restates the first part, adds drama, or reassures.
14. **Slop count:** go through the 18 tells in `slop.md`; any that appear more than once need a written reason.
15. **Character:** one or two details that could only belong to this product or game.
16. **Games:** the checks at the end of `game-ui.md`.
