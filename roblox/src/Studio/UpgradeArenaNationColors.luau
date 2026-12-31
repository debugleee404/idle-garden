-- Visual Polish Pass: Nation Colors on Castle Roofs/Trims/Walls/Territories + Center Giant Snowman Landmark + Stacked Characters
-- Applied on top of BuildMiniArena4FFA in Roblox Studio.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SnowCharacterFactory = require(ReplicatedStorage:WaitForChild("SnowDuckModules"):WaitForChild("SnowCharacterFactory"))
local arena = Workspace:WaitForChild("SnowDuckArena")
local centerFolder = arena:WaitForChild("CenterArena")
local basesFolder = arena:WaitForChild("FactionBases")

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

-- Giant Snowman Center Landmark (0, 0, 0)
local oldSnowman = centerFolder:FindFirstChild("GiantSnowman")
if oldSnowman then oldSnowman:Destroy() end

local snowman = Instance.new("Model")
snowman.Name = "GiantSnowman"
snowman.Parent = centerFolder

makePart({ Name = "Pedestal", Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(1.0, 22, 22), Color = Color3.fromRGB(234, 243, 252), Parent = snowman })
makePart({ Name = "PedestalTrim", Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(0, 0.55, 0) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(0.8, 23.2, 23.2), Color = Color3.fromRGB(91, 125, 177), Parent = snowman })

local bot = makePart({ Name = "BottomBall", Shape = Enum.PartType.Ball, Position = Vector3.new(0, 7.2, 0), Size = Vector3.new(14.5, 13.5, 14.5), Color = Color3.fromRGB(246, 250, 255), Material = Enum.Material.Snow, Parent = snowman })
snowman.PrimaryPart = bot
makePart({ Name = "MidBall",  Shape = Enum.PartType.Ball, Position = Vector3.new(0, 16.5, 0), Size = Vector3.new(10.8, 10.2, 10.8), Color = Color3.fromRGB(248, 251, 255), Material = Enum.Material.Snow, Parent = snowman })
makePart({ Name = "HeadBall", Shape = Enum.PartType.Ball, Position = Vector3.new(0, 24.0, 0), Size = Vector3.new(7.8, 7.4, 7.8), Color = Color3.fromRGB(250, 252, 255), Material = Enum.Material.Snow, Parent = snowman })

makePart({ Name = "ScarfRing", Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(0, 20.6, 0) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(1.8, 8.2, 8.2), Color = Color3.fromRGB(91, 125, 177), Parent = snowman })
makePart({ Name = "ScarfTail", CFrame = CFrame.new(2.8, 17.5, 3.8) * CFrame.Angles(0, 0, math.rad(-14)), Size = Vector3.new(1.6, 5.2, 0.9), Color = Color3.fromRGB(91, 125, 177), Parent = snowman })

