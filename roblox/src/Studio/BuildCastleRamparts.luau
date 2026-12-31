-- Studio Edit Script: Build Walkable Castle Outer Rampart Walkways + 4 Corner Bastion Towers + Dual Courtyard Stairs
local Workspace = game:GetService("Workspace")
local basesFolder = Workspace:WaitForChild("SnowDuckArena"):WaitForChild("FactionBases")

local NATION_COLORS = {
	Base_Duck    = Color3.fromRGB(245, 197, 66),
	Base_Bear    = Color3.fromRGB(169, 116, 79),
	Base_Cat     = Color3.fromRGB(155, 126, 217),
	Base_Penguin = Color3.fromRGB(111, 183, 233),
}

local STONE_DECK  = Color3.fromRGB(214, 226, 240)
local STONE_BRICK = Color3.fromRGB(228, 238, 248)
local WOOD_STAIR  = Color3.fromRGB(164, 120, 84)
local NAVY_RAIL   = Color3.fromRGB(36, 44, 68)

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
	local accent = NATION_COLORS[base.Name] or Color3.fromRGB(91, 125, 177)
	local floor = base:FindFirstChild("BaseFloor")
	local interior = base:FindFirstChild("CastleInterior")
	if not (floor and floor:IsA("BasePart") and interior) then continue end

	local cf = floor.CFrame

	for _, c in ipairs(interior:GetChildren()) do
		if c.Name == "PerimeterBarrier" and c:IsA("BasePart") then
			local rel = cf:PointToObjectSpace(c.Position)
			if rel.X < -34 then c.CFrame = cf * CFrame.new(-39.2, 34, 5.0)
			elseif rel.X > 34 then c.CFrame = cf * CFrame.new(39.2, 34, 5.0)
			elseif rel.Z > 30 then c.CFrame = cf * CFrame.new(0, 34, 34.8) end
		end
	end

	local oldRamp = interior:FindFirstChild("CastleRamparts")
	if oldRamp then oldRamp:Destroy() end
	local rampFolder = Instance.new("Folder")
	rampFolder.Name = "CastleRamparts"
	rampFolder.Parent = interior

	local DECK_Y = 14.2
	for _, side in ipairs({ -1, 1 }) do
		local wx = side * 34.6
		makePart({ Name = "SideRampartDeck", Size = Vector3.new(5.2, 0.8, 56.0), CFrame = cf * CFrame.new(wx, DECK_Y, 5.0), Color = STONE_DECK, Material = Enum.Material.Cobblestone }, rampFolder)
		makePart({ Name = "InnerCurb", Size = Vector3.new(0.45, 0.65, 52.0), CFrame = cf * CFrame.new(side * 32.2, DECK_Y + 0.65, 5.0), Color = accent, Material = Enum.Material.Limestone, CanCollide = false }, rampFolder)

		makePart({ Name = "RearCornerTowerBody", Size = Vector3.new(10.0, 14.6, 10.0), CFrame = cf * CFrame.new(side * 36.5, 7.3, 32.0), Color = STONE_BRICK, Material = Enum.Material.Brick }, rampFolder)
		makePart({ Name = "RearCornerDeck", Size = Vector3.new(10.8, 0.9, 10.8), CFrame = cf * CFrame.new(side * 36.5, DECK_Y + 0.1, 32.0), Color = STONE_DECK, Material = Enum.Material.Cobblestone }, rampFolder)
		makePart({ Name = "RearCornerTrim", Size = Vector3.new(11.2, 0.6, 11.2), CFrame = cf * CFrame.new(side * 36.5, DECK_Y - 0.5, 32.0), Color = accent, Material = Enum.Material.Limestone }, rampFolder)

		makePart({ Name = "FrontCornerTowerBody", Size = Vector3.new(10.4, 14.6, 10.4), CFrame = cf * CFrame.new(side * 36.5, 7.3, -22.0), Color = STONE_BRICK, Material = Enum.Material.Brick }, rampFolder)
		makePart({ Name = "FrontCornerDeck", Size = Vector3.new(11.6, 0.9, 11.6), CFrame = cf * CFrame.new(side * 36.5, DECK_Y + 0.1, -22.0), Color = STONE_DECK, Material = Enum.Material.Cobblestone }, rampFolder)
		makePart({ Name = "FrontCornerTrim", Size = Vector3.new(12.0, 0.6, 12.0), CFrame = cf * CFrame.new(side * 36.5, DECK_Y - 0.5, -22.0), Color = accent, Material = Enum.Material.Limestone }, rampFolder)

		local stairX = side * 31.0
		for s = 1, 9 do
			makePart({ Name = "RampartStep_" .. s, Size = Vector3.new(3.8, 0.65, 2.0), CFrame = cf * CFrame.new(stairX, s * 1.55 - 0.4, 8.0 + s * 1.85), Color = WOOD_STAIR, Material = Enum.Material.WoodPlanks }, rampFolder)
		end
		makePart({ Name = "RampartStairRamp", Size = Vector3.new(3.8, 0.4, 21.8), CFrame = cf * CFrame.new(stairX, 6.9, 17.2) * CFrame.Angles(math.rad(-39.5), 0, 0), Transparency = 1, CanCollide = true, CanQuery = false }, rampFolder)
		makePart({ Name = "StairRail", Size = Vector3.new(0.28, 0.28, 20.5), CFrame = cf * CFrame.new(stairX - side * 1.8, 9.2, 17.2) * CFrame.Angles(math.rad(-39.5), 0, 0), Color = NAVY_RAIL, Material = Enum.Material.Metal, CanCollide = false }, rampFolder)
	end

	makePart({ Name = "RearRampartDeck", Size = Vector3.new(74.0, 0.8, 5.4), CFrame = cf * CFrame.new(0, DECK_Y, 30.2), Color = STONE_DECK, Material = Enum.Material.Cobblestone }, rampFolder)
	makePart({ Name = "RearInnerCurb", Size = Vector3.new(66.0, 0.65, 0.45), CFrame = cf * CFrame.new(0, DECK_Y + 0.65, 27.6), Color = accent, Material = Enum.Material.Limestone, CanCollide = false }, rampFolder)
end
