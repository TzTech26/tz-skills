--!strict
-- UiScan: counts the GUI "slop" tells in a Roblox place. Paste the whole file into one execute_luau call
-- (datamodel_type Edit). Set ROOT to what to scan; scripts under StarterPlayer and the root are read for
-- looping tweens. A flag is a question: fix it or write down why it stays.
-- SELF_TEST = true builds a sloppy and a clean ScreenGui under StarterGui, asserts the flags, and removes both.

local ROOT: Instance = game:GetService("StarterGui") -- during a playtest (Client): Players.LocalPlayer.PlayerGui
-- Top-level GUIs that are not yours (admin panels, topbar libraries) swamp the counts; skip them by name pattern.
local EXCLUDE = { "^HDAdmin", "^Topbar", "^Freecam", "^Cmdr", "^Adonis" }
local SELF_TEST = false

local MAX = { -- hits that are fine before it is a flag
	["default-font"] = 0, emoji = 0, ["font-variety"] = 3, ["black-stroke"] = 2, ["multi-stop-gradient"] = 0,
	gradient = 2, ["pill-panel"] = 0, ["radius-variety"] = 4, ["card-in-card"] = 2, ["text-scaled"] = 3,
	["side-border"] = 2, ["rainbow-buttons"] = 0, ["layout-no-padding"] = 2, ["idle-tween"] = 0, wordy = 0,
}
local TELL = { ["default-font"] = 10, emoji = 2, ["font-variety"] = 10, ["black-stroke"] = 18, ["multi-stop-gradient"] = 1,
	gradient = 1, ["pill-panel"] = 8, ["radius-variety"] = 8, ["card-in-card"] = 6, ["text-scaled"] = 9,
	["side-border"] = 16, ["rainbow-buttons"] = 11, ["layout-no-padding"] = 9, ["idle-tween"] = 17, wordy = 5 }

type Result = { counts: { [string]: number }, where: { [string]: { string } }, families: { [string]: number }, flags: { string } }

local function isText(o: Instance): boolean
	return o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
end

local function hasEmoji(s: string): boolean
	local ok, found = pcall(function()
		for _, c in utf8.codes(s) do
			if (c >= 0x1F300 and c <= 0x1FAFF) or (c >= 0x2600 and c <= 0x27BF) or (c >= 0x1F000 and c <= 0x1F2FF) then
				return true
			end
		end
		return false
	end)
	return ok and found == true
end

local function isCard(o: Instance): boolean
	return (o:IsA("Frame") or o:IsA("ScrollingFrame")) and (o :: GuiObject).BackgroundTransparency < 0.9
		and o:FindFirstChildOfClass("UICorner") ~= nil
end

