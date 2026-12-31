-- Studio Edit Script: Connect all 4 Surface Watchtowers with elevated Wooden+Ice Ladder-Bridge Lines
local Workspace = game:GetService("Workspace")
local arena = Workspace:WaitForChild("SnowDuckArena")
local extras = arena:WaitForChild("ArenaPlaygroundExtras")
local towersFolder = extras:WaitForChild("SurfaceWatchtowers")

-- Open corner passages on all 4 Watchtowers so players walk smoothly onto the bridge lines
for _, tower in ipairs(towersFolder:GetChildren()) do
	for _, c in ipairs(tower:GetChildren()) do
		if c:IsA("BasePart") and (string.sub(c.Name, 1, 8) == "Parapet_" or string.sub(c.Name, 1, 12) == "ParapetTrim_") then
			if c.Size.X > 12 then
				c.Size = Vector3.new(7.8, c.Size.Y, c.Size.Z)
			elseif c.Size.Z > 12 then
				c.Size = Vector3.new(c.Size.X, c.Size.Y, 7.8)
			end
		end
	end
end

local oldBridges = extras:FindFirstChild("TowerBridgeLines")
if oldBridges then oldBridges:Destroy() end

local bridgesFolder = Instance.new("Folder")
bridgesFolder.Name = "TowerBridgeLines"
bridgesFolder.Parent = extras

local WOOD_DARK  = Color3.fromRGB(138, 96, 66)
local WOOD_LIGHT = Color3.fromRGB(184, 140, 102)
local ICE_TRIM   = Color3.fromRGB(158, 214, 248)
local ROPE_COLOR = Color3.fromRGB(230, 212, 178)

local function makePart(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local BRIDGE_Y = 16.0
local BRIDGE_SPAN = 72.0
local BRIDGE_W = 5.4

local LINES = {
	{ name = "BridgeLine_North", center = Vector3.new(0, BRIDGE_Y, -44), yaw = 0 },
	{ name = "BridgeLine_South", center = Vector3.new(0, BRIDGE_Y,  44), yaw = 0 },
	{ name = "BridgeLine_East",  center = Vector3.new( 44, BRIDGE_Y, 0), yaw = math.rad(90) },
	{ name = "BridgeLine_West",  center = Vector3.new(-44, BRIDGE_Y, 0), yaw = math.rad(90) },
}

for _, line in ipairs(LINES) do
	local model = Instance.new("Model")
	model.Name = line.name
	model.Parent = bridgesFolder

	local cf = CFrame.new(line.center) * CFrame.Angles(0, line.yaw, 0)

	-- Smooth invisible walkable deck on top of the ladder rungs (zero foot snagging when running/sliding)
	makePart({
		Name = "BridgeWalkway",
		Size = Vector3.new(BRIDGE_SPAN, 0.35, BRIDGE_W),
		CFrame = cf * CFrame.new(0, 0.25, 0),
		Transparency = 1,
		CanCollide = true,
		CanQuery = false,
	}, model)

	for _, sz in ipairs({ -BRIDGE_W * 0.5, BRIDGE_W * 0.5 }) do
		makePart({
			Name = "LadderStringer",
			Size = Vector3.new(BRIDGE_SPAN, 0.55, 0.55),
			CFrame = cf * CFrame.new(0, 0, sz),
			Color = WOOD_DARK,
			Material = Enum.Material.Wood,
			CanCollide = false,
		}, model)
		makePart({
			Name = "Handrail",
			Size = Vector3.new(BRIDGE_SPAN, 0.22, 0.22),
			CFrame = cf * CFrame.new(0, 2.2, sz),
			Color = ROPE_COLOR,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		}, model)
	end

	local step = 2.4
	local halfSpan = BRIDGE_SPAN * 0.5
	local rungIdx = 0
	for x = -halfSpan + 1.2, halfSpan - 1.2, step do
		rungIdx += 1
		makePart({
			Name = "LadderRung_" .. rungIdx,
			Size = Vector3.new(0.85, 0.32, BRIDGE_W - 0.3),
			CFrame = cf * CFrame.new(x, 0.06, 0),
			Color = if (rungIdx % 4 == 0) then ICE_TRIM else WOOD_LIGHT,
			Material = if (rungIdx % 4 == 0) then Enum.Material.Ice else Enum.Material.Wood,
			CanCollide = false,
		}, model)

		if rungIdx % 5 == 0 then
			for _, sz in ipairs({ -BRIDGE_W * 0.5, BRIDGE_W * 0.5 }) do
				makePart({
					Name = "RailPost",
					Size = Vector3.new(0.32, 2.4, 0.32),
					CFrame = cf * CFrame.new(x, 1.15, sz),
					Color = WOOD_DARK,
					Material = Enum.Material.Wood,
					CanCollide = false,
				}, model)
			end
		end
	end
end
