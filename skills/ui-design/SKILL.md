---
name: ui-design
description: "Make interfaces look designed, not generated: websites, apps, dashboards and game UI (Roblox included). Plans a small token set from the brief (palette, type, spacing, radius, depth, motion), builds with one primary action per view and real hierarchy, and catches the 18 'AI slop' tells (gradient-glow buttons, emoji icons, heavy shadows, cards in cards, glassmorphism, pills everywhere, default fonts, purple or beige palettes, gradient orbs, neon on dark, boring centered layouts, padded copy with fake stats and more). Also game icons, thumbnails and badges (Roblox specs, one-subject rules, staged renders, a contact sheet at real display sizes) and game descriptions. Includes a code scanner for web projects, a Luau scanner for Roblox GUIs, and a screenshot review checklist. Use when designing, building, restyling or reviewing any UI, game icon, thumbnail, badge or game description, or when someone says a UI looks generic, cheap, AI-made or 'off'."
---

# UI design without the slop

Generated UI looks generated because every choice is the most common one: indigo buttons, Inter, one radius,
soft shadows, a centered hero, three identical cards. None of those is wrong once. Together, everywhere, they
read as nobody decided anything. This skill makes the decisions first and checks the result after.

The rule behind every section: **decoration carries meaning, and appears once.** One accent, one primary
action, one signature detail, one glowing thing (if any). Count, do not just spot: one glass nav is fine,
glass on every card is the tell.

| Read | When |
|---|---|
| `references/slop.md` | Building or reviewing: the 18 tells, how to detect each, what to do instead, when it is fine |
| `references/fundamentals.md` | Planning tokens: hierarchy, spacing, type, color, depth, shape, icons, charts, motion, copy |
| `references/game-ui.md` | Any game UI; Roblox fonts, strokes, gradients, token module, HUD rules |
| `references/icons.md` | Game icons, thumbnails, badges, pass and product images: specs, then the steps in order (references, idea, pose, camera, mask, compose, check). Also the game description, written with every thumbnail set |
| `references/review.md` | After every build pass: the screenshot checklist and how to run the blur and grayscale tests |
| `scripts/slop-scan.mjs` | Web code: `node scripts/slop-scan.mjs <src-dir>` (`--self-test` first) |
| `scripts/ThumbStage.luau` | Roblox thumbnails and icons: poses copies of the avatar, sets camera and sun, makes the mask. Paste into `execute_luau` (Client, in a playtest) |
| `scripts/thumb-compose.mjs` | Turns a capture and its mask into a thumbnail or icon: cut-out, outlines, lettering (`--self-test` first; needs Chrome or Edge) |
| `scripts/icon-sheet.mjs` | Icons, badges, thumbnails: contact sheet at real display sizes (`--self-test` first) |
| `scripts/UiScan.luau` | Roblox: paste into `execute_luau` (Edit) to scan StarterGui; `SELF_TEST = true` first |

Other skills in this plugin use this one: `site-design` for websites, `roblox-game` for game GUIs.

## 1. Plan before building

Write a token block before the first component. Every value in the build comes from it; a literal color, size
or radius in component code is a bug.

```
Brief: who uses it, on what device, the one thing they come to do, the mood in three words
Palette: neutral ramp (tinted, not pure black/white), 1 accent, semantic (success/warning/error) for status only
Type: display face + text face (or one family), 4-6 sizes from a scale, 2-3 weights
Spacing: 4px scale (4 8 12 16 24 32 48 64); inside a group < between groups
Radius: control r, container about 2r, pill only for tags/chips; nested = outer - padding
Depth: one method per context (surface shift, hairline, or shadow for floating things only)
Motion: 100-300 ms, ease-out in / ease-in out, only on state changes
Icons: one family, one size per context, one stroke
Signature: one detail taken from the subject (a trade, a theme, the game's art), used sparingly
```

