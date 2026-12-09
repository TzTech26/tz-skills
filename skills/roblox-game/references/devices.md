# Every device: testing, per-device layouts, console controls

Sources: create.roblox.com Device Simulator, Controller Emulator, gamepad input, console guidelines, adaptive
design, GuiService and UserInputService pages (read 2026-12-08); the Studio MCP skill
`rbx-device-simulator-lua`; Microsoft Xbox Accessibility Guideline 101 (text size).

Most Roblox players are on phones, and many play on consoles with a pad from across the room. A UI checked
only on the PC you build on is not checked. Layout basics (insets, Scale, constraints) are in `ui.md`.

## 1. What to test on

| Device | Pick | Why |
|---|---|---|
| Smallest phone | lowest resolution `Phone` in the list | text and buttons run out of room first |
| Newest phone | highest model number, Pro if there is one | notch or island on the side in landscape |
| Tablet | newest `Tablet` | wide space: phone UI looks lost, text too small |
| Console | `Console` (Xbox; PS5 is 1920x1440, not 16:9) | TV edges cut off, read from 8-10 ft, pad only |
| Desktop | `Desktop` | hover states, mouse-only assumptions |
| VR | newest Quest, only if the game allows VR | almost square view |

Test portrait too when `StarterGui.ScreenOrientation` is `Sensor` or `Portrait`. Read the device list fresh
each time; models change.

## 2. Studio tools

- **Device Simulator**: a toolbar above the viewport, in Edit and Play. It is beta: File > Beta Features >
  "New Device Simulator", then restart Studio. It sets screen size, pixel density, on-screen keyboard and
  platform. Mouse acts as touch (Alt + drag pinches).
- **Controller Emulator**: "Virtual controller" in the simulator toolbar, or Emulation tab > Controller. A real
  pad plugged into the PC also works in a playtest; use one if the user has it.
- **From code (MCP):** `StudioDeviceSimulatorService` through `execute_luau`. Load the Studio skill
  `rbx-device-simulator-lua` with `get_roblox_skill` for the full API. Facts that bite:
  - plugin context only; every call yields, so wrap risky calls in `pcall`
  - find devices by `GetDeviceInfoAsync(id).Name`; ids are internal strings
  - wait about 0.2-0.3 s after any setter before measuring or capturing
  - setters fail from the Server datamodel. Set the device in Edit before Play, or from the Client datamodel
  - `StopSimulationAsync()` when done. Scaling mode set with `SetScalingModeAsync` persists until changed

## 3. The device loop

Run this for every UI change that players will see, and before calling any version done.

1. **Measure all devices:** run `scripts/DeviceSweep.luau` with defaults. In Edit it measures StarterGui; if
   the game builds its UI from scripts, start a playtest and run it on the **Client** datamodel to measure
   PlayerGui. It prints one line per device with counts for `off`, `text`, `small`, `overlap`, `tvedge`,
   `tvtext`, `noinset`, then the worst items.
2. **Look at each device:** for each device, run it with `ONLY = "<device name>"`, then `screen_capture`.
   Write what is wrong in each picture (cut off, overlapping, unreadable, empty, under the notch, hard to
   reach with a thumb) before fixing anything. Numbers miss things a picture shows (a panel that fits but
   hides the game) and pictures miss things numbers show (a 38 px button).
3. **Play it with each input:** phone preset with mouse-as-touch; Controller Emulator or a real pad through
   every menu without touching mouse or keyboard; keyboard and mouse.
4. Fix, then rerun 1-3. Done means the sweep is clean (or each remaining item is explained) on every device.
5. `STOP = true` (or `StopSimulationAsync()`), and tell the user Studio is back to its normal viewport.

## 4. Separate layouts per device

One layout scaled down to a phone or up to a TV is usually wrong for both. Decide the layout from two
things, and update when either changes:

- **Size:** `GuiService.ViewportDisplaySize` (`Enum.DisplaySize` Small, Medium, Large; Large is most TVs),
  or your own breakpoints on the ScreenGui's `AbsoluteSize` when you need more steps.
- **Input:** `UserInputService.PreferredInput` (`Touch`, `Gamepad`, `KeyboardAndMouse`), watched with
  `GetPropertyChangedSignal("PreferredInput")`. A tablet with a keyboard or a PC with a pad switches mid-game.

Do not decide from a platform guess (`TouchEnabled`, `IsTenFootInterface`, `GetLastInputType()` once).

Three ways, smallest first:

| Way | Use when | How |
|---|---|---|
| Same layout, sized per mode | the screen works everywhere, only sizes differ | one `UIScale` on the root: e.g. 1 on Medium, 0.85 on Small, 1.3 on Large; plus `UISizeConstraint`s |
| Same elements, moved per mode | the same parts need different places | a layout module sets `Position`, `Size`, `AnchorPoint`, `Visible` per mode |
| Separate variants | a screen works differently (shop grid on PC vs one full-screen column on phone; a touch action bar) | sibling frames `Touch`, `Gamepad`, `Desktop` in one ScreenGui, all driven by the same state module; show one |

Rules for variants: state lives in one module, never copied into each variant; each variant only draws and
sends input. Build the phone version first; it is the hardest and the most played.

