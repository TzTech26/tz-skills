--!strict
-- DeviceSweep: switch Studio's Device Simulator through a set of devices and measure the UI on each.
-- Read-only for the place. It changes only Studio's simulated device and puts it back when a sweep ends.
--
-- Run with the Studio MCP execute_luau tool (plugin context; StudioDeviceSimulatorService is not
-- available to game scripts):
--   * Edit datamodel: measures ScreenGuis in StarterGui (UI built in the editor).
--   * Client datamodel during a playtest: measures the player's PlayerGui (UI built by scripts).
--     The simulator rejects device changes from the Server datamodel.
--
-- Settings:
--   ONLY = ""            sweep every device in DEVICES (or the picked set), measure each, then stop simulating.
--   ONLY = "iPhone 17 Pro"  switch to that one device, measure, and LEAVE it on so you can screen_capture it.
--   STOP = true          just stop simulating (run after your last screenshot).
-- Output: one summary line per device, then up to 6 findings per rule per device.
-- Rules: off (outside its ScreenGui), text (TextFits false), small (touch target under 44 px on phone or
-- tablet), overlap (two buttons overlap), tvedge (inside the outer 5% on console), tvtext (text under
-- 26 px on console, Xbox XAG 101), noinset (buttons in a ScreenGui with ScreenInsets None).

local ONLY = ""
local STOP = false
local DEVICES: { string } = {} -- display names; empty = pick: smallest phone, newest phone, newest tablet, console, desktop
local SELF_TEST = false

local MIN_TOUCH = 44
local MIN_TV_TEXT = 26
local TV_EDGE = 0.05
local SLACK = 2
local MAX_LINES = 6

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")

type Finding = { rule: string, path: string, note: string }

local function rectOf(o: GuiObject)
	local p, s = o.AbsolutePosition, o.AbsoluteSize
	return p.X, p.Y, p.X + s.X, p.Y + s.Y
end

local function visible(o: Instance, stop: Instance): boolean
	local cur: Instance? = o
	while cur and cur ~= stop do
		if cur:IsA("GuiObject") and not cur.Visible then
			return false
		end
		cur = cur.Parent
	end
	return true
end

local function guiRoot(): Instance
	local lp = Players.LocalPlayer
	if lp then
		local pg = lp:FindFirstChildOfClass("PlayerGui")
		if pg then
			return pg
		end
	end
	return StarterGui
end

-- form: "Phone" | "Tablet" | "Console" | "Desktop" | "VR"
local function measure(root: Instance, form: string, vp: Vector2): { Finding }
	local found: { Finding } = {}
	local function add(rule: string, o: Instance, note: string)
		table.insert(found, { rule = rule, path = o:GetFullName(), note = note })
	end
	for _, sg in root:GetChildren() do
		if not sg:IsA("ScreenGui") or not sg.Enabled then
			continue
		end
		local ax, ay = sg.AbsolutePosition.X, sg.AbsolutePosition.Y
		local bx, by = ax + sg.AbsoluteSize.X, ay + sg.AbsoluteSize.Y
		local buttons: { GuiObject } = {}
		for _, o in sg:GetDescendants() do
			if not o:IsA("GuiObject") or not visible(o, sg) then
				continue
			end
			local x1, y1, x2, y2 = rectOf(o)
			if x2 - x1 < 1 or y2 - y1 < 1 then
				continue
			end
			if x1 < ax - SLACK or y1 < ay - SLACK or x2 > bx + SLACK or y2 > by + SLACK then
				add("off", o, string.format("%.0f,%.0f-%.0f,%.0f outside %.0f,%.0f-%.0f,%.0f", x1, y1, x2, y2, ax, ay, bx, by))
			end
			local isText = o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
			if isText and (o :: any).Text ~= "" then
				if not (o :: any).TextFits then
					add("text", o, "text does not fit")
				end
				if form == "Console" then
					local size = if (o :: any).TextScaled then (o :: any).TextBounds.Y else (o :: any).TextSize
					if size < MIN_TV_TEXT then
						add("tvtext", o, string.format("%.0f px", size))
					end
				end
			end
			if o:IsA("GuiButton") then
				table.insert(buttons, o)
				if (form == "Phone" or form == "Tablet") and math.min(x2 - x1, y2 - y1) < MIN_TOUCH then
					add("small", o, string.format("%.0fx%.0f", x2 - x1, y2 - y1))
				end
				if form == "Console" then
					local ex, ey = vp.X * TV_EDGE, vp.Y * TV_EDGE
					if x1 < ex or y1 < ey or x2 > vp.X - ex or y2 > vp.Y - ey then
						add("tvedge", o, "inside the outer 5%")
					end
				end
				if sg.ScreenInsets == Enum.ScreenInsets.None then
					add("noinset", o, "button can sit under a notch or the top bar")
				end
			end
		end
		for i = 1, #buttons do
			for j = i + 1, #buttons do
				local a, b = buttons[i], buttons[j]
				if a:IsAncestorOf(b) or b:IsAncestorOf(a) then
					continue
				end
				local a1, a2, a3, a4 = rectOf(a)
				local b1, b2, b3, b4 = rectOf(b)
				local w = math.min(a3, b3) - math.max(a1, b1)
				local h = math.min(a4, b4) - math.max(a2, b2)
				if w > 4 and h > 4 then
					add("overlap", a, "overlaps " .. b.Name)
				end
			end
		end
	end
	return found