Pick each value for this brief, then reread the block and ask "is this the value I would give any project?"
Replace the ones that are. Today's escape from slop (cream + serif + terracotta, Space Grotesk, Geist, a serif
italic word in an Inter headline, bento grids) becomes tomorrow's slop; a reason from the brief does not.

## 2. Build rules

1. **One primary action per view.** Filled and in the accent. Secondary is outlined or tonal; tertiary is a text
   button. Destructive is red only at the confirm step.
2. **Hierarchy by size, weight and value**, not hue alone: at most about 3 text sizes and 2 large elements per
   view; de-emphasize the rest with smaller size and muted color.
3. **Group with space and alignment** before borders and boxes. Cards only for independent, repeated objects;
   never cards inside cards.
4. **Flat color on controls.** No gradient or glow on buttons except one deliberate case with a reason.
5. **Real icons** from one set (web: Lucide ISC, Phosphor/Tabler/Heroicons MIT, Material Symbols Apache-2.0; games:
   one drawn set). Never emoji in interface chrome.
6. **Depth that means something:** small, neutral shadows only on floating layers (menus, dialogs, popovers);
   dark themes use lighter surfaces for elevation, not glows.
7. **Text earns its place:** verb-led buttons, 1-3 word labels, no invented numbers, no helper paragraphs where a
   label would do. **Say it once, then stop.** A description in the UI is one sentence that tells the player what
   changes for them. Do not add a sentence, a trailing clause or a one-word closer that explains how it works, restates
   the first part, adds drama, or reassures ("saved on this device only", "you can change this any time"). When a
   new fact has to go in, rewrite the sentence to include it rather than adding a line, and leave out facts nobody
   would ask about. Test each sentence, then each part after a comma or period: if deleting it loses nothing the
   player needs to decide, delete it.
8. **Motion answers an event** (press, open, reward, error). Nothing loops while idle except a real live status.
9. **Every interactive element has its states:** default, hover, focus (visible), pressed, disabled; and every
   data view has empty, loading and error states.
10. **Contrast:** text 4.5:1 (large text 3:1); borders, icons and focus rings 3:1.

## 3. Check after every pass

1. Run the scanner (`slop-scan.mjs` for web, `UiScan.luau` for Roblox). Treat each flag as a question: fix it
   or write the reason it stays.
2. Screenshot at the smallest and largest target size (phone and desktop; for games also a 4:3 tablet).
3. Go through `references/review.md` on each screenshot: blur test, grayscale test, then the checklist.
   Describe what you see before judging it.
4. Fix the biggest problem, re-shoot, repeat. Stop when the checklist passes, not when the scanner is quiet.

## 4. Lessons

Add a line here when a review finds a new tell or a rule that failed.

From restyling a Roblox racing game's HUD (2026-12-06):

- **Scan only your own UI.** An admin panel (HD Admin, 4,126 objects) and topbar libraries made up most of the
  first scan and buried the game's real issues. `UiScan.luau` skips them by name (`EXCLUDE`); add any other
  vendor UI.
- **UI built by scripts is invisible in Edit.** An empty StarterGui meant every screen was created at runtime:
  scan `PlayerGui` in the Client datamodel during a playtest.
- **Empty-text buttons are containers**, not text; counting their default font gave false hits (now skipped).
- **Center with AnchorPoint and Scale.** Moving labels by copying their Y offset pushed them to the top of their
  buttons, because the originals were centered by Scale. Use `AnchorPoint (0, 0.5)` and `Position Y = 0.5`.
- **Measure alignment, do not eyeball it.** One button had a hidden `UIPadding` (9% left) that shifted its row
  18 px; it showed only when comparing `AbsolutePosition.X` of matching children across rows.
- **Restyling cannot fix mismatched icon art.** A photo, a letter tile and a flat 3D render side by side stay
  inconsistent until one icon set is drawn; report it as asset work instead of hiding it.
- **TextScaled on every label** made sizes jump between elements; fixed sizes from the type scale fixed it.
