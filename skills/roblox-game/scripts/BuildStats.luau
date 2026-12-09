--!strict
-- BuildStats: numbers that catch a low-effort build. Paste whole into execute_luau (Edit). Read-only.
-- Reports plain faces (big surfaces with nothing on or in front of them), color and material counts, lights,
-- mesh settings that cost performance, and Lighting setup. Pair it with screenshots: numbers catch emptiness
-- and sameness that a picture review misses; pictures catch what numbers cannot.
-- SELF_TEST = true builds two walls inside a temporary WorldModel in ServerStorage, checks that the bare one is
-- flagged and the dressed one is not, then destroys it. Nothing touches Workspace.

local ROOT_NAME = "Build" -- a Model or Folder in Workspace; "" scans the whole Workspace
local PLAIN_AREA = 64 -- studs^2; a face at least this big with nothing on it or in front of it is "plain"
local SELF_TEST = false

local Lighting = game:GetService("Lighting")

type Stats = { parts: number, colors: number, materials: number, meshes: number, precise: number, lights: number,
	neon: number, plain: { string }, plainArea: number, faceArea: number, warnings: { string } }

local FACES = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Top }

local function stats(root: Instance, world: WorldRoot): Stats
	local s: Stats = { parts = 0, colors = 0, materials = 0, meshes = 0, precise = 0, lights = 0, neon = 0, plain = {},
		plainArea = 0, faceArea = 0, warnings = {} }
	local colors, materials = {}, {}
	local mine: { [Instance]: boolean } = {}
	local parts: { BasePart } = {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not d:IsA("Terrain") and d.Transparency < 1 then
			table.insert(parts, d); mine[d] = true
		elseif d:IsA("Light") then
			s.lights += 1
		end
	end
	local params = OverlapParams.new()
	params.BruteForceAllSlow = true -- edit-time only: also finds decor with CanQuery off
	for i, p in parts do
		if i % 300 == 0 then task.wait() end
		s.parts += 1
		colors[p.Color:ToHex()] = true
		materials[p.Material] = true
		if p.Material == Enum.Material.Neon then s.neon += 1 end
		if p:IsA("MeshPart") then
			s.meshes += 1
			if p.RenderFidelity == Enum.RenderFidelity.Precise then s.precise += 1 end
		end
		if p:IsA("Part") and p.Shape == Enum.PartType.Block then
			for _, face in FACES do -- bottoms are skipped: rarely seen
				local n = Vector3.fromNormalId(face)
				local tangent = Vector3.one - n:Abs()
				local dims = p.Size * tangent
				local area = (if dims.X > 0 then dims.X else 1) * (if dims.Y > 0 then dims.Y else 1) * (if dims.Z > 0 then dims.Z else 1)
				if area >= PLAIN_AREA then
					s.faceArea += area
					local depth = 1.5
					local cf = p.CFrame * CFrame.new(n * (p.Size * n:Abs()).Magnitude / 2 + n * (depth / 2))
					local size = dims * 0.9 + n:Abs() * depth
					params.FilterDescendantsInstances = { p }
					params.FilterType = Enum.RaycastFilterType.Exclude
					local dressed = false
					for _, q in world:GetPartBoundsInBox(cf, size, params) do
						if mine[q] then dressed = true; break end
					end
					if not dressed then
						s.plainArea += area
						if #s.plain < 8 then table.insert(s.plain, `{p:GetFullName()}:{face.Name} ({math.floor(area)} sq)`) end
					end
				end
			end
		end
	end
	for _ in colors do s.colors += 1 end
	for _ in materials do s.materials += 1 end

	local w = s.warnings
	if s.colors < 3 then table.insert(w, `only {s.colors} colors: add tones (darker and lighter of each role)`) end
	if s.colors > 14 then table.insert(w, `{s.colors} colors: palette not held`) end
	if s.materials < 2 then table.insert(w, "one material everywhere: vary floor, walls, trim, metal") end
	if s.plainArea > 0 and s.plainArea / math.max(s.faceArea, 1) > 0.25 then
		table.insert(w, `{math.floor(100 * s.plainArea / s.faceArea)}% of large surface area is plain: add trim, panels or objects`)
	end
	if s.precise > 0 then table.insert(w, `{s.precise} MeshParts with RenderFidelity Precise: use Automatic`) end
	if s.neon > 0 and s.lights == 0 then table.insert(w, "Neon parts but no Light objects: neon alone lights nothing") end
	if not Lighting:FindFirstChildOfClass("Atmosphere") then table.insert(w, "no Atmosphere in Lighting: no depth haze") end
	return s
end

local function report(s: Stats): string
	local lines = {
		`parts {s.parts}  colors {s.colors}  materials {s.materials}  meshes {s.meshes}  lights {s.lights}  neon {s.neon}`,
		`plain faces {#s.plain}{if #s.plain >= 8 then "+" else ""}: {math.floor(s.plainArea)} of {math.floor(s.faceArea)} sq of large faces`,
	}
	for _, f in s.plain do table.insert(lines, "  plain " .. f) end
	for _, m in s.warnings do table.insert(lines, "WARN " .. m) end
	if #s.warnings == 0 then table.insert(lines, "No warnings. Still do the screenshot critique.") end
	return table.concat(lines, "\n")
end

if SELF_TEST then
	local wm = Instance.new("WorldModel")
	wm.Name = "BuildStatsSelfTest"
	local function part(name: string, size: Vector3, cf: CFrame, color: Color3?, mat: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Anchored = name, size, cf, true
		p.Color = color or Color3.fromRGB(120, 110, 100)
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Parent = wm
		return p
	end
	part("Bare", Vector3.new(20, 10, 1), CFrame.new(0, 5, 0))
	local dressedCf = CFrame.new(40, 5, 0)
	part("Dressed", Vector3.new(20, 10, 1), dressedCf, Color3.fromRGB(90, 80, 70), Enum.Material.Brick)
	for col = -1, 1 do -- panels on the front (-Z) face, each under PLAIN_AREA
		for row = -1, 0 do
			part("Panel", Vector3.new(5, 3.5, 0.3), dressedCf * CFrame.new(col * 6, 1.8 + row * 4, -0.65), Color3.fromRGB(60, 55, 50))
		end
	end
	wm.Parent = game:GetService("ServerStorage")
	local ok, s = pcall(stats, wm, wm)
	wm:Destroy()
	assert(ok, s)
	local out = report(s :: Stats)
	local function has(needle: string): boolean
		for _, f in (s :: Stats).plain do if f:find(needle, 1, true) then return true end end
		return false
	end
	assert(has("Bare:Front") and has("Bare:Back"), "self-test: bare wall not flagged\n" .. out)
	assert(not has("Dressed:Front"), "self-test: dressed face flagged\n" .. out)
	return "SELF-TEST PASS\n" .. out
end

local root = if ROOT_NAME == "" then workspace else workspace:FindFirstChild(ROOT_NAME)
assert(root, `no {ROOT_NAME} in Workspace`)
return report(stats(root, workspace))
