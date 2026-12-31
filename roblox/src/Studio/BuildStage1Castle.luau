-- Stage 1: Snow Plain & 4-Row x 6-Slot Snow Duck Castle Builder
-- Executed via Roblox Studio MCP on Edit DataModel (Place1).

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local existing = Workspace:FindFirstChild("SnowDuckWorld")
if existing then
	existing:Destroy()
end

-- 1. Soft pastel snow plain (avoids pure white blowout)
local baseplate = Workspace:FindFirstChild("Baseplate")
if baseplate and baseplate:IsA("BasePart") then
	baseplate.Size = Vector3.new(360, 2, 360)
	baseplate.Position = Vector3.new(0, -1, 0)
	baseplate.Color = Color3.fromRGB(222, 235, 248)
	baseplate.Material = Enum.Material.Snow
	baseplate.Anchored = true
	baseplate.TopSurface = Enum.SurfaceType.Smooth
	local tex = baseplate:FindFirstChildOfClass("Texture")
	if tex then tex:Destroy() end
end

-- 2. Flush invisible SpawnLocation in front courtyard (zero trip edge)
local spawn = Workspace:FindFirstChild("SpawnLocation")
if spawn and spawn:IsA("SpawnLocation") then
	spawn.Size = Vector3.new(8, 0.1, 8)
	spawn.Position = Vector3.new(0, 0.05, 28)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Anchored = true
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then decal:Destroy() end
end

-- 3. Winter Lighting & Atmosphere
Lighting.ClockTime = 10.5
Lighting.Brightness = 2.0
Lighting.Ambient = Color3.fromRGB(165, 185, 210)
Lighting.OutdoorAmbient = Color3.fromRGB(180, 200, 224)
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.35

local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmo.Density = 0.22
atmo.Offset = 0.25
atmo.Color = Color3.fromRGB(214, 232, 248)
atmo.Decay = Color3.fromRGB(166, 198, 230)
atmo.Glare = 0.1
atmo.Haze = 1.2
atmo.Parent = Lighting

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = props.Material or Enum.Material.SmoothPlastic
	p.Shape = props.Shape or Enum.PartType.Block
	p.Size = props.Size
	p.Color = props.Color
	p.CanCollide = if props.CanCollide ~= nil then props.CanCollide else true
	if props.CFrame then
		p.CFrame = props.CFrame
	else
		p.Position = props.Position
	end
	p.Name = props.Name or "Part"
	p.Parent = props.Parent
	return p
end

local worldFolder = Instance.new("Folder")
worldFolder.Name = "SnowDuckWorld"

-- 4. Distant Low-Poly Snow Hills
local hillsFolder = Instance.new("Folder")
hillsFolder.Name = "DistantHills"
hillsFolder.Parent = worldFolder

local hillSpecs = {
	{ pos = Vector3.new(-90, -14, -95), size = Vector3.new(110, 48, 80), color = Color3.fromRGB(204, 224, 242) },
	{ pos = Vector3.new(0, -12, -115),  size = Vector3.new(130, 56, 85), color = Color3.fromRGB(196, 218, 238) },
	{ pos = Vector3.new(95, -14, -90),  size = Vector3.new(115, 50, 80), color = Color3.fromRGB(208, 227, 244) },
	{ pos = Vector3.new(-115, -16, 15), size = Vector3.new(95, 42, 100), color = Color3.fromRGB(210, 228, 244) },
	{ pos = Vector3.new(115, -16, 20),  size = Vector3.new(95, 44, 100), color = Color3.fromRGB(206, 225, 243) },
	{ pos = Vector3.new(0, -18, 125),   size = Vector3.new(140, 46, 85), color = Color3.fromRGB(212, 230, 246) },
}
for i, h in ipairs(hillSpecs) do
	makePart({
		Name = "SnowHill_" .. i,
		Shape = Enum.PartType.Ball,
		Position = h.pos,
		Size = h.size,
		Color = h.color,
		Material = Enum.Material.Snow,
		CanCollide = false,
		Parent = hillsFolder,
	})
end

-- 5. Snow Duck Castle (4 stepped shelves x 6 slots = 24 slots)
local castleModel = Instance.new("Model")
castleModel.Name = "SnowDuckCastle"
castleModel.Parent = worldFolder

local WALL_COLOR  = Color3.fromRGB(230, 240, 250)
local TOWER_COLOR = Color3.fromRGB(214, 231, 246)
local LEDGE_COLOR = Color3.fromRGB(244, 249, 255)
local ROOF_COLOR  = Color3.fromRGB(91, 125, 177)
local SLOT_COLOR  = Color3.fromRGB(168, 203, 235)
local SLOT_RING   = Color3.fromRGB(91, 125, 177)

local keepWall = makePart({
	Name = "KeepWall",
	Position = Vector3.new(0, 9.5, -5.5),
	Size = Vector3.new(34, 19, 4),
	Color = WALL_COLOR,
	Material = Enum.Material.Snow,
	Parent = castleModel,
})
castleModel.PrimaryPart = keepWall