```lua
-- LayoutMode (ModuleScript): one place that knows the current mode
local GuiService = game:GetService("GuiService")
local UIS = game:GetService("UserInputService")

local LayoutMode = {}
local listeners: { (string) -> () } = {}

function LayoutMode.get(): string
	if UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		return "Gamepad" -- TV or PC with a pad: focus navigation, glyphs, big text
	elseif UIS.PreferredInput == Enum.PreferredInput.Touch then
		return if GuiService.ViewportDisplaySize == Enum.DisplaySize.Small then "Phone" else "Tablet"
	end
	return "Desktop"
end

function LayoutMode.onChange(fn: (string) -> ())
	table.insert(listeners, fn)
	fn(LayoutMode.get())
end

local function fire()
	local mode = LayoutMode.get()
	for _, fn in listeners do
		task.spawn(fn, mode)
	end
end
UIS:GetPropertyChangedSignal("PreferredInput"):Connect(fire)
GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(fire)

return LayoutMode
```

What changes per mode:

- **Phone:** main buttons in the thumb zones (lower corners), clear of the thumbstick (lower left) and jump
  (lower right); place custom buttons relative to `PlayerGui.TouchGui`'s jump button. Targets at least 44 px.
  Fewer HUD items; secondary info behind a button. No keyboard hints. Leave room for the on-screen keyboard
  when a TextBox is focused. Panels full-screen rather than floating.
- **Tablet:** do not stretch the phone layout; cap widths with `UISizeConstraint` and use more grid columns.
- **Console / Gamepad:** key UI inside the TV-safe area (keep it out of the outer 5% each side); text at least
  26 px at 1080p (Xbox XAG 101); button glyphs instead of key names; one focused item at a time with a visible
  highlight; hide the chat window on console (Roblox console guidelines).
- **Desktop:** hover states, keyboard shortcuts shown next to buttons, denser panels are fine.

## 5. Console and gamepad controls

**Bind every action to the pad.** With the Input Action System (`ui.md`), give each `InputAction` a gamepad
`InputBinding` next to its keyboard and touch bindings. A common map:

| Button | Gameplay | Menus |
|---|---|---|
| A (Cross) | jump / main action | confirm |
| B (Circle) | secondary, dodge | back / close |
| X, Y (Square, Triangle) | use, interact, reload | extra actions (sell, equip) |
| LB / RB | cycle tools or hotbar | switch tabs |
| LT / RT | aim / fire, use item | page through lists |
| D-pad | quick slots, emotes | move focus |
| Thumbsticks | move, camera | (left stick also moves focus) |

Start (`ButtonStart`) opens the Roblox menu and is reserved. Community reports say `ButtonSelect` toggles UI
selection; do not put gameplay on it, and test any use of it in the emulator. Keep the default jump on A.

**Menus by pad:**

- When a menu opens, put focus on its first button: `GuiService.SelectedObject = firstButton` (or
  `GuiService:Select(menuFrame)` to pick a selectable child). When it closes, set `SelectedObject = nil`, or
  movement and jump keep going to the UI.
- Only interactive things are `Selectable`. Trap focus inside an open menu with `SelectionGroup = true` on the
  menu frame and the `SelectionBehavior*` edges set to `Stop`. Fix odd jumps in grids with `NextSelectionUp`,
  `NextSelectionDown`, `NextSelectionLeft`, `NextSelectionRight`.
- B always closes or goes back one level. The player is never stuck.
- Make focus obvious from the couch: a custom `SelectionImageObject` (a thick outline in the game's accent
  colour) on the PlayerGui or per button.
- Long lists must scroll to keep the focused item visible; check it with the pad, and move `CanvasPosition`
  yourself if it does not.
- Roblox also has an opt-in gamepad virtual cursor. Real focus navigation is better; use the cursor only for
  UI that cannot be navigated (a map you click on).

**Glyphs:** `UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonA)` returns Roblox's button image for that
key (Xbox and PlayStation art differ), and `GetStringForKeyCode` gives text. `InputActionLabel` (beta) shows the
right prompt for an Input Action. Never hard-code "A" or Xbox art. Show glyphs only while `PreferredInput` is
Gamepad.

**Rumble:** use `HapticEffect` instances (`Enum.HapticEffectType`, then `:Play()`); `HapticService` is deprecated.
Short and rare: hits, landing, purchases.

**Console release:** console players need a content rating (the experience questionnaire), the whole game
playable with a pad, and text readable from the couch. Turn console on in the experience's device settings
only after a pad-only run of the core loop passes.

## 6. Checklist

- [ ] DeviceSweep clean on smallest phone, newest phone, tablet, console, desktop (and portrait if allowed)
- [ ] screenshot of each device reviewed in writing; nothing under the notch or in the TV edge
- [ ] layout mode from `ViewportDisplaySize` + `PreferredInput`, updated live; phone layout built on purpose
- [ ] every action bound for pad, touch and keyboard; Start untouched
- [ ] every menu: focus set on open, trapped while open, cleared on close, B backs out
- [ ] glyphs from `GetImageForKeyCode` or `InputActionLabel`, shown only for gamepad
- [ ] console text at least 26 px; focus highlight visible from across a room
- [ ] simulator stopped at the end