end

local function count(found: { Finding }): { [string]: number }
	local c: { [string]: number } = {}
	for _, f in found do
		c[f.rule] = (c[f.rule] or 0) + 1
	end
	return c
end

local function report(out: { string }, name: string, found: { Finding })
	local c = count(found)
	local parts = {}
	for _, rule in { "off", "text", "small", "overlap", "tvedge", "tvtext", "noinset" } do
		if c[rule] then
			table.insert(parts, rule .. " " .. c[rule])
		end
	end
	local vp = workspace.CurrentCamera.ViewportSize
	table.insert(out, string.format("%s | viewport %.0fx%.0f | input %s | %s", name, vp.X, vp.Y,
		UIS.PreferredInput.Name, if #parts == 0 then "clean" else table.concat(parts, ", ")))
	local shown: { [string]: number } = {}
	for _, f in found do
		shown[f.rule] = (shown[f.rule] or 0) + 1
		if shown[f.rule] <= MAX_LINES then
			table.insert(out, string.format("  %s  %s  (%s)", f.rule, f.path, f.note))
		end
	end
end

local function runSelfTest(): string
	local sg = Instance.new("ScreenGui")
	sg.Name = "__DeviceSweepSelfTest"
	sg.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	local function button(name: string, pos: UDim2, size: UDim2): TextButton
		local b = Instance.new("TextButton")
		b.Name, b.Position, b.Size, b.Text, b.TextSize = name, pos, size, "", 28
		b.Parent = sg
		return b
	end
	button("Offscreen", UDim2.new(0, 100, 0, -200), UDim2.fromOffset(120, 60))
	button("Tiny", UDim2.new(0.5, 0, 0.3, 0), UDim2.fromOffset(20, 20))
	button("OverA", UDim2.new(0.2, 0, 0.6, 0), UDim2.fromOffset(100, 60))
	button("OverB", UDim2.new(0.2, 40, 0.6, 20), UDim2.fromOffset(100, 60))
	button("Edge", UDim2.new(1, -60, 0.5, 0), UDim2.fromOffset(56, 56))
	local clean = button("Clean", UDim2.new(0.5, -60, 0.5, -30), UDim2.fromOffset(120, 60))
	clean.Text = "Play"
	local long = Instance.new("TextLabel")
	long.Name, long.Size, long.Position = "Cramped", UDim2.fromOffset(60, 20), UDim2.new(0.5, 0, 0.8, 0)
	long.Text, long.TextSize, long.TextWrapped = "This sentence will never fit in sixty pixels", 18, false
	long.Parent = sg
	sg.Parent = StarterGui
	task.wait(0.2)

	local ok, result = pcall(function(): string
		local vp = workspace.CurrentCamera.ViewportSize
		local phone, console = measure(StarterGui, "Phone", vp), measure(StarterGui, "Console", vp)
		local function has(list: { Finding }, rule: string, name: string): boolean
			for _, f in list do
				if f.rule == rule and string.find(f.path, "__DeviceSweepSelfTest%." .. name .. "$") then
					return true
				end
			end
			return false
		end
		local want = {
			{ phone, "off", "Offscreen" }, { phone, "small", "Tiny" }, { phone, "overlap", "OverA" },
			{ phone, "text", "Cramped" }, { console, "tvedge", "Edge" }, { console, "tvtext", "Cramped" },
		}
		local missing = {}
		for _, w in want do
			if not has(w[1], w[2], w[3]) then
				table.insert(missing, w[2] .. ":" .. w[3])
			end
		end
		for _, rule in { "off", "small", "overlap", "text", "tvedge", "tvtext" } do
			if has(phone, rule, "Clean") or has(console, rule, "Clean") then
				table.insert(missing, "false " .. rule .. ":Clean")
			end
		end
		return if #missing == 0 then "SELF-TEST PASS" else "SELF-TEST FAIL: " .. table.concat(missing, ", ")
	end)
	sg:Destroy()
	return if ok then result else "SELF-TEST ERROR: " .. tostring(result)
end

-- main
if SELF_TEST then
	return runSelfTest()
end

local sim = game:GetService("StudioDeviceSimulatorService")
if STOP then
	sim:StopSimulationAsync()
	return "Simulation stopped; Studio is back to its normal viewport."
end

type Device = { id: string, name: string, form: string, area: number, gen: number }
local all: { Device } = {}
for _, id in sim:GetDeviceListAsync() do
	local info = sim:GetDeviceInfoAsync(id)
	local gen = 0
	for n in string.gmatch(info.Name, "%d+") do
		gen = math.max(gen, tonumber(n) or 0)
	end
	if string.find(info.Name, "Pro") then
		gen += 0.5 -- prefer the Pro model of the same generation
	end
	table.insert(all, { id = id, name = info.Name, form = info.DeviceForm.Name, area = info.Width * info.Height, gen = gen })
end

local function byName(name: string): Device?
	for _, d in all do
		if d.name == name then
			return d
		end
	end
	return nil
end

local function pick(form: string, better: (Device, Device) -> boolean): Device?
	local best: Device? = nil
	for _, d in all do
		if d.form == form and (best == nil or better(d, best)) then
			best = d
		end
	end
	return best
end

local chosen: { Device } = {}
if ONLY ~= "" then
	local d = byName(ONLY)
	assert(d, "No device named " .. ONLY)
	chosen = { d }
elseif #DEVICES > 0 then
	for _, n in DEVICES do
		local d = byName(n)
		assert(d, "No device named " .. n)
		table.insert(chosen, d)
	end
else
	local newest = function(a: Device, b: Device) return a.gen > b.gen end
	for _, d in {
		pick("Phone", function(a, b) return a.area < b.area end),
		pick("Phone", newest), pick("Tablet", newest), pick("Console", newest), pick("Desktop", newest),
	} do
		if d and not table.find(chosen, d) then
			table.insert(chosen, d)
		end
	end
end

local portraitToo = StarterGui.ScreenOrientation == Enum.ScreenOrientation.Sensor
	or StarterGui.ScreenOrientation == Enum.ScreenOrientation.Portrait
local root = guiRoot()
local out = { "Measuring " .. root:GetFullName() .. " | game orientation " .. StarterGui.ScreenOrientation.Name }
for _, d in chosen do
	local orientations = { Enum.ScreenOrientation.LandscapeLeft }
	if portraitToo and d.form == "Phone" and ONLY == "" then
		table.insert(orientations, Enum.ScreenOrientation.Portrait)
	end
	for _, o in orientations do
		sim:SetOrientationAsync(o)
		sim:SetDeviceAsync(d.id)
		task.wait(0.3) -- the viewport and layout update a moment after the switch
		report(out, d.name .. " " .. o.Name, measure(root, d.form, workspace.CurrentCamera.ViewportSize))
	end
end
sim:SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft)
if ONLY == "" then
	sim:StopSimulationAsync()
	table.insert(out, "Simulation stopped; Studio is back to its normal viewport.")
else
	table.insert(out, "Left on " .. ONLY .. ". Take the screenshot, then run again with STOP = true.")
end
return table.concat(out, "\n")