for i = -5, 5, 2 do
	makePart({
		Name = "Battlement_" .. i,
		Position = Vector3.new(i * 2.8, 20.2, -5.5),
		Size = Vector3.new(3.2, 2.4, 4.2),
		Color = LEDGE_COLOR,
		Material = Enum.Material.Snow,
		Parent = castleModel,
	})
end

for _, side in ipairs({ { name = "Left", x = -19.5 }, { name = "Right", x = 19.5 } }) do
	makePart({
		Name = side.name .. "Tower",
		Shape = Enum.PartType.Cylinder,
		CFrame = CFrame.new(side.x, 11, -2.5) * CFrame.Angles(0, 0, math.rad(90)),
		Size = Vector3.new(22, 8.5, 8.5),
		Color = TOWER_COLOR,
		Material = Enum.Material.Snow,
		Parent = castleModel,
	})
	makePart({
		Name = side.name .. "TowerRim",
		Shape = Enum.PartType.Cylinder,
		CFrame = CFrame.new(side.x, 22.4, -2.5) * CFrame.Angles(0, 0, math.rad(90)),
		Size = Vector3.new(1.0, 9.6, 9.6),
		Color = LEDGE_COLOR,
		Material = Enum.Material.SmoothPlastic,
		Parent = castleModel,
	})
	for tier = 1, 3 do
		local diam = 8.4 - (tier - 1) * 2.4
		makePart({
			Name = side.name .. "Roof_" .. tier,
			Shape = Enum.PartType.Cylinder,
			CFrame = CFrame.new(side.x, 23.6 + (tier - 1) * 1.8, -2.5) * CFrame.Angles(0, 0, math.rad(90)),
			Size = Vector3.new(1.8, diam, diam),
			Color = ROOF_COLOR,
			Material = Enum.Material.SmoothPlastic,
			Parent = castleModel,
		})
	end
	makePart({
		Name = side.name .. "FlagPole",
		Position = Vector3.new(side.x, 30.2, -2.5),
		Size = Vector3.new(0.3, 4.4, 0.3),
		Color = Color3.fromRGB(169, 116, 79),
		Material = Enum.Material.Wood,
		Parent = castleModel,
	})
	makePart({
		Name = side.name .. "Flag",
		Position = Vector3.new(side.x + 1.5, 31.6, -2.5),
		Size = Vector3.new(2.8, 1.5, 0.15),
		Color = Color3.fromRGB(245, 197, 66),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		Parent = castleModel,
	})
end

-- 6. 4 Stepped Shelves x 6 Slots (24 Slots)
local shelvesFolder = Instance.new("Folder")
shelvesFolder.Name = "Shelves"
shelvesFolder.Parent = castleModel

local slotsFolder = Instance.new("Folder")
slotsFolder.Name = "Slots"
slotsFolder.Parent = castleModel

local COLS = 6
local ROWS = 4
local COL_SPACING = 5.0
local START_X = -((COLS - 1) * COL_SPACING) / 2

for row = 1, ROWS do
	local shelfTopY = 2.0 + (row - 1) * 4.2
	local shelfZ    = 5.6 - (row - 1) * 2.8
	local depth     = 3.4
	local supportH  = shelfTopY

	makePart({
		Name = "ShelfTerrace_R" .. row,
		Position = Vector3.new(0, supportH / 2, shelfZ),
		Size = Vector3.new(33.2, supportH, depth),
		Color = if row % 2 == 1 then WALL_COLOR else TOWER_COLOR,
		Material = Enum.Material.Snow,
		Parent = shelvesFolder,
	})

	makePart({
		Name = "ShelfLedge_R" .. row,
		Position = Vector3.new(0, shelfTopY + 0.15, shelfZ + 0.05),
		Size = Vector3.new(33.6, 0.3, depth + 0.2),
		Color = LEDGE_COLOR,
		Material = Enum.Material.SmoothPlastic,
		Parent = shelvesFolder,
	})

	for col = 1, COLS do
		local slotX = START_X + (col - 1) * COL_SPACING
		local slotY = shelfTopY + 0.36

		local slotPad = makePart({
			Name = string.format("Slot_R%d_C%d", row, col),
			Position = Vector3.new(slotX, slotY, shelfZ + 0.1),
			Size = Vector3.new(3.6, 0.12, 2.6),
			Color = SLOT_COLOR,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			Parent = slotsFolder,
		})
		slotPad:SetAttribute("Row", row)
		slotPad:SetAttribute("Col", col)
		slotPad:SetAttribute("Occupied", false)

		makePart({
			Name = "Indicator",
			Position = Vector3.new(slotX, slotY + 0.02, shelfZ + 1.32),
			Size = Vector3.new(2.2, 0.1, 0.22),
			Color = SLOT_RING,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			Parent = slotPad,
		})
	end
end

makePart({
	Name = "CourtyardPath",
	Position = Vector3.new(0, 0.04, 17.5),
	Size = Vector3.new(12, 0.08, 18),
	Color = Color3.fromRGB(236, 244, 252),
	Material = Enum.Material.SmoothPlastic,
	CanCollide = false,
	Parent = worldFolder,
})

worldFolder.Parent = Workspace
