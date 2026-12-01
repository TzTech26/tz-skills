--!strict
-- OverlapCheck: finds parts that sink into each other and same-facing faces close enough to z-fight.
-- Run in Studio: paste this whole file into one execute_luau call (datamodel_type Edit) after setting ROOT_NAME.
-- Set SELF_TEST = true to plant a known overlap and a known coplanar pair, assert both are found, and clean up.
--
-- Overlap: each part is shrunk by TOLERANCE on every side and tested with WorldRoot:GetPartsInPart (true
-- shape), so parts that only touch are not reported. Parts thinner than 0.05 count as 0.05 thick in the query,
-- so a thin part resting on a surface is reported as an overlap; make it at least 0.05 thick. Coplanar: for block parts, any two faces of different
-- parts that point the same way, overlap in 2D, and are closer than MIN_GAP along their normal.
-- Skipped: parts with attribute OverlapOk = true, fully transparent parts, and Terrain. Coplanar is checked
-- for Shape = Block parts only; other shapes are counted as "coplanar not checked".

local ROOT_NAME = "BuildRoot" -- exact name of the build root under Workspace
local TOLERANCE = 0.01 -- studs of interpenetration that count as overlap
local MIN_GAP = 0.05 -- same-facing faces closer than this (studs) can z-fight
local MAX_LINES = 40
local SELF_TEST = false

type Face = { n: Vector3, c: Vector3, u: Vector3, hu: number, v: Vector3, hv: number }
type Result = { parts: number, overlaps: number, coplanar: number, notChecked: number, lines: { string } }

local function skip(p: BasePart): boolean
	return p:GetAttribute("OverlapOk") == true or p.Transparency >= 1 or p:IsA("Terrain")
end

local function isBlock(p: BasePart): boolean
	return p:IsA("Part") and (p :: Part).Shape == Enum.PartType.Block
end

local function faces(p: BasePart): { Face }
	local cf, h = p.CFrame, p.Size / 2
	local x, y, z = cf.RightVector, cf.UpVector, -cf.LookVector
	local out: { Face } = {}
	for _, s in { 1, -1 } do
		table.insert(out, { n = x * s, c = cf.Position + x * (s * h.X), u = y, hu = h.Y, v = z, hv = h.Z })
		table.insert(out, { n = y * s, c = cf.Position + y * (s * h.Y), u = x, hu = h.X, v = z, hv = h.Z })
		table.insert(out, { n = z * s, c = cf.Position + z * (s * h.Z), u = x, hu = h.X, v = y, hv = h.Y })
	end
	return out
end

-- Smallest overlap length of two face rectangles in their shared plane (separating axis test); <= 0 means apart.
local function rectOverlap(a: Face, b: Face): number
	local d = b.c - a.c
	local least = math.huge
	for _, ax in { a.u, a.v, b.u, b.v } do
		local ra = a.hu * math.abs(a.u:Dot(ax)) + a.hv * math.abs(a.v:Dot(ax))
		local rb = b.hu * math.abs(b.u:Dot(ax)) + b.hv * math.abs(b.v:Dot(ax))
		least = math.min(least, ra + rb - math.abs(d:Dot(ax)))
	end
	return least
end

-- Closest same-facing, 2D-overlapping face pair gap, or nil if none is under MIN_GAP.
local function coplanarGap(a: BasePart, b: BasePart): number?
	local best: number? = nil
	for _, fa in faces(a) do
		for _, fb in faces(b) do
			if fa.n:Dot(fb.n) > 0.999 then
				local gap = math.abs((fb.c - fa.c):Dot(fa.n))
				if gap < MIN_GAP - 0.001 and rectOverlap(fa, fb) > 0.01 and (best == nil or gap < best) then
					best = gap
				end
			end
		end
	end
	return best
end

local function newParams(): OverlapParams
	local params = OverlapParams.new()
	-- Include parts with CanQuery = false (decor) too; this is an edit-time check, not live game code.
	pcall(function()
		params.BruteForceAllSlow = true
	end)
	local ok = pcall(function()
		params.ExcludeInstances = { workspace.Terrain }
	end)
	if not ok then
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { workspace.Terrain }
	end
	return params
end

