# Game UI

Games may be louder than apps: players come for fun, not to finish a task, so bounce, glow and sound are
allowed when they answer an event or carry meaning. The slop rule still holds: the effect means something, and
it does not appear everywhere. Sources: Roblox's UI/UX design guide, Celia Hodent's game UX framework, Roblox
DevForum design threads, the Roblox UI docs.

## HUD and screens

- **Show what the player needs now.** Decide what the player is doing and which choices they face; show only
  those controls, and swap them by context (holding a tool vs not). Keep the always-on HUD to about four
  clusters: currency, the main action, a menu rail, an objective or timer. Everything else opens on demand.
- **Keep the play area clear.** On phones the center third stays empty during play; panels open over it only
  when the game pauses or the player asked.
- **One popup at a time.** Never stack daily reward + shop + update log on join; at most one, after the first
  meaningful action, closed by a large X in the same corner every time.
- **Diegetic where it belongs:** labels tied to a place (shop sign, plot owner, nameplate) go in the world
  (Roblox SurfaceGui, BillboardGui), keeping the screen HUD small.
- **Text over the 3D world** always gets a plate (dark panel at 0.2-0.4 transparency), a thin dark stroke, or a
  shadow. Bare white text on the world fails on bright scenes.

## Visual language

- Derive shapes, fonts and colours from the game's art direction: chunky cartoon (thick rounded display font,
  big rounded panels, two-tone buttons with a darker lip, one drawn icon set), clean modern (sans, flat panels,
  thin lines), horror or story (sparse, low-contrast, mostly in-world UI). Never a generic kit that ignores the
  art.
- **Colour is a contract.** Write the meanings once and never reuse those hues for decoration: health
  green-to-red, soft currency gold, premium currency its own hue, error and unaffordable red, rarity ladder
  (common grey, uncommon green, rare blue, epic purple, legendary gold or orange, mythic red or the one rainbow).
- **Conventions players know:** X closes (same corner always), grey means unavailable, a lock means locked, the
  "+" next to a currency counter buys more.
- One font family (or a display face for titles plus one text face), one icon set, one radius set, one stroke
  style, in every screen.

## Feedback ("juice")

- Every input answers: hover (brighten 8-10% or scale 1.04), press (scale 0.94-0.96 for 60-80 ms plus a click
  sound), release (spring back), disabled (grey plus lock). These are working values; tune by feel.
- Rewards fly: several coin icons travel into the counter, the counter ticks up, a sound plays when they land.
  Batch number pops near their source and scale them by size; big wins get particles.
- Overshoot (Back or Elastic easing) for reward pops, level-up and purchase confirmation only; routine panels
  use a fast fade and small rise (150-250 ms). Stagger children when a panel opens instead of sliding every
  panel from the same edge.
- Idle motion only on something that waits for the player (claimable reward, "new" badge), and it stops once
  acknowledged.

## Game slop: cheap vs right

| Effect | Cheap when | Right when |
|---|---|---|
| Gradient or glow button | Every button | The single main action, or one limited offer |
| Neon outer glow | Panels and body text | Legendary items, the active objective, a ready reward |
| Glass or blur panels | Default panel in a cartoon game | Sci-fi art direction, with a solid fallback |
| Emoji | Anywhere in the UI | Never; upload icons |
| Pills | Panels, inputs, every button | Tags, chips, currency counters |
| Bobbing or floating | Menu buttons always moving | A claimable item, until claimed |
| Rainbow gradient | Titles, borders | The single top rarity tier or one event banner |
| Bounce on open | Every panel | Rewards, level-up, purchase confirm |
| Number pops | Every +1 in the screen center | Batched near the counter, scaled by amount |
| Thick black stroke | On every frame and text | Display titles over busy art |

## Roblox specifics

