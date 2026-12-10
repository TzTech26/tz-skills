-- Poses copies of the player's avatar for a thumbnail. Paste into execute_luau, datamodel Client, during a
-- playtest with the character spawned. Nothing is saved: stopping the playtest removes everything.
-- Run order: STEP "stage", capture (picture), STEP "mask", capture (same view in flat colours).
-- STEP "beauty" goes back to the normal look. SHOT, CAM, FACE and OTHER_LOOK are one example: write your own.
--
-- Exact 1920x1080 captures. Run in Edit before the playtest:
--   local svc = game:GetService("StudioDeviceSimulatorService")
--   svc:SetDeviceAsync(svc:CreateDeviceAsync({ Name = "Thumb_1920x1080", Width = 1920, Height = 1080, PixelDensity = 96, DeviceForm = Enum.DeviceForm.Desktop }))
--   task.wait(0.3)
--   svc:SetScalingModeAsync(Enum.DeviceSimulatorScalingMode.ActualResolution)
-- Run in Edit after it (the scaling mode and the device persist):
--   svc:SetScalingModeAsync(Enum.DeviceSimulatorScalingMode.FitToWindow)
--   svc:StopSimulationAsync()
--   svc:RemoveDeviceAsync("Thumb_1920x1080")
local STEP = "stage" -- "stage" | "mask" | "beauty"

-- The shot. Positions are studs from the hero: +X is the hero's right, +Y up, -Z the way the hero faces.
-- kind: "hero" (magenta in the mask) or "other" (green in the mask).
local SHOT = {
	{ kind = "hero", pose = "leap", pos = Vector3.new(0, 0, 0), yaw = 0, roll = 5 },
	{ kind = "other", pose = "reach", pos = Vector3.new(3.7, 0, 5.5), yaw = 14 },
	{ kind = "other", pose = "reach", pos = Vector3.new(-3, -0.5, 6), yaw = -12 },
	{ kind = "other", pose = "sprint", pos = Vector3.new(7, -1, 12), yaw = 14 },
	{ kind = "other", pose = "leap", pos = Vector3.new(1.5, 1.7, 14), yaw = 4 },
}
local LIFT = 6 -- hero height above where the character stands
-- Camera: in front of the hero, below chest height, looking slightly up, tilted.
local CAM = { pos = Vector3.new(0.3, -3, -10.5), look = Vector3.new(3, 0, 8), fov = 46, tilt = 6 }
-- How the others look: a flat fill and edge, or nil for the avatar's normal look.
local OTHER_LOOK = { fill = Color3.fromRGB(10, 6, 14), edge = Color3.fromRGB(255, 30, 45) }
local FACE = { JawDrop = 1, LeftLipCornerDown = 1, RightLipCornerDown = 1, LeftLipCornerPuller = 0, RightLipCornerPuller = 0 }

-- Joint angles in degrees (x, y, z). Hip and shoulder +x swing forward, knee -x bends, elbow +x bends.
local POSES = {
	sprint = { Root = { -14, 0, 0 }, Waist = { -8, 12, 0 }, Neck = { 16, -6, 0 }, RightHip = { 78, 0, 0 }, RightKnee = { -85, 0, 0 }, LeftHip = { -30, 0, 0 }, LeftKnee = { -70, 0, 0 }, LeftAnkle = { -25, 0, 0 }, RightShoulder = { -55, 0, 12 }, RightElbow = { 85, 0, 0 }, LeftShoulder = { 75, 0, -10 }, LeftElbow = { 80, 0, 0 } },
	leap = { Root = { -12, 0, 0 }, Waist = { -6, -10, 0 }, Neck = { 16, 8, 0 }, RightHip = { 80, 0, 8 }, RightKnee = { -85, 0, 0 }, LeftHip = { -40, 0, -8 }, LeftKnee = { -50, 0, 0 }, LeftAnkle = { -30, 0, 0 }, RightShoulder = { 30, 0, 100 }, RightElbow = { 50, 0, 0 }, LeftShoulder = { 125, 0, -40 }, LeftElbow = { 35, 0, 0 } },
	reach = { Root = { -22, 0, 0 }, Waist = { -12, 0, 0 }, Neck = { 24, 0, 0 }, RightHip = { 65, 0, 0 }, RightKnee = { -80, 0, 0 }, LeftHip = { -35, 0, 0 }, LeftKnee = { -55, 0, 0 }, RightShoulder = { 125, 0, 20 }, RightElbow = { 20, 0, 0 }, LeftShoulder = { 100, 0, -25 }, LeftElbow = { 35, 0, 0 } },
}

local Lighting, player, rad = game:GetService("Lighting"), game:GetService("Players").LocalPlayer, math.rad

-- Flat colour over a figure; no fill removes it.
local function paint(m, fill, edge, transparency)
	local h = m:FindFirstChildOfClass("Highlight")
	if not fill then
		if h then h:Destroy() end
		return
	end
	h = h or Instance.new("Highlight")
	h.FillColor, h.OutlineColor, h.FillTransparency, h.OutlineTransparency = fill, edge, transparency, 0
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = m
end
local function normalLook(m)
	local look = m.Name == "other" and OTHER_LOOK or {}
	paint(m, look.fill, look.edge, 0.03)
end

if STEP ~= "stage" then
	assert(STEP == "mask" or STEP == "beauty", "unknown STEP")
	for _, m in workspace.ThumbStage:GetChildren() do
		if STEP == "mask" then
			local c = if m.Name == "hero" then Color3.new(1, 0, 1) else Color3.new(0, 1, 0)
			paint(m, c, c, 0)
		else
			normalLook(m)
		end
	end
	task.wait(0.3)
	return STEP
