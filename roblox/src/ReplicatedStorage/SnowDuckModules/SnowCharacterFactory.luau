-- ReplicatedStorage.SnowDuckModules.SnowCharacterFactory
-- Procedural low-poly clay snow character builder (distinct Duck/Bear/Cat/Penguin/Rabbit/Snowman silhouettes)

local SnowCharacterFactory = {}

local BODY_COLORS = {
	Duck     = { main = Color3.fromRGB(252, 248, 236), accent = Color3.fromRGB(245, 166, 35) },
	Rabbit   = { main = Color3.fromRGB(248, 244, 255), accent = Color3.fromRGB(242, 167, 195) },
	Bear     = { main = Color3.fromRGB(238, 222, 204), accent = Color3.fromRGB(138, 90, 51) },
	Cat      = { main = Color3.fromRGB(244, 240, 254), accent = Color3.fromRGB(155, 126, 217) },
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
	local S = 1.45

	local model = Instance.new("Model")
	model.Name = "Snow_" .. mold
	model:SetAttribute("MoldId", mold)
	model:SetAttribute("NationId", nation)
	model:SetAttribute("IceLevel", 0)
	model:SetAttribute("IcedAt", 0)
	model:SetAttribute("BodyCenterOffsetY", 1.0 * S)

	local body = addPart(model, "Body", Enum.PartType.Ball, Vector3.new(2.5, 2.0, 2.3) * S, base * CFrame.new(0, 1.0 * S, 0), palette.main, Enum.Material.Snow)
	model.PrimaryPart = body

	if mold == "Penguin" then
		addPart(model, "Belly", Enum.PartType.Ball, Vector3.new(1.7, 1.5, 1.1) * S, base * CFrame.new(0, 0.95 * S, 0.72 * S), Color3.fromRGB(246, 250, 255))
	end

	addPart(model, "Head", Enum.PartType.Ball, Vector3.new(1.85, 1.75, 1.85) * S, base * CFrame.new(0, 2.45 * S, 0), palette.main, Enum.Material.Snow)
	addPart(model, "LeftWing",  Enum.PartType.Ball, Vector3.new(0.65, 1.15, 0.9) * S, base * CFrame.new(-1.3 * S, 1.15 * S, 0) * CFrame.Angles(0, 0, math.rad(16)), palette.main, Enum.Material.Snow)
	addPart(model, "RightWing", Enum.PartType.Ball, Vector3.new(0.65, 1.15, 0.9) * S, base * CFrame.new(1.3 * S, 1.15 * S, 0) * CFrame.Angles(0, 0, math.rad(-16)), palette.main, Enum.Material.Snow)

	if mold == "Bear" then
		addPart(model, "LeftEar",  Enum.PartType.Ball, Vector3.new(0.68, 0.68, 0.5) * S, base * CFrame.new(-0.72 * S, 3.25 * S, 0), palette.main, Enum.Material.Snow)
		addPart(model, "RightEar", Enum.PartType.Ball, Vector3.new(0.68, 0.68, 0.5) * S, base * CFrame.new(0.72 * S, 3.25 * S, 0),  palette.main, Enum.Material.Snow)
	elseif mold == "Cat" then
		addPart(model, "LeftEar",  Enum.PartType.Wedge, Vector3.new(0.32, 0.75, 0.65) * S, base * CFrame.new(-0.58 * S, 3.35 * S, 0) * CFrame.Angles(0, math.rad(90), 0), palette.main)
		addPart(model, "RightEar", Enum.PartType.Wedge, Vector3.new(0.32, 0.75, 0.65) * S, base * CFrame.new(0.58 * S, 3.35 * S, 0) * CFrame.Angles(0, math.rad(-90), 0), palette.main)
	elseif mold == "Rabbit" then
		addPart(model, "LeftEar",  Enum.PartType.Ball, Vector3.new(0.45, 1.25, 0.4) * S, base * CFrame.new(-0.42 * S, 3.65 * S, 0), palette.main, Enum.Material.Snow)
		addPart(model, "RightEar", Enum.PartType.Ball, Vector3.new(0.45, 1.25, 0.4) * S, base * CFrame.new(0.42 * S, 3.65 * S, 0),  palette.main, Enum.Material.Snow)
	end

	addPart(model, "LeftEye",  Enum.PartType.Ball, Vector3.new(0.24, 0.24, 0.24) * S, base * CFrame.new(-0.38 * S, 2.6 * S, 0.82 * S), Color3.fromRGB(28, 33, 56))
	addPart(model, "RightEye", Enum.PartType.Ball, Vector3.new(0.24, 0.24, 0.24) * S, base * CFrame.new(0.38 * S, 2.6 * S, 0.82 * S),  Color3.fromRGB(28, 33, 56))
	addPart(model, "LeftCheek",  Enum.PartType.Ball, Vector3.new(0.32, 0.2, 0.14) * S, base * CFrame.new(-0.62 * S, 2.34 * S, 0.76 * S), Color3.fromRGB(246, 184, 193))
	addPart(model, "RightCheek", Enum.PartType.Ball, Vector3.new(0.32, 0.2, 0.14) * S, base * CFrame.new(0.62 * S, 2.34 * S, 0.76 * S),  Color3.fromRGB(246, 184, 193))
	addPart(model, "Beak", Enum.PartType.Ball, Vector3.new(0.62, 0.32, 0.55) * S, base * CFrame.new(0, 2.32 * S, 0.95 * S), palette.accent)

	addPart(model, "Scarf",     Enum.PartType.Cylinder, Vector3.new(0.36, 1.78, 1.78) * S, base * CFrame.new(0, 1.76 * S, 0) * CFrame.Angles(0, 0, math.rad(90)), scarfColor)
	addPart(model, "ScarfTail", Enum.PartType.Block,    Vector3.new(0.35, 0.85, 0.18) * S, base * CFrame.new(0.62 * S, 1.38 * S, 0.75 * S) * CFrame.Angles(0, 0, math.rad(-14)), scarfColor)

	return model
end

return SnowCharacterFactory
