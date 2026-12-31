-- ReplicatedStorage.SnowDuckModules.SnowCharacterFactory
-- Procedural low-poly clay snow duck character builder

local SnowCharacterFactory = {}

local BODY_COLORS = {
	Duck     = { main = Color3.fromRGB(246, 250, 255), accent = Color3.fromRGB(245, 166, 35) },
	Rabbit   = { main = Color3.fromRGB(248, 244, 255), accent = Color3.fromRGB(242, 167, 195) },
	Bear     = { main = Color3.fromRGB(240, 228, 214), accent = Color3.fromRGB(138, 90, 51) },
	Cat      = { main = Color3.fromRGB(246, 245, 252), accent = Color3.fromRGB(155, 126, 217) },
	Penguin  = { main = Color3.fromRGB(58, 74, 99),    accent = Color3.fromRGB(245, 166, 35) },
	Snowman  = { main = Color3.fromRGB(246, 250, 255), accent = Color3.fromRGB(228, 87, 46) },
	GoldDuck = { main = Color3.fromRGB(255, 232, 152), accent = Color3.fromRGB(228, 87, 46) },
}

local NATION_SCARF = {
	Duck    = Color3.fromRGB(245, 197, 66),
	Bear    = Color3.fromRGB(169, 116, 79),
	Cat     = Color3.fromRGB(155, 126, 217),
	Penguin = Color3.fromRGB(111, 183, 233),
}

local function addPart(parent, name, shape, size, offset, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = offset
	p.Parent = parent
	return p
end

function SnowCharacterFactory.Create(moldId: string?, nationId: string?, originCFrame: CFrame?)
	local mold = moldId or "Duck"
	local nation = nationId or "Duck"
	local palette = BODY_COLORS[mold] or BODY_COLORS.Duck
	local scarfColor = NATION_SCARF[nation] or NATION_SCARF.Duck
	local base = originCFrame or CFrame.new(0, 0, 0)

	local model = Instance.new("Model")
	model.Name = "Snow_" .. mold
	model:SetAttribute("MoldId", mold)
	model:SetAttribute("NationId", nation)
	model:SetAttribute("IceLevel", 0)
	model:SetAttribute("IcedAt", 0)

	local body = addPart(model, "Body", Enum.PartType.Ball, Vector3.new(2.5, 2.0, 2.3), base * CFrame.new(0, 1.0, 0), palette.main, Enum.Material.Snow)
	model.PrimaryPart = body

	addPart(model, "Head", Enum.PartType.Ball, Vector3.new(1.85, 1.75, 1.85), base * CFrame.new(0, 2.45, 0), palette.main, Enum.Material.Snow)
	addPart(model, "LeftWing",  Enum.PartType.Ball, Vector3.new(0.65, 1.15, 0.9), base * CFrame.new(-1.3, 1.15, 0) * CFrame.Angles(0, 0, math.rad(16)), palette.main, Enum.Material.Snow)
	addPart(model, "RightWing", Enum.PartType.Ball, Vector3.new(0.65, 1.15, 0.9), base * CFrame.new(1.3, 1.15, 0) * CFrame.Angles(0, 0, math.rad(-16)), palette.main, Enum.Material.Snow)

	addPart(model, "LeftEye",  Enum.PartType.Ball, Vector3.new(0.24, 0.24, 0.24), base * CFrame.new(-0.38, 2.6, 0.82), Color3.fromRGB(28, 33, 56))
	addPart(model, "RightEye", Enum.PartType.Ball, Vector3.new(0.24, 0.24, 0.24), base * CFrame.new(0.38, 2.6, 0.82),  Color3.fromRGB(28, 33, 56))
	addPart(model, "LeftCheek",  Enum.PartType.Ball, Vector3.new(0.32, 0.2, 0.14), base * CFrame.new(-0.62, 2.34, 0.76), Color3.fromRGB(246, 184, 193))
	addPart(model, "RightCheek", Enum.PartType.Ball, Vector3.new(0.32, 0.2, 0.14), base * CFrame.new(0.62, 2.34, 0.76),  Color3.fromRGB(246, 184, 193))
	addPart(model, "Beak", Enum.PartType.Ball, Vector3.new(0.62, 0.32, 0.55), base * CFrame.new(0, 2.32, 0.95), palette.accent)

	addPart(model, "Scarf",     Enum.PartType.Cylinder, Vector3.new(0.36, 1.78, 1.78), base * CFrame.new(0, 1.76, 0) * CFrame.Angles(0, 0, math.rad(90)), scarfColor)
	addPart(model, "ScarfTail", Enum.PartType.Block,    Vector3.new(0.35, 0.85, 0.18), base * CFrame.new(0.62, 1.38, 0.75) * CFrame.Angles(0, 0, math.rad(-14)), scarfColor)

	return model
end

return SnowCharacterFactory
