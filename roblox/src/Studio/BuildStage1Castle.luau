-- Stage 1 (Revised 2x Scale): Snow Plain & 2x Snow Duck Castle with Light-Blue Trim
-- 4 stepped shelves x 6 bordered slots (24 slots), grand towers, crisp separation from snow ground.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local existing = Workspace:FindFirstChild("SnowDuckWorld")
if existing then existing:Destroy() end

local baseplate = Workspace:FindFirstChild("Baseplate")
if baseplate and baseplate:IsA("BasePart") then
	baseplate.Size = Vector3.new(480, 2, 480)
	baseplate.Position = Vector3.new(0, -1, 0)
	baseplate.Color = Color3.fromRGB(208, 226, 244)
	baseplate.Material = Enum.Material.Snow
	baseplate.Anchored = true
	baseplate.TopSurface = Enum.SurfaceType.Smooth
	local tex = baseplate:FindFirstChildOfClass("Texture")
	if tex then tex:Destroy() end
end

local spawn = Workspace:FindFirstChild("SpawnLocation")
if spawn and spawn:IsA("SpawnLocation") then
	spawn.Size = Vector3.new(10, 0.1, 10)
	spawn.Position = Vector3.new(0, 0.05, 44)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Anchored = true
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then decal:Destroy() end
end

Lighting.ClockTime = 10.5
Lighting.Brightness = 1.95
Lighting.Ambient = Color3.fromRGB(155, 178, 206)
Lighting.OutdoorAmbient = Color3.fromRGB(172, 194, 220)
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.35

local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmo.Density = 0.20
atmo.Offset = 0.25
atmo.Color = Color3.fromRGB(208, 228, 246)
atmo.Decay = Color3.fromRGB(155, 190, 226)
atmo.Glare = 0.08
atmo.Haze = 1.1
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
	if props.CFrame then p.CFrame = props.CFrame else p.Position = props.Position end
	p.Name = props.Name or "Part"
	p.Parent = props.Parent
	return p
end

local worldFolder = Instance.new("Folder")
worldFolder.Name = "SnowDuckWorld"

local hillsFolder = Instance.new("Folder")
hillsFolder.Name = "DistantHills"
hillsFolder.Parent = worldFolder

