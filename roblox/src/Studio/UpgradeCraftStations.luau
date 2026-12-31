-- Studio Edit Script: Upgrade all 8 Manual & Auto Crafting Stations into Luxury 3D Artisan Press & Crystal-Frost Factory models
-- Preserves all functional ArenaCraftSystem parts & attributes (TableTop, MoldBase, SnowFill, PressHead, StatusGui, Prompts, ClickDetectors)
local Workspace = game:GetService("Workspace")
local basesFolder = Workspace:WaitForChild("SnowDuckArena"):WaitForChild("FactionBases")

local GOLD_MAIN   = Color3.fromRGB(238, 190, 56)
local GOLD_DARK   = Color3.fromRGB(184, 134, 28)
local ICE_CYAN    = Color3.fromRGB(102, 208, 252)
local ICE_DEEP    = Color3.fromRGB(58, 136, 204)
local NAVY_METAL  = Color3.fromRGB(34, 42, 66)
local OAK_WOOD    = Color3.fromRGB(168, 122, 82)
local DARK_WOOD   = Color3.fromRGB(118, 82, 54)
local STONE_BASE  = Color3.fromRGB(204, 218, 234)
local SNOW_WHITE  = Color3.fromRGB(244, 250, 255)

local function makePart(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do (p :: any)[k] = v end
	p.Parent = parent
	return p
end

for _, base in ipairs(basesFolder:GetChildren()) do
	for _, stName in ipairs({ "ManualCraftStation", "AutoCraftStation" }) do
		local st = base:FindFirstChild(stName)
		if not (st and st:IsA("Model")) then continue end

		local isManual = (stName == "ManualCraftStation")
		local accent = if isManual then GOLD_MAIN else ICE_CYAN
		local accentDeep = if isManual then GOLD_DARK else ICE_DEEP

		local tableTop = st:FindFirstChild("TableTop")
		local moldBase = st:FindFirstChild("MoldBase")
		local pressHead = st:FindFirstChild("PressHead")
		if not (tableTop and tableTop:IsA("BasePart") and moldBase and pressHead) then continue end

		local cf = tableTop.CFrame * CFrame.new(0, -2.4, 0)

		for _, c in ipairs(st:GetChildren()) do
			if c.Name == "TableLeg" or c.Name == "PressPillar" or c.Name == "PressArm" or c.Name == "LuxuryDecor" then
				c:Destroy()
			end
		end

		local decor = Instance.new("Folder")
		decor.Name = "LuxuryDecor"
		decor.Parent = st

		tableTop.Size = Vector3.new(7.4, 0.65, 5.2)
		tableTop.Material = Enum.Material.WoodPlanks
		tableTop.Color = OAK_WOOD
		if moldBase:IsA("BasePart") then moldBase.Material = Enum.Material.Metal; moldBase.Color = accentDeep end
		if pressHead:IsA("BasePart") then pressHead.Material = Enum.Material.Metal; pressHead.Color = accent end

		makePart({ Name = "StonePlinth", Size = Vector3.new(8.0, 0.45, 5.8), CFrame = cf * CFrame.new(0, 0.22, 0), Color = STONE_BASE, Material = Enum.Material.Cobblestone }, decor)
		makePart({ Name = "TableRim", Size = Vector3.new(7.7, 0.36, 5.5), CFrame = cf * CFrame.new(0, 2.38, 0), Color = accentDeep, Material = Enum.Material.Metal, CanCollide = false }, decor)

		for _, lx in ipairs({ -3.3, 3.3 }) do
			for _, lz in ipairs({ -2.2, 2.2 }) do
				makePart({ Name = "CarvedLeg", Size = Vector3.new(0.75, 2.1, 0.75), CFrame = cf * CFrame.new(lx, 1.3, lz), Color = DARK_WOOD, Material = Enum.Material.WoodPlanks }, decor)
				makePart({ Name = "LegFootBrass", Size = Vector3.new(0.92, 0.35, 0.92), CFrame = cf * CFrame.new(lx, 0.55, lz), Color = accentDeep, Material = Enum.Material.Metal }, decor)
			end
		end

		makePart({ Name = "LowerShelf", Size = Vector3.new(6.8, 0.28, 4.4), CFrame = cf * CFrame.new(0, 1.05, 0), Color = DARK_WOOD, Material = Enum.Material.WoodPlanks, CanCollide = false }, decor)
		for _, sx in ipairs({ -1.8, -0.8, 0.8, 1.8 }) do
			makePart({ Name = "SpareSnowball", Shape = Enum.PartType.Ball, Size = Vector3.new(0.9, 0.9, 0.9), CFrame = cf * CFrame.new(sx, 1.55, 0.4), Color = SNOW_WHITE, Material = Enum.Material.Snow, CanCollide = false }, decor)
		end
		makePart({ Name = "FrontPlaque", Size = Vector3.new(4.2, 0.72, 0.22), CFrame = cf * CFrame.new(0, 2.02, 2.72), Color = NAVY_METAL, Material = Enum.Material.Metal, CanCollide = false }, decor)

		for _, px in ipairs({ -3.1, 3.1 }) do
			makePart({ Name = "ColumnCollar", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.45, 1.35, 1.35), CFrame = cf * CFrame.new(px, 2.95, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = accentDeep, Material = Enum.Material.Metal }, decor)
			makePart({ Name = "PressColumn", Shape = Enum.PartType.Cylinder, Size = Vector3.new(5.4, 0.78, 0.78), CFrame = cf * CFrame.new(px, 5.7, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = NAVY_METAL, Material = Enum.Material.Metal }, decor)
			makePart({ Name = "ColumnRing", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.28, 0.96, 0.96), CFrame = cf * CFrame.new(px, 5.6, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = accent, Material = Enum.Material.Metal, CanCollide = false }, decor)
		end

		makePart({ Name = "PressBridge", Size = Vector3.new(7.4, 1.05, 1.55), CFrame = cf * CFrame.new(0, 8.55, 0), Color = NAVY_METAL, Material = Enum.Material.Metal }, decor)
		makePart({ Name = "PressBridgeTrim", Size = Vector3.new(7.7, 0.34, 1.75), CFrame = cf * CFrame.new(0, 9.15, 0), Color = accent, Material = Enum.Material.Metal, CanCollide = false }, decor)
		makePart({ Name = "PistonHousing", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.5, 1.3, 1.3), CFrame = cf * CFrame.new(0, 7.65, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = accentDeep, Material = Enum.Material.Metal, CanCollide = false }, decor)
		makePart({ Name = "GaugeRim", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.28, 1.15, 1.15), CFrame = cf * CFrame.new(0, 8.55, 0.82) * CFrame.Angles(0, math.rad(90), 0), Color = accent, Material = Enum.Material.Metal, CanCollide = false }, decor)
		makePart({ Name = "GaugeFace", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.32, 0.88, 0.88), CFrame = cf * CFrame.new(0, 8.55, 0.84) * CFrame.Angles(0, math.rad(90), 0), Color = SNOW_WHITE, Material = Enum.Material.SmoothPlastic, CanCollide = false }, decor)

		if isManual then
			makePart({ Name = "HandWheelHub", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.85, 0.42, 0.42), CFrame = cf * CFrame.new(3.75, 5.6, 0), Color = GOLD_DARK, Material = Enum.Material.Metal, CanCollide = false }, decor)
			makePart({ Name = "HandWheelRim", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.26, 2.05, 2.05), CFrame = cf * CFrame.new(4.15, 5.6, 0), Color = GOLD_MAIN, Material = Enum.Material.Metal, CanCollide = false }, decor)
			makePart({ Name = "HandWheelGrip", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.7, 0.24, 0.24), CFrame = cf * CFrame.new(4.5, 6.3, 0), Color = DARK_WOOD, Material = Enum.Material.WoodPlanks, CanCollide = false }, decor)
			makePart({ Name = "CrownFinial", Shape = Enum.PartType.Ball, Size = Vector3.new(1.1, 1.1, 1.1), CFrame = cf * CFrame.new(0, 9.75, 0), Color = GOLD_MAIN, Material = Enum.Material.Metal, CanCollide = false }, decor)
		else
			makePart({ Name = "SnowHopper", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.8, 2.6, 2.6), CFrame = cf * CFrame.new(0, 10.2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(162, 224, 255), Material = Enum.Material.Glass, Transparency = 0.28, Reflectance = 0.35, CanCollide = false }, decor)
			makePart({ Name = "HopperSnowTop", Shape = Enum.PartType.Ball, Size = Vector3.new(2.2, 1.1, 2.2), CFrame = cf * CFrame.new(0, 11.0, 0), Color = SNOW_WHITE, Material = Enum.Material.Snow, CanCollide = false }, decor)
			makePart({ Name = "FrostCoreChamber", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2.2, 0.85, 0.85), CFrame = cf * CFrame.new(-3.85, 5.6, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = ICE_CYAN, Material = Enum.Material.Neon, CanCollide = false }, decor)
			makePart({ Name = "FrostPipeTop", Size = Vector3.new(1.1, 0.36, 0.36), CFrame = cf * CFrame.new(-3.45, 6.7, 0), Color = ICE_DEEP, Material = Enum.Material.Metal, CanCollide = false }, decor)
		end
	end
end