local function scan(root: Instance, readScripts: boolean?): Result
	local r: Result = { counts = {}, where = {}, families = {}, flags = {} }
	for id in MAX do r.counts[id] = 0; r.where[id] = {} end
	local radii: { [string]: boolean } = {}
	local function hit(id: string, inst: Instance)
		r.counts[id] += 1
		if #r.where[id] < 3 then table.insert(r.where[id], inst:GetFullName()) end
	end

	local buttonColors: { [Instance]: { [string]: boolean } } = {} -- per ScreenGui: distinct loud button fills
	local all: { Instance } = {}
	for _, top in root:GetChildren() do
		local skipIt = false
		for _, pat in EXCLUDE do
			if top.Name:find(pat) then skipIt = true end
		end
		if not skipIt then
			table.insert(all, top)
			for _, d in top:GetDescendants() do table.insert(all, d) end
		end
	end
	for i, o in all do
		if i % 500 == 0 then task.wait() end
		if isText(o) and (o :: TextLabel).Text ~= "" then -- empty text (container buttons) shows no font
			local t = o :: TextLabel
			local fam = string.lower(t.FontFace.Family)
			local short = fam:match("families/(.-)%.json") or fam
			r.families[short] = (r.families[short] or 0) + 1
			if fam:find("legacy") or fam:find("arial") or fam:find("sourcesans") then hit("default-font", o) end
			if hasEmoji(t.Text) then hit("emoji", o) end
			if t.TextScaled then hit("text-scaled", o) end
			-- More than two sentences or 160 characters on one label is usually padding (tell #5).
			local _, sentences = (t.Text .. " "):gsub("[%.!?]+[%s\"')]", "")
			if not o:IsA("TextBox") and (sentences > 2 or (utf8.len(t.Text) or 0) > 160) then hit("wordy", o) end
		end
		if o:IsA("UIStroke") then
			local c = o.Color
			local lum = 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
			if lum < 0.12 and o.Thickness > 2 then hit("black-stroke", o) end
		elseif o:IsA("UIGradient") then
			hit("gradient", o)
			if #o.Color.Keypoints > 2 then hit("multi-stop-gradient", o) end
		elseif o:IsA("UICorner") then
			local cr = o.CornerRadius
			radii[`{cr.Scale}/{cr.Offset}`] = true
			local p = o.Parent
			if cr.Scale >= 0.5 and p and (p:IsA("Frame") or p:IsA("ScrollingFrame")) then
				local s = (p :: GuiObject).AbsoluteSize
				if s.X > 160 and s.Y > 60 then hit("pill-panel", p) end
			end
		elseif o:IsA("UIListLayout") or o:IsA("UIGridLayout") then
			local p = o.Parent
			if p and p:IsA("GuiObject") and not p:FindFirstChildOfClass("UIPadding") then hit("layout-no-padding", p) end
		end
		if isCard(o) then
			local a = o.Parent
			while a and a:IsA("GuiObject") do
				if isCard(a) then hit("card-in-card", o); break end
				a = a.Parent
			end
		end
		if o:IsA("Frame") then
			local s, p = o.AbsoluteSize, o.Parent
			if s.X > 0 and s.X <= 6 and s.Y >= 16 and o.BackgroundTransparency < 0.5 and p and p:IsA("GuiObject") and p.AbsoluteSize.X > 100 then
				hit("side-border", o)
			end
		end
		if o:IsA("GuiButton") and o.Visible and o.BackgroundTransparency < 0.5 then
			local h, s, v = o.BackgroundColor3:ToHSV()
			if s >= 0.45 and v >= 0.35 then
				local gui = o:FindFirstAncestorWhichIsA("LayerCollector")
				if gui then
					buttonColors[gui] = buttonColors[gui] or {}
					buttonColors[gui][string.format("%.2f", h)] = true
				end
			end
		end
	end
	for gui, colors in buttonColors do
		local n = 0
		for _ in colors do n += 1 end
		if n >= 3 then hit("rainbow-buttons", gui) end -- three or more different loud button colours on one screen
	end
	local nr = 0
	for _ in radii do nr += 1 end
	r.counts["radius-variety"] = nr
	local nf = 0
	for _ in r.families do nf += 1 end
	r.counts["font-variety"] = nf

	-- Looping tweens (RepeatCount -1) in client scripts: idle floating and pulsing.
	local scriptRoots = if readScripts == false then {} else { root, game:GetService("StarterPlayer"), game:GetService("ReplicatedStorage") }
	for _, sr in scriptRoots do
		for _, s in sr:GetDescendants() do
			if s:IsA("LuaSourceContainer") then
				local ok, src = pcall(function() return (s :: any).Source end)
				if ok and type(src) == "string" then
					for args in src:gmatch("TweenInfo%.new(%b())") do
						if args:find("%-1") then hit("idle-tween", s) end
					end
				end
			end
		end
	end

	for id, n in r.counts do
		if n > MAX[id] then table.insert(r.flags, id) end
	end
	table.sort(r.flags)
	return r
end

local function report(r: Result): string
	local lines = {}
	for id, n in r.counts do
		if n > 0 then
			local mark = if n > MAX[id] then "FLAG" else "ok  "
			table.insert(lines, `{mark} {id} (tell #{TELL[id]}) count {n}, fine up to {MAX[id]}  {table.concat(r.where[id], " | ")}`)
		end
	end
	table.sort(lines)
	local fams = {}
	for f, n in r.families do table.insert(fams, `{f}={n}`) end
	table.insert(lines, "fonts: " .. table.concat(fams, ", "))
	table.insert(lines, if #r.flags > 0 then `{#r.flags} flagged: {table.concat(r.flags, ", ")}` else "No flags. Still do the screenshot review.")
	return table.concat(lines, "\n")
end

if SELF_TEST then
	local SG = game:GetService("StarterGui")
	local function make(class: string, props: { [string]: any }, parent: Instance): Instance
		local o = Instance.new(class)
		for k, v in props do (o :: any)[k] = v end
		o.Parent = parent
		return o
	end
	local function screen(name: string): ScreenGui
		return make("ScreenGui", { Name = name }, SG) :: ScreenGui
	end
	local bad, good = screen("UiScanSelfTest_Slop"), screen("UiScanSelfTest_Clean")
	-- Slop: default font, emoji, pill panel, three loud colours, black strokes, rainbow gradient, padded copy.
	local panel = make("Frame", { Size = UDim2.fromOffset(320, 220), BackgroundColor3 = Color3.fromRGB(40, 40, 60) }, bad)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, panel)
	make("TextLabel", { Text = "Shop 🛒", FontFace = Font.fromEnum(Enum.Font.Legacy), Size = UDim2.fromOffset(200, 40) }, panel)
	for i, c in { Color3.fromRGB(230, 60, 60), Color3.fromRGB(60, 200, 90), Color3.fromRGB(60, 120, 230) } do
		local b = make("TextButton", { Text = "Buy", BackgroundColor3 = c, Position = UDim2.fromOffset(10, 60 + i * 40), Size = UDim2.fromOffset(120, 32) }, panel)
		make("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	end
	make("TextLabel", { Text = "Picks a preset for this device and keeps checking it. It moves up when there is room. Settings stay on this device only.",
		FontFace = Font.fromEnum(Enum.Font.BuilderSans), Size = UDim2.fromOffset(300, 60), Position = UDim2.fromOffset(10, 200) }, panel)
	make("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 0, 0)),
		ColorSequenceKeypoint.new(0.5, Color3.new(0, 1, 0)), ColorSequenceKeypoint.new(1, Color3.new(0, 0, 1)) }) }, panel)
	-- Clean: Builder Sans, one accent button and one quiet button, small radius, thin tinted stroke.
	local card = make("Frame", { Size = UDim2.fromOffset(320, 220), BackgroundColor3 = Color3.fromRGB(34, 37, 44) }, good)
	make("UICorner", { CornerRadius = UDim.new(0, 14) }, card)
	make("UIStroke", { Color = Color3.fromRGB(58, 62, 72), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
	make("TextLabel", { Text = "Shop", FontFace = Font.fromEnum(Enum.Font.BuilderSansBold), Size = UDim2.fromOffset(200, 40), BackgroundTransparency = 1 }, card)
	local buy = make("TextButton", { Text = "Buy", FontFace = Font.fromEnum(Enum.Font.BuilderSansBold), BackgroundColor3 = Color3.fromRGB(255, 176, 32), Size = UDim2.fromOffset(120, 36), Position = UDim2.fromOffset(16, 120) }, card)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, buy)
	local back = make("TextButton", { Text = "Back", FontFace = Font.fromEnum(Enum.Font.BuilderSansMedium), BackgroundColor3 = Color3.fromRGB(58, 62, 72), Size = UDim2.fromOffset(120, 36), Position = UDim2.fromOffset(150, 120) }, card)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, back)
	task.wait() -- let AbsoluteSize settle
	local rb, rg = scan(bad, false), scan(good, false)
	bad:Destroy(); good:Destroy()
	local want = { "default-font", "emoji", "pill-panel", "rainbow-buttons", "black-stroke", "multi-stop-gradient", "wordy" }
	for _, id in want do
		assert(table.find(rb.flags, id), `self-test: slop sample not flagged for {id}\n{report(rb)}`)
	end
	assert(#rg.flags == 0, `self-test: clean sample flagged\n{report(rg)}`)
	return `SELF-TEST PASS: slop sample flagged {#rb.flags} rules, clean sample none`
end

return report(scan(ROOT))