local hillSpecs = {
	{ pos = Vector3.new(-135, -18, -135), size = Vector3.new(150, 66, 110), color = Color3.fromRGB(190, 214, 236) },
	{ pos = Vector3.new(0, -16, -160),    size = Vector3.new(180, 76, 115), color = Color3.fromRGB(182, 208, 234) },
	{ pos = Vector3.new(140, -18, -130),  size = Vector3.new(155, 68, 110), color = Color3.fromRGB(194, 216, 238) },
	{ pos = Vector3.new(-165, -20, 20),   size = Vector3.new(130, 56, 140), color = Color3.fromRGB(196, 218, 238) },
	{ pos = Vector3.new(165, -20, 25),    size = Vector3.new(130, 58, 140), color = Color3.fromRGB(192, 215, 236) },
	{ pos = Vector3.new(0, -22, 175),     size = Vector3.new(190, 62, 115), color = Color3.fromRGB(198, 219, 240) },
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

local castleModel = Instance.new("Model")
castleModel.Name = "SnowDuckCastle"
castleModel.Parent = worldFolder

local WALL_COLOR     = Color3.fromRGB(238, 245, 252)
local TOWER_COLOR    = Color3.fromRGB(224, 237, 250)
local LEDGE_COLOR    = Color3.fromRGB(246, 250, 255)
local BLUE_TRIM      = Color3.fromRGB(132, 182, 230) -- #84B6E6 light-blue trim
local BLUE_TRIM_DEEP = Color3.fromRGB(91, 125, 177)  -- #5B7DB1 accent
local SLOT_PAD_COLOR = Color3.fromRGB(168, 206, 240)

local keepWall = makePart({
	Name = "KeepWall",
	Position = Vector3.new(0, 19, -12),
	Size = Vector3.new(68, 38, 6),
	Color = WALL_COLOR,
	Material = Enum.Material.Snow,
	Parent = castleModel,
})
castleModel.PrimaryPart = keepWall

makePart({ Name = "KeepTopTrim", Position = Vector3.new(0, 38.3, -12), Size = Vector3.new(69.2, 1.0, 6.8), Color = BLUE_TRIM, Parent = castleModel })
makePart({ Name = "KeepBaseTrim", Position = Vector3.new(0, 0.7, -12), Size = Vector3.new(69.6, 1.4, 7.2), Color = BLUE_TRIM, Parent = castleModel })

for i = -5, 5, 2 do
	local bx = i * 5.6
	makePart({ Name = "Battlement_" .. i, Position = Vector3.new(bx, 41.0, -12), Size = Vector3.new(6.0, 4.4, 6.2), Color = WALL_COLOR, Material = Enum.Material.Snow, Parent = castleModel })
	makePart({ Name = "BattlementTrim_" .. i, Position = Vector3.new(bx, 43.4, -12), Size = Vector3.new(6.4, 0.65, 6.6), Color = BLUE_TRIM, Parent = castleModel })
end

for _, side in ipairs({ { name = "Left", x = -38 }, { name = "Right", x = 38 } }) do
	makePart({ Name = side.name .. "Tower", Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(side.x, 22, -5.5) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(44, 16, 16), Color = TOWER_COLOR, Material = Enum.Material.Snow, Parent = castleModel })
	for idx, ry in ipairs({ 0.8, 22.0, 44.3 }) do
		makePart({ Name = side.name .. "TowerTrim_" .. idx, Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(side.x, ry, -5.5) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(1.2, 17.2, 17.2), Color = BLUE_TRIM, Parent = castleModel })
	end
	for tier = 1, 3 do
		local diam = 15.6 - (tier - 1) * 4.4
		makePart({ Name = side.name .. "Roof_" .. tier, Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(side.x, 46.8 + (tier - 1) * 3.4, -5.5) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(3.4, diam, diam), Color = BLUE_TRIM_DEEP, Parent = castleModel })
	end
	makePart({ Name = side.name .. "FlagPole", Position = Vector3.new(side.x, 59.0, -5.5), Size = Vector3.new(0.55, 8.2, 0.55), Color = Color3.fromRGB(169, 116, 79), Material = Enum.Material.Wood, Parent = castleModel })
	makePart({ Name = side.name .. "Flag", Position = Vector3.new(side.x + 2.8, 61.6, -5.5), Size = Vector3.new(5.2, 2.8, 0.25), Color = Color3.fromRGB(245, 197, 66), CanCollide = false, Parent = castleModel })
end

local shelvesFolder = Instance.new("Folder")
shelvesFolder.Name = "Shelves"
shelvesFolder.Parent = castleModel

local slotsFolder = Instance.new("Folder")
slotsFolder.Name = "Slots"
slotsFolder.Parent = castleModel

local COLS, ROWS, COL_SPACING = 6, 4, 10.0
local START_X = -((COLS - 1) * COL_SPACING) / 2

for row = 1, ROWS do
	local shelfTopY = 3.2 + (row - 1) * 7.2
	local shelfZ    = 10.5 - (row - 1) * 6.0
	local depth     = 6.2

	makePart({ Name = "ShelfTerrace_R" .. row, Position = Vector3.new(0, shelfTopY / 2, shelfZ), Size = Vector3.new(65.6, shelfTopY, depth), Color = if row % 2 == 1 then WALL_COLOR else TOWER_COLOR, Material = Enum.Material.Snow, Parent = shelvesFolder })
	if row == 1 then
		makePart({ Name = "FrontBaseTrim", Position = Vector3.new(0, 0.55, shelfZ + depth / 2 + 0.2), Size = Vector3.new(66.4, 1.1, 0.6), Color = BLUE_TRIM, Parent = shelvesFolder })
	end
	makePart({ Name = "ShelfLedge_R" .. row, Position = Vector3.new(0, shelfTopY + 0.25, shelfZ + 0.1), Size = Vector3.new(66.2, 0.5, depth + 0.4), Color = LEDGE_COLOR, Parent = shelvesFolder })
	makePart({ Name = "ShelfFrontTrim_R" .. row, Position = Vector3.new(0, shelfTopY + 0.25, shelfZ + depth / 2 + 0.35), Size = Vector3.new(66.6, 0.72, 0.45), Color = BLUE_TRIM, Parent = shelvesFolder })

	for col = 1, COLS do
		local slotX = START_X + (col - 1) * COL_SPACING
		local slotY = shelfTopY + 0.62
		local slotPad = makePart({ Name = string.format("Slot_R%d_C%d", row, col), Position = Vector3.new(slotX, slotY, shelfZ + 0.1), Size = Vector3.new(7.4, 0.22, 4.8), Color = SLOT_PAD_COLOR, CanCollide = false, Parent = slotsFolder })
		slotPad:SetAttribute("Row", row)
		slotPad:SetAttribute("Col", col)
		slotPad:SetAttribute("Occupied", false)

		makePart({ Name = "FrontBorder", Position = Vector3.new(slotX, slotY + 0.04, shelfZ + 2.48), Size = Vector3.new(7.6, 0.18, 0.32), Color = BLUE_TRIM_DEEP, CanCollide = false, Parent = slotPad })
		makePart({ Name = "LeftBorder",  Position = Vector3.new(slotX - 3.68, slotY + 0.04, shelfZ + 0.1), Size = Vector3.new(0.28, 0.18, 4.9), Color = BLUE_TRIM_DEEP, CanCollide = false, Parent = slotPad })
		makePart({ Name = "RightBorder", Position = Vector3.new(slotX + 3.68, slotY + 0.04, shelfZ + 0.1), Size = Vector3.new(0.28, 0.18, 4.9), Color = BLUE_TRIM_DEEP, CanCollide = false, Parent = slotPad })
	end
end

makePart({ Name = "CourtyardPath", Position = Vector3.new(0, 0.04, 30), Size = Vector3.new(16, 0.08, 30), Color = Color3.fromRGB(232, 242, 252), CanCollide = false, Parent = worldFolder })
for _, sx in ipairs({ -8.2, 8.2 }) do
	makePart({ Name = "PathTrim", Position = Vector3.new(sx, 0.06, 30), Size = Vector3.new(0.5, 0.12, 30), Color = BLUE_TRIM, CanCollide = false, Parent = worldFolder })
end

worldFolder.Parent = Workspace
