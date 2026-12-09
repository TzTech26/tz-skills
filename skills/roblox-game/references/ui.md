# UI and input (PC, mobile, tablet, console)

Sources: create.roblox.com UI, input, adaptive design, accessibility, Device Simulator pages (2026-12-01), and
field notes from roblox-brain and roblox-suite.

This file is the technical side (layout, insets, input, devices). For how the UI **looks** (one visual
language from the game's art, a `UITheme` token module, fonts, strokes, gradients, juice, the "slop" tells and a
GUI scanner), use the `ui-design` skill in this plugin: its `references/game-ui.md` and `scripts/UiScan.luau`.
Game icons, thumbnails, badges and pass images: `ui-design/references/icons.md` and `scripts/icon-sheet.mjs`.
Without it, the short version: set `FontFace` on every label (never Legacy, Arial or SourceSans), fixed text
sizes from a scale instead of TextScaled, one radius set, strokes a darker shade of the fill (not black), no
emoji, one loud colour for the main action, and motion only when something happens.

## ScreenGuis

Three is usually enough:

| ScreenGui | Settings |
|---|---|
| HUD | `ScreenInsets = CoreUISafeInsets` (the default), `ResetOnSpawn = false`, direct child of StarterGui |
| Menus and modals | same insets, higher `DisplayOrder` |
| Full-bleed background or vignette | `ScreenInsets = None`, nothing interactive |

- `ResetOnSpawn = false` works only on a **direct** child of StarterGui; inside a Folder it is re-cloned.
- `IgnoreGuiInset` is a legacy switch (true means `DeviceSafeInsets`). Set `ScreenInsets` explicitly instead.
  Do not rely on `SafeAreaCompatibility` for new UI.
- `ZIndexBehavior` defaults to `Sibling`.
- `AbsolutePosition` is measured below the top-bar inset; add `GuiService:GetGuiInset()` for true screen Y.
- Set `StarterGui.ScreenOrientation` explicitly (usually `LandscapeSensor`); sources disagree on the default.

## Layout

- Size and position with **Scale** plus `AnchorPoint`; Offset for hairlines and fixed hit areas.
- Clamp with `UISizeConstraint` (min and max pixels) and `UIAspectRatioConstraint` (square icons stay square).
- Arrange with `UIListLayout` (flex via `HorizontalFlex`/`VerticalFlex`, children opt in with `UIFlexItem`),
  `UIGridLayout` (ignores children's Size), `UIPadding`; let `AutomaticSize` grow panels (then `Size` is the
  minimum). There is no `UIFlexLayout` class.
- `UICorner` rounds a frame but does not clip children; clipping to rounded corners needs a `CanvasGroup`.
- `UIStroke` for outlines; one `UIScale` per object.
- In a `ScrollingFrame`, use `VerticalAlignment = Top` (Center opens scrolled to the middle). If
  `AutomaticCanvasSize` fights Scale-sized children, size rows with offset or drive `CanvasSize` from the
  layout's `AbsoluteContentSize`.
- A plain Frame lets clicks fall through: set `Active = true` on panels. `GuiButton.Modal` does not block
  input (it only frees the mouse).

## Text

- Give body and HUD text an explicit `TextSize` (per breakpoint, or from `GuiService.PreferredTextSize`).
  `TextScaled` ignores the player's preferred text size (accessibility) and forces wrapping; keep it for
  BillboardGuis and big display numbers, always with a `UITextSizeConstraint` (min at least 9).
- Never enable `RichText` on text players typed.
- High contrast; readable on a phone and on a TV across a room.

## Touch, gamepad, keyboard

- Roblox publishes no minimum touch size; use about 44-48 device pixels (Apple 44 pt, Material 48 dp) on the
  smallest phone, enforced with a `UISizeConstraint` minimum.
- Phone layout: thumbstick lower left, jump lower right, Roblox menu and chat top left. Place custom buttons
  relative to the jump button in `PlayerGui.TouchGui`. The default backpack shows 3 slots on touch (10 on
  desktop): 4+ tools need a custom mobile hotbar.
- Gamepad: every action reachable with the pad. Set `GuiService.SelectedObject` when a menu opens and clear it
  when it closes (otherwise jump and attack stop working). Use selection groups so focus stays in the menu.
  Close with B. On TV, set a thicker `PlayerGui.SelectionImageObject` and keep UI inside TV-safe margins.
- Choose controls and glyphs from `UserInputService.PreferredInput` and update on its change signal; do not
  decide once from `TouchEnabled` or from `GetLastInputType()`.
- Gate gameplay input on: not processed by UI, no focused TextBox, `not GuiService.MenuIsOpen`,
  `SelectedObject == nil`.
- Prefer `GuiButton.Activated` (works for mouse, touch and gamepad).
- Reserved keys: Esc, F9, F11, F12, `/`, Tab, backquote, Backspace, Shift, 0-9 on keyboard.

## Input Action System

New binds use the Input Action System: a Folder `Inputs` in ReplicatedStorage holding `InputContext`s
(`Priority`, `Sink`, `Enabled`), each with `InputAction`s (`Type` Bool, Direction1D/2D/3D, ViewportPosition;
events `Pressed`, `Released`, `StateChanged`), each with `InputBinding`s (`KeyCode`, `UIButton` for touch,
thresholds, display name and image). `ContextActionService:BindAction` still works but is planned for
deprecation; migrate when touching that code. `InputActionLabel` is beta.

## Testing UI

- Studio **Device Simulator**: entry-level phone, tablet, desktop, console; real-size calibration; on-screen
  keyboard; network simulation. **Controller Emulator**: play the whole game with a pad.
- Through MCP: `screen_capture` per device preset during a playtest.
- Low graphics quality pass; open and close each menu 10 times and check the descendant count returns to its
  baseline (leaks).
- `CanvasGroup` costs texture memory and renders blank past the cap; keep it static-sized and use it only for
  fades and rounded clipping.

## Frameworks and tools

None is needed for a first game: plain Instances in StarterGui plus the Studio UI editor work and are what MCP
and the Device Simulator see directly.

| Tool | License | Status (2026-12) | Use |
|---|---|---|---|
| React Luau (Roblox/react-luau) | MIT | official, active | declarative UI for code-first (Rojo) projects with many screens |
| react-lua (jsdotlua) | MIT | community fork, quieter | same, if a project already uses it |
| Vide | MIT | active | small reactive UI library |
| Fusion | MIT | v0.3 beta | reactive UI; pre-1.0 |
| Roact | Apache-2.0 | archived, deprecated | migrate away |
| UI Labs | GPL-3.0 | active Studio plugin | storybook previews of UI components |
| Style Editor | Roblox | beta | tokens, themes and style rules (CSS-like) |
| Device Simulator, Controller Emulator | Roblox | built in | device testing |
| Figma importers (Figma Importer Assistant, UILint, Bloxporter) | third party, some paid | mixed results | optional; check positions after import |
| AutoScale Lite | closed source plugin | old, mixed reports | converts Offset to Scale; check results |

## Review checklist

- [ ] insets set explicitly; HUD survives respawn
- [ ] Scale layout with constraints; no clipped or overlapping text on an entry-level phone
- [ ] touch targets at least 44 px; custom hotbar if 4+ tools
- [ ] full game playable with a gamepad; SelectedObject cleared on close
- [ ] text sizes respect PreferredTextSize; no RichText on user text
- [ ] new binds in the Input Action System