- **Fonts:** always set `FontFace`; never leave `Legacy`, `Arial` or `SourceSans`. Builder Sans (`Font.fromEnum`
  with `Enum.Font.BuilderSans`, `BuilderSansMedium`, `BuilderSansBold`, `BuilderSansExtraBold`, or
  `Font.new(family, Enum.FontWeight.X)`) suits clean games; for cartoon games pair a display face
  (`FredokaOne`, `LuckiestGuy`, `DenkOne`, `Bangers`) for titles with Builder Sans or `Nunito` for body and
  numbers. Gotham everywhere reads as a 2019 default. The Builder font may be used only on Roblox.
- **UIStroke:** on a text object it outlines the glyphs (`ApplyStrokeMode = Contextual`); set `Border` to stroke
  the box instead, and use two strokes for both. Panels: 1-2 px, `BorderStrokePosition = Inner`, one shade
  darker than the fill (not black). Display text: 1.5-3 px in a dark shade of its hue. Never tween a text
  stroke's `Thickness` (it re-renders glyphs every frame and flickers).
- **UIGradient:** at most two keypoints in one hue family, 8-15% lightness apart, `Rotation = 90` for a
  top-to-bottom shade. Radial or conical, slowly rotating, only behind top-rarity items.
- **UICorner:** radius from the token table; `Scale >= 0.5` is a pill, so only for chips and counters. Per-corner
  radii exist (`TopLeftRadius`...) for tabs and sheets.
- **UIShadow:** a real drop shadow that follows the corner radius; one level for floating panels only.
- **9-slice:** `ScaleType = Slice` with `SliceCenter` for drawn button and panel art that must stretch with
  localized text.
- **Padding:** `UIPadding` on every container; text never touches an edge.
- **TextScaled:** avoid for body text (sizes jump between elements and it ignores the player's preferred text
  size); use fixed sizes from the scale plus `UITextSizeConstraint` where scaling is needed.
- **Icons:** upload one set as images and note each asset's source and licence next to its ID. Safe sources
  include CC0, OFL, MIT and ISC sets (Lucide, Phosphor, Tabler as images). Roblox's internal BuilderIcons font
  is undocumented, unlicensed for this use and may change; do not depend on it.
- **Styling system:** Roblox's Style Editor (tokens, `StyleSheet`, `StyleRule`, `StyleLink`) is usable in live
  games. Without it, keep one `UITheme` ModuleScript and build every element from it:

```lua
--!strict
-- ReplicatedStorage.UITheme: the only place UI colours, fonts and sizes are written.
local UITheme = {}
UITheme.Color = table.freeze({
	Bg = Color3.fromRGB(24, 26, 31), Panel = Color3.fromRGB(34, 37, 44), PanelAlt = Color3.fromRGB(44, 48, 57),
	Text = Color3.fromRGB(236, 238, 242), TextMuted = Color3.fromRGB(160, 166, 178),
	Accent = Color3.fromRGB(255, 176, 32), Danger = Color3.fromRGB(226, 72, 64), Success = Color3.fromRGB(70, 190, 110),
})
UITheme.Font = table.freeze({
	Display = Font.fromEnum(Enum.Font.BuilderSansExtraBold),
	Body = Font.fromEnum(Enum.Font.BuilderSansMedium),
	Number = Font.fromEnum(Enum.Font.BuilderSansBold),
})
UITheme.TextSize = table.freeze({ Caption = 14, Body = 18, Title = 24, Display = 36 })
UITheme.Radius = table.freeze({ Control = UDim.new(0, 8), Panel = UDim.new(0, 14), Pill = UDim.new(1, 0) })
UITheme.Space = table.freeze({ XS = 4, S = 8, M = 12, L = 16, XL = 24 })
UITheme.Stroke = table.freeze({ Thin = 1, Mid = 2 })
return table.freeze(UITheme)
```

The values above are an example for a dark, clean game; choose new ones from each game's art.

## Checks for game screenshots

- Squint: can you find currency, health and the main action in under a second?
- Phone (16:9) and tablet (4:3): is the center third clear during play? Nothing under the Roblox top bar?
- Do any two panels differ in radius, stroke colour, font or padding?
- Any text sitting on the 3D world without plate, stroke or shadow?
- Any black stroke over 2 px outside display titles? Any default font?
- How many things glow or move while idle? More than one needs a reason.
