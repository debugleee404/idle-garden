-- Stage A: 4-Faction Mini Arena Builder (Duck / Bear / Cat / Penguin — 4 FFA)
-- Builds symmetric 4-base snow arena, 4x6 duck shelves per base,
-- PrivacyWall (ON in Prep, OFF in War), Home SnowRefillZone, and mid-field tactical covers.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

for _, name in ipairs({ "SnowDuckWorld", "SnowDuckArena" }) do
	local old = Workspace:FindFirstChild(name)
	if old then old:Destroy() end
end

local defaultSpawn = Workspace:FindFirstChild("SpawnLocation")
if defaultSpawn then defaultSpawn:Destroy() end

local baseplate = Workspace:FindFirstChild("Baseplate")
if baseplate and baseplate:IsA("BasePart") then
	baseplate.Size = Vector3.new(520, 2, 520)
	baseplate.Position = Vector3.new(0, -1, 0)
	baseplate.Color = Color3.fromRGB(208, 226, 244)
	baseplate.Material = Enum.Material.Snow
	baseplate.Anchored = true
	baseplate.TopSurface = Enum.SurfaceType.Smooth
	local tex = baseplate:FindFirstChildOfClass("Texture")
	if tex then tex:Destroy() end
end

Lighting.ClockTime = 10.5
Lighting.Brightness = 1.95
Lighting.Ambient = Color3.fromRGB(155, 178, 206)
Lighting.OutdoorAmbient = Color3.fromRGB(172, 194, 220)
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.35

local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmo.Density = 0.18
atmo.Offset = 0.25
atmo.Color = Color3.fromRGB(208, 228, 246)
atmo.Decay = Color3.fromRGB(155, 190, 226)
atmo.Glare = 0.08
atmo.Haze = 1.0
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
	p.Transparency = props.Transparency or 0
	p.CanCollide = if props.CanCollide ~= nil then props.CanCollide else true
	if props.CFrame then p.CFrame = props.CFrame else p.Position = props.Position end
	p.Name = props.Name or "Part"
	p.Parent = props.Parent
	return p
end

local arena = Instance.new("Folder")
arena.Name = "SnowDuckArena"
arena:SetAttribute("MapType", "Mini4FFA")

local BLUE_TRIM      = Color3.fromRGB(132, 182, 230)
local BLUE_TRIM_DEEP = Color3.fromRGB(91, 125, 177)
local WALL_SNOW      = Color3.fromRGB(238, 245, 252)
local LEDGE_SNOW     = Color3.fromRGB(246, 250, 255)
local SLOT_PAD       = Color3.fromRGB(168, 206, 240)

local centerFolder = Instance.new("Folder")
centerFolder.Name = "CenterArena"
centerFolder.Parent = arena

makePart({ Name = "CenterRing", Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(0, 0.05, 0) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(0.1, 42, 42), Color = Color3.fromRGB(224, 237, 250), CanCollide = false, Parent = centerFolder })
makePart({ Name = "CenterRingBorder", Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(0, 0.03, 0) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(0.08, 44, 44), Color = BLUE_TRIM, CanCollide = false, Parent = centerFolder })

for i, offset in ipairs({ Vector3.new(26, 2.2, 26), Vector3.new(-26, 2.2, 26), Vector3.new(26, 2.2, -26), Vector3.new(-26, 2.2, -26) }) do
	makePart({ Name = "MidCover_" .. i, Size = Vector3.new(10, 4.4, 5), CFrame = CFrame.lookAt(offset, Vector3.new(0, offset.Y, 0)), Color = WALL_SNOW, Material = Enum.Material.Snow, Parent = centerFolder })
	makePart({ Name = "MidCoverTrim_" .. i, Size = Vector3.new(10.4, 0.55, 5.4), CFrame = CFrame.lookAt(offset + Vector3.new(0, 2.2, 0), Vector3.new(0, offset.Y + 2.2, 0)), Color = BLUE_TRIM, Parent = centerFolder })
end

local basesFolder = Instance.new("Folder")
basesFolder.Name = "FactionBases"
basesFolder.Parent = arena