end

local char = player.Character
assert(char and char:FindFirstChild("HumanoidRootPart"), "spawn the character first")
for _, g in player.PlayerGui:GetChildren() do
	if g:IsA("ScreenGui") then g.Enabled = false end
end
local old = workspace:FindFirstChild("ThumbStage")
if old then old:Destroy() end
local folder = Instance.new("Folder")
folder.Name = "ThumbStage"
folder.Parent = workspace
char.Archivable = true

-- Anchors every part and places it joint by joint, so no animation or physics can move the pose.
local function rig(e, cf)
	assert(e.kind == "hero" or e.kind == "other", "kind must be hero or other")
	local pose = assert(POSES[e.pose], "no such pose: " .. tostring(e.pose))
	local m = char:Clone()
	m.Name = e.kind
	for _, d in m:GetDescendants() do
		if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("ForceField") then d:Destroy() end
	end
	local hum = m:FindFirstChildOfClass("Humanoid") -- keep it: without a Humanoid, shirts, pants and skin colour do not draw
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.BreakJointsOnDeath, hum.RequiresNeck, hum.EvaluateStateMachine = false, false, false
	local worn, joints = {}, {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.LocalTransparencyModifier = true, false, 0
			if d.Parent:IsA("Accessory") then
				-- The body part that wears it: RigidConstraint on upgraded avatars, Weld on older ones.
				local rigid, weld = d:FindFirstChild("AccessoryRigidConstraint"), d:FindFirstChild("AccessoryWeld")
				local body = rigid and rigid.Attachment1 and rigid.Attachment1.Parent or weld and weld.Part1 or m.Head
				worn[d] = { body, body.CFrame:ToObjectSpace(d.CFrame) }
			end
		elseif d:IsA("AnimationConstraint") then -- R15 joints; all R15 avatars have them from 2027-02-18
			table.insert(joints, d)
		end
	end
	assert(#joints > 0, "no AnimationConstraint joints: turn on StarterPlayer.AvatarJointUpgrade (R6 is not supported)")
	m.HumanoidRootPart.CFrame = cf
	local placed, left = { [m.HumanoidRootPart] = true }, #joints
	for _ = 1, #joints do
		for i, j in joints do
			if j and placed[j.Attachment0.Parent] then
				local a = pose[j.Name] or { 0, 0, 0 }
				j.Attachment1.Parent.CFrame = j.Attachment0.Parent.CFrame * j.Attachment0.CFrame * CFrame.Angles(rad(a[1]), rad(a[2]), rad(a[3])) * j.Attachment1.CFrame:Inverse()
				placed[j.Attachment1.Parent] = true
				joints[i] = false
				left -= 1
			end
		end
	end
	assert(left == 0, left .. " joints not placed")
	for p, w in worn do p.CFrame = w[1].CFrame * w[2] end
	for _, d in m:GetDescendants() do
		if d:IsA("AnimationConstraint") then d.Enabled = false end
	end
	normalLook(m)
	if e.kind == "hero" then
		local face = m.Head:FindFirstChildOfClass("FaceControls")
		for k, v in if face then FACE else {} do face[k] = v end
	end
	m.Parent = folder
end

local base = CFrame.new(char:GetPivot().Position + Vector3.new(0, LIFT, 0)) * CFrame.Angles(0, select(2, char:GetPivot():ToOrientation()), 0)
for _, e in SHOT do
	rig(e, base * CFrame.new(e.pos) * CFrame.Angles(0, rad(e.yaw or 0), rad(e.roll or 0)))
end
for _, d in char:GetDescendants() do
	if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end
end

-- Sun behind the camera and to one side, so the face is lit.
local want = (base:VectorToWorldSpace(Vector3.new(-0.45, 0.6, -0.66))).Unit
local best, bestDot = nil, -2
for lat = -180, 180, 20 do
	for t = 6.5, 17.5, 0.5 do
		Lighting.GeographicLatitude, Lighting.ClockTime = lat, t
		local dot = Lighting:GetSunDirection():Dot(want)
		if dot > bestDot then best, bestDot = { lat, t }, dot end
	end
end
Lighting.GeographicLatitude, Lighting.ClockTime = best[1], best[2]
local cc = Lighting:FindFirstChild("ThumbGrade") or Instance.new("ColorCorrectionEffect")
cc.Name, cc.Saturation, cc.Contrast, cc.Brightness, cc.Parent = "ThumbGrade", 0.35, 0.18, 0.02, Lighting
for _, d in Lighting:GetChildren() do
	if d:IsA("DepthOfFieldEffect") then d.Enabled = false end
end

-- Set every frame after the player's camera script, which otherwise takes the camera back.
local RunService, cam = game:GetService("RunService"), workspace.CurrentCamera
local view = CFrame.lookAt(base:PointToWorldSpace(CAM.pos), base:PointToWorldSpace(CAM.look)) * CFrame.Angles(0, 0, rad(CAM.tilt))
pcall(RunService.UnbindFromRenderStep, RunService, "ThumbCam")
RunService:BindToRenderStep("ThumbCam", Enum.RenderPriority.Last.Value, function()
	cam.CameraType, cam.FieldOfView, cam.CFrame = Enum.CameraType.Scriptable, CAM.fov, view
end)
task.wait(0.3)
return ("staged %d figures, sun match %.2f"):format(#SHOT, bestDot)