local function check(root: Instance): Result
	local params = newParams()
	local id: { [BasePart]: number } = {}
	local nextId = 0
	local function key(a: BasePart, b: BasePart): string
		for _, p in { a, b } do
			if not id[p] then
				nextId += 1
				id[p] = nextId
			end
		end
		return if id[a] < id[b] then id[a] .. ":" .. id[b] else id[b] .. ":" .. id[a]
	end
	local seen: { [string]: boolean } = {}
	local res: Result = { parts = 0, overlaps = 0, coplanar = 0, notChecked = 0, lines = {} }
	local function report(line: string)
		if #res.lines < MAX_LINES then
			table.insert(res.lines, line)
		end
	end

	for i, d in root:GetDescendants() do
		if i % 200 == 0 then
			task.wait() -- execute_luau freezes Studio until the script yields
		end
		if not d:IsA("BasePart") or skip(d) then
			continue
		end
		local part = d :: BasePart
		res.parts += 1

		-- Overlap: shrunken probe, true geometry.
		local probe = part:Clone()
		local hits: { BasePart } = {}
		if probe then
			probe:ClearAllChildren()
			local s = part.Size - Vector3.one * (2 * TOLERANCE)
			probe.Size = Vector3.new(math.max(s.X, 0.001), math.max(s.Y, 0.001), math.max(s.Z, 0.001))
			probe.CFrame = part.CFrame
			probe.Anchored, probe.CanCollide, probe.CanQuery, probe.CanTouch = true, false, false, false
			probe.Parent = workspace
			hits = workspace:GetPartsInPart(probe, params)
			probe:Destroy()
		end
		for _, other in hits do
			if other ~= part and other ~= probe and not skip(other) then
				local k = key(part, other)
				if not seen[k] then
					seen[k] = true
					res.overlaps += 1
					report(`OVERLAP  {part:GetFullName()}  <->  {other:GetFullName()}`)
				end
			end
		end

		-- Coplanar: neighbors within MIN_GAP, block faces only.
		if not isBlock(part) then
			res.notChecked += 1
			continue
		end
		local near = workspace:GetPartBoundsInBox(part.CFrame, part.Size + Vector3.one * (2 * MIN_GAP), params)
		for _, other in near do
			if other ~= part and isBlock(other) and not skip(other) then
				local k = key(part, other)
				if not seen[k] then
					local gap = coplanarGap(part, other)
					if gap then
						seen[k] = true
						res.coplanar += 1
						report(`COPLANAR gap={string.format("%.3f", gap)}  {part:GetFullName()}  <->  {other:GetFullName()}`)
					end
				end
			end
		end
	end
	return res
end

local function summary(r: Result): string
	local head = `parts={r.parts} overlaps={r.overlaps} coplanar={r.coplanar} coplanarNotChecked={r.notChecked}`
	return head .. (if #r.lines > 0 then "\n" .. table.concat(r.lines, "\n") else "")
end

if SELF_TEST then
	local folder = Instance.new("Folder")
	folder.Name = "OverlapCheckSelfTest"
	local base = Vector3.new(0, 800, 0) -- far from any scene
	local function block(name: string, size: Vector3, offset: Vector3)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Size, p.Position = name, true, size, base + offset
		p.Parent = folder
	end
	block("SunkA", Vector3.new(4, 4, 4), Vector3.zero)
	block("SunkB", Vector3.new(4, 4, 4), Vector3.new(2, 0, 0)) -- 2 studs into SunkA: one overlap
	block("Slab", Vector3.new(4, 1, 4), Vector3.new(20, 0, 0))
	-- 0.01 above Slab, 0.02 thick: its top is 0.03 above Slab's top (coplanar). Resting on Slab it would count as
	-- an overlap instead, because queries treat parts thinner than 0.05 as 0.05 thick.
	block("Decal", Vector3.new(2, 0.02, 2), Vector3.new(19, 0.52, 0))
	block("Box", Vector3.new(2, 0.2, 2), Vector3.new(21, 0.6, 0)) -- rests on Slab, 0.2 thick: clean contact
	folder.Parent = workspace
	local r = check(folder)
	folder:Destroy()
	assert(r.overlaps == 1 and r.coplanar == 1, "self-test failed: " .. summary(r))
	return "SELF-TEST PASS  " .. summary(r)
end

local root = workspace:FindFirstChild(ROOT_NAME)
assert(root, `no Workspace.{ROOT_NAME}`)
return summary(check(root))