makePart({ Name = "HatBrim", Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(0, 27.6, 0) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(0.8, 9.6, 9.6), Color = Color3.fromRGB(28, 33, 56), Parent = snowman })
makePart({ Name = "HatBand", Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(0, 28.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(1.1, 6.4, 6.4), Color = Color3.fromRGB(245, 197, 66), Parent = snowman })
makePart({ Name = "HatTop",  Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(0, 31.2, 0) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(4.4, 6.2, 6.2), Color = Color3.fromRGB(28, 33, 56), Parent = snowman })

makePart({ Name = "EyeL", Shape = Enum.PartType.Ball, Position = Vector3.new(-1.5, 24.8, 3.5), Size = Vector3.new(0.9, 0.9, 0.9), Color = Color3.fromRGB(28, 33, 56), Parent = snowman })
makePart({ Name = "EyeR", Shape = Enum.PartType.Ball, Position = Vector3.new(1.5, 24.8, 3.5),  Size = Vector3.new(0.9, 0.9, 0.9), Color = Color3.fromRGB(28, 33, 56), Parent = snowman })
makePart({ Name = "CarrotNose", CFrame = CFrame.new(0, 23.8, 4.7), Size = Vector3.new(1.1, 1.1, 3.2), Color = Color3.fromRGB(235, 118, 44), Parent = snowman })
for _, by in ipairs({ 14.5, 17.0, 19.0 }) do
	makePart({ Name = "Button", Shape = Enum.PartType.Ball, Position = Vector3.new(0, by, 5.1), Size = Vector3.new(0.85, 0.85, 0.85), Color = Color3.fromRGB(28, 33, 56), Parent = snowman })
end
makePart({ Name = "ArmL", CFrame = CFrame.new(-7.6, 17.5, 0) * CFrame.Angles(0, 0, math.rad(28)), Size = Vector3.new(6.8, 0.85, 0.85), Color = Color3.fromRGB(138, 90, 51), Material = Enum.Material.Wood, Parent = snowman })
makePart({ Name = "ArmR", CFrame = CFrame.new(7.6, 17.5, 0) * CFrame.Angles(0, 0, math.rad(-28)), Size = Vector3.new(6.8, 0.85, 0.85), Color = Color3.fromRGB(138, 90, 51), Material = Enum.Material.Wood, Parent = snowman })

local NATION_STYLES = {
	Duck    = { accent = Color3.fromRGB(245, 197, 66),  wall = Color3.fromRGB(254, 246, 224), wallAlt = Color3.fromRGB(250, 238, 204), floor = Color3.fromRGB(253, 244, 218), slot = Color3.fromRGB(248, 222, 140) },
	Bear    = { accent = Color3.fromRGB(169, 116, 79),  wall = Color3.fromRGB(243, 230, 216), wallAlt = Color3.fromRGB(232, 214, 194), floor = Color3.fromRGB(239, 226, 212), slot = Color3.fromRGB(210, 174, 142) },
	Cat     = { accent = Color3.fromRGB(155, 126, 217), wall = Color3.fromRGB(239, 232, 252), wallAlt = Color3.fromRGB(226, 216, 248), floor = Color3.fromRGB(236, 228, 250), slot = Color3.fromRGB(198, 178, 238) },
	Penguin = { accent = Color3.fromRGB(111, 183, 233), wall = Color3.fromRGB(226, 243, 254), wallAlt = Color3.fromRGB(208, 233, 250), floor = Color3.fromRGB(224, 241, 252), slot = Color3.fromRGB(158, 210, 244) },
}

for fId, style in pairs(NATION_STYLES) do
	local base = basesFolder:FindFirstChild("Base_" .. fId)
	if not base then continue end
	local floor = base:FindFirstChild("BaseFloor")
	local baseCF = floor.CFrame * CFrame.new(0, -0.06, -8)

	for _, n in ipairs({ "TerritoryDisc", "TerritoryRing" }) do
		local old = base:FindFirstChild(n)
		if old then old:Destroy() end
	end
	makePart({ Name = "TerritoryDisc", Shape = Enum.PartType.Cylinder, CFrame = baseCF * CFrame.new(0, 0.03, 5) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(0.06, 86, 86), Color = style.floor, CanCollide = false, Parent = base })
	makePart({ Name = "TerritoryRing", Shape = Enum.PartType.Cylinder, CFrame = baseCF * CFrame.new(0, 0.02, 5) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(0.05, 89, 89), Color = style.accent, CanCollide = false, Parent = base })
	floor.Color = style.floor

	for _, child in ipairs(base:GetChildren()) do
		if child.Name == "BaseSideTrim" then child.Color = style.accent; child.Size = Vector3.new(1.2, 0.3, 47.0)
		elseif child.Name == "Tower" then child.Color = style.wallAlt
		elseif child.Name == "TowerTrim" then child.Color = style.accent; child.Size = Vector3.new(1.5, 11.4, 11.4)
		elseif child.Name == "PrivacyWall" then child.Color = style.floor; child.Transparency = 1; child.CanCollide = false
		elseif string.sub(child.Name, 1, 9) == "TowerRoof" then child:Destroy() end
	end

	for _, tx in ipairs({ -27, 27 }) do
		for tier = 1, 3 do
			local diam = 10.6 - (tier - 1) * 3.0
			makePart({ Name = "TowerRoof_" .. tier, Shape = Enum.PartType.Cylinder, CFrame = baseCF * CFrame.new(tx, 27.6 + (tier - 1) * 2.0, -6) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(2.0, diam, diam), Color = style.accent, Parent = base })
		end
	end

	local shelves = base:FindFirstChild("Shelves")
	if shelves then
		for _, p in ipairs(shelves:GetChildren()) do
			if string.find(p.Name, "ShelfTerrace") then
				local isOdd = string.find(p.Name, "R1") or string.find(p.Name, "R3")
				p.Color = if isOdd then style.wall else style.wallAlt
			elseif string.find(p.Name, "ShelfFrontTrim") then
				p.Color = style.accent; p.Size = Vector3.new(43.2, 0.95, 0.55)
			end
		end
	end

	local slots = base:FindFirstChild("Slots")
	local placed = base:FindFirstChild("PlacedDucks")
	if placed then placed:ClearAllChildren() end
	if slots then
		for _, pad in ipairs(slots:GetChildren()) do
			if pad:IsA("BasePart") then
				pad.Color = style.slot; pad:SetAttribute("Occupied", false)
				local fb = pad:FindFirstChild("FrontBorder")
				if fb and fb:IsA("BasePart") then fb.Color = style.accent end
			end
		end
		for _, rc in ipairs({ {1, 1}, {1, 2}, {1, 4}, {1, 5}, {2, 2}, {2, 5} }) do
			local slot = slots:FindFirstChild(string.format("Slot_R%d_C%d", rc[1], rc[2]))
			if slot and slot:IsA("BasePart") and placed then
				slot:SetAttribute("Occupied", true)
				local duckCF = slot.CFrame * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, math.pi, 0)
				local duck = SnowCharacterFactory.Create(fId, fId, duckCF)
				duck.Name = string.format("Duck_R%d_C%d", rc[1], rc[2])
				duck:SetAttribute("Row", rc[1]); duck:SetAttribute("Col", rc[2]); duck:SetAttribute("FactionId", fId)
				duck.Parent = placed
			end
		end
	end
end
