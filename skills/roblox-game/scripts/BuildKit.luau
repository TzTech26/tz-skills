--!strict
-- BuildKit: helpers to paste at the top of every building execute_luau call. Each call starts with nothing,
-- so this header re-finds the build root by name and gives one part helper plus position math.
-- Edit ROOT_NAME and the constants table; never type a world coordinate below the header.

local ROOT_NAME = "BuildRoot"
local GRID = 0.05

local function snap(n: number): number
	return math.round(n / GRID) * GRID
end

local function root(): Model
	local m = workspace:FindFirstChild(ROOT_NAME)
	if not m then
		m = Instance.new("Model")
		m.Name = ROOT_NAME
		m.Parent = workspace
	end
	return m :: Model
end

-- Find or create a Folder (or Model) child by name.
local function group(parent: Instance, name: string, class: string?): Instance
	local g = parent:FindFirstChild(name)
	if not g then
		g = Instance.new(class or "Folder")
		g.Name = name
		g.Parent = parent
	end
	return g :: Instance
end

type PartSpec = {
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	parent: Instance,
	material: Enum.Material?,
	collide: boolean?, -- default true; false for small decor
	shape: Enum.PartType?,
	castShadow: boolean?,
}

-- The only way parts get made: anchored, smooth surfaces, no Touched, Parent set last.
local function part(s: PartSpec): Part
	local p = Instance.new("Part")
	p.Name = s.name
	p.Shape = s.shape or Enum.PartType.Block
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size = s.size
	p.CFrame = s.cf
	p.Color = s.color
	p.Material = s.material or Enum.Material.SmoothPlastic
	p.CanCollide = s.collide ~= false
	p.CanTouch = false -- turn on only for parts that need Touched
	p.CanQuery = p.CanCollide -- decor stays out of raycasts (only applies when CanCollide is false)
	p.CastShadow = s.castShadow ~= false
	p.Parent = s.parent
	return p
end

-- Half of a part's world extent along a world axis (correct for rotated parts).
local function half(p: BasePart, axis: Vector3): number
	local cf, h = p.CFrame, p.Size / 2
	return math.abs(cf.RightVector:Dot(axis)) * h.X
		+ math.abs(cf.UpVector:Dot(axis)) * h.Y
		+ math.abs(cf.LookVector:Dot(axis)) * h.Z
end
local function top(p: BasePart): number
	return p.Position.Y + half(p, Vector3.yAxis)
end
local function bottom(p: BasePart): number
	return p.Position.Y - half(p, Vector3.yAxis)
end

-- One-line readback for the next call: count and bounds of a model or folder.
local function summary(g: Instance): string
	local n = 0
	for _, d in g:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	if g:IsA("Model") then
		local cf, size = g:GetBoundingBox()
		return `{g:GetFullName()} parts={n} center={cf.Position} size={size}`
	end
	return `{g:GetFullName()} parts={n}`
end

-- Names of parts that are not ours inside a planned box (run before building; Baseplate templates have a
-- SpawnLocation at the origin). The ground under the box shows up too; that one is expected.
local function siteCheck(cf: CFrame, size: Vector3): { string }
	local params = OverlapParams.new()
	params.ExcludeInstances = { root(), workspace.Terrain }
	local names = {}
	for _, p in workspace:GetPartBoundsInBox(cf, size, params) do
		table.insert(names, p:GetFullName())
	end
	return names
end

-- Wrap edits so the user can undo them in Studio (Ctrl+Z). Falls back to running plainly.
local function recorded(name: string, fn: () -> ())
	local CHS = game:GetService("ChangeHistoryService")
	local ok, id = pcall(CHS.TryBeginRecording, CHS, name)
	fn()
	if ok and id then
		CHS:FinishRecording(id, Enum.FinishRecordingOperation.Commit)
	end
end