local FACTIONS = {
	{ id = "Duck",    name = "오리국",   color = Color3.fromRGB(245, 197, 66),  pos = Vector3.new(0, 0, -92), look = Vector3.new(0, 0, 0) },
	{ id = "Bear",    name = "곰국",     color = Color3.fromRGB(169, 116, 79),  pos = Vector3.new(0, 0, 92),  look = Vector3.new(0, 0, 0) },
	{ id = "Cat",     name = "고양이국", color = Color3.fromRGB(155, 126, 217), pos = Vector3.new(92, 0, 0),  look = Vector3.new(0, 0, 0) },
	{ id = "Penguin", name = "펭귄국",   color = Color3.fromRGB(111, 183, 233), pos = Vector3.new(-92, 0, 0), look = Vector3.new(0, 0, 0) },
}

for _, f in ipairs(FACTIONS) do
	local baseCF = CFrame.lookAt(f.pos, f.look)
	local baseModel = Instance.new("Model")
	baseModel.Name = "Base_" .. f.id
	baseModel:SetAttribute("FactionId", f.id)
	baseModel:SetAttribute("FactionName", f.name)
	baseModel.Parent = basesFolder

	local floor = makePart({ Name = "BaseFloor", CFrame = baseCF * CFrame.new(0, 0.06, 8), Size = Vector3.new(58, 0.12, 46), Color = Color3.fromRGB(228, 240, 250), CanCollide = false, Parent = baseModel })
	baseModel.PrimaryPart = floor

	for _, sx in ipairs({ -29.2, 29.2 }) do
		makePart({ Name = "BaseSideTrim", CFrame = baseCF * CFrame.new(sx, 0.1, 8), Size = Vector3.new(0.7, 0.2, 46.6), Color = BLUE_TRIM, CanCollide = false, Parent = baseModel })
	end

	for _, tx in ipairs({ -27, 27 }) do
		makePart({ Name = "Tower", Shape = Enum.PartType.Cylinder, CFrame = baseCF * CFrame.new(tx, 13, -6) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(26, 10, 10), Color = WALL_SNOW, Material = Enum.Material.Snow, Parent = baseModel })
		for _, ry in ipairs({ 0.7, 26.2 }) do
			makePart({ Name = "TowerTrim", Shape = Enum.PartType.Cylinder, CFrame = baseCF * CFrame.new(tx, ry, -6) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(1.0, 11.0, 11.0), Color = BLUE_TRIM, Parent = baseModel })
		end
		makePart({ Name = "FlagPole", CFrame = baseCF * CFrame.new(tx, 30.5, -6), Size = Vector3.new(0.45, 7.5, 0.45), Color = Color3.fromRGB(169, 116, 79), Material = Enum.Material.Wood, Parent = baseModel })
		makePart({ Name = "FactionFlag", CFrame = baseCF * CFrame.new(tx + 2.2, 32.8, -6), Size = Vector3.new(4.2, 2.2, 0.22), Color = f.color, CanCollide = false, Parent = baseModel })
	end

	local shelvesFolder = Instance.new("Folder")
	shelvesFolder.Name = "Shelves"
	shelvesFolder.Parent = baseModel

	local slotsFolder = Instance.new("Folder")
	slotsFolder.Name = "Slots"
	slotsFolder.Parent = baseModel

	local placedFolder = Instance.new("Folder")
	placedFolder.Name = "PlacedDucks"
	placedFolder.Parent = baseModel

	local COLS, ROWS, COL_SPACE = 6, 4, 6.8
	local START_X = -((COLS - 1) * COL_SPACE) / 2

	for row = 1, ROWS do
		local topY = 1.6 + (row - 1) * 4.4
		local rowZ = -12.5 + (row - 1) * 3.8
		local depth = 3.8

		makePart({ Name = "ShelfTerrace_R" .. row, CFrame = baseCF * CFrame.new(0, topY / 2, rowZ), Size = Vector3.new(42, topY, depth), Color = if row % 2 == 1 then WALL_SNOW else Color3.fromRGB(224, 237, 250), Material = Enum.Material.Snow, Parent = shelvesFolder })
		makePart({ Name = "ShelfLedge_R" .. row, CFrame = baseCF * CFrame.new(0, topY + 0.18, rowZ), Size = Vector3.new(42.4, 0.36, depth + 0.25), Color = LEDGE_SNOW, Parent = shelvesFolder })
		makePart({ Name = "ShelfFrontTrim_R" .. row, CFrame = baseCF * CFrame.new(0, topY + 0.18, rowZ - depth / 2 - 0.18), Size = Vector3.new(42.8, 0.55, 0.35), Color = BLUE_TRIM, Parent = shelvesFolder })

		for col = 1, COLS do
			local sx = START_X + (col - 1) * COL_SPACE
			local sy = topY + 0.44
			local pad = makePart({ Name = string.format("Slot_R%d_C%d", row, col), CFrame = baseCF * CFrame.new(sx, sy, rowZ), Size = Vector3.new(5.2, 0.16, 3.2), Color = SLOT_PAD, CanCollide = false, Parent = slotsFolder })
			pad:SetAttribute("Row", row)
			pad:SetAttribute("Col", col)
			pad:SetAttribute("Occupied", false)
			makePart({ Name = "FrontBorder", CFrame = baseCF * CFrame.new(sx, sy + 0.04, rowZ - 1.65), Size = Vector3.new(5.4, 0.14, 0.24), Color = BLUE_TRIM_DEEP, CanCollide = false, Parent = pad })
		end
	end

	local privacyWall = makePart({ Name = "PrivacyWall", CFrame = baseCF * CFrame.new(0, 13, -18.5), Size = Vector3.new(58, 26, 1.4), Color = Color3.fromRGB(220, 238, 252), Material = Enum.Material.Ice, Transparency = 0.08, CanCollide = true, Parent = baseModel })
	privacyWall:SetAttribute("HomeY", 13)

	local wallBurst = Instance.new("ParticleEmitter")
	wallBurst.Name = "DissolveBurst"
	wallBurst.Enabled = false
	wallBurst.Color = ColorSequence.new(Color3.fromRGB(240, 248, 255))
	wallBurst.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.5), NumberSequenceKeypoint.new(1, 0) })
	wallBurst.Lifetime = NumberRange.new(0.5, 1.0)
	wallBurst.Speed = NumberRange.new(6, 14)
	wallBurst.Parent = privacyWall

	local refillPad = makePart({ Name = "SnowRefillZone", Shape = Enum.PartType.Cylinder, CFrame = baseCF * CFrame.new(0, 0.18, 17) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(0.36, 14, 14), Color = Color3.fromRGB(238, 247, 255), CanCollide = false, Parent = baseModel })
	refillPad:SetAttribute("FactionId", f.id)

	makePart({ Name = "RefillRing", Shape = Enum.PartType.Cylinder, CFrame = baseCF * CFrame.new(0, 0.14, 17) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(0.28, 15.6, 15.6), Color = f.color, CanCollide = false, Parent = refillPad })
	makePart({ Name = "SnowPile", Shape = Enum.PartType.Ball, CFrame = baseCF * CFrame.new(0, 1.2, 22), Size = Vector3.new(6.5, 3.2, 5.0), Color = LEDGE_SNOW, Material = Enum.Material.Snow, Parent = refillPad })

	local bb = Instance.new("BillboardGui")
	bb.Name = "RefillGui"
	bb.Size = UDim2.new(0, 180, 0, 40)
	bb.StudsOffset = Vector3.new(0, 5.5, 0)
	bb.MaxDistance = 65
	bb.Parent = refillPad

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	lbl.BackgroundTransparency = 0.1
	lbl.TextColor3 = Color3.fromRGB(28, 33, 56)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 16
	lbl.Text = f.name .. " 눈 보급"
	lbl.Parent = bb
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = lbl

	local sp = Instance.new("SpawnLocation")
	sp.Name = "Spawn_" .. f.id
	sp.Anchored = true
	sp.CanCollide = false
	sp.Transparency = 1
	sp.Size = Vector3.new(8, 0.1, 8)
	sp.CFrame = baseCF * CFrame.new(0, 0.1, 10)
	sp.Enabled = (f.id == "Duck")
	sp.Parent = baseModel
end

arena.Parent = Workspace
