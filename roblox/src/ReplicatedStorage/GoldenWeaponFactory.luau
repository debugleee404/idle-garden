-- Procedural 3D Low-Poly Clay/Gold Weapon Modeler
-- Builds detailed 3D models for: GoldenGatling (6-barrel snow minigun) & GoldenSniper (scoped frost sniper rifle)
local GoldenWeaponFactory = {}

local GOLD_MAIN  = Color3.fromRGB(245, 197, 66)
local GOLD_DEEP  = Color3.fromRGB(198, 146, 32)
local SNOW_WHITE = Color3.fromRGB(244, 250, 255)
local ICE_CYAN   = Color3.fromRGB(118, 222, 255)
local NAVY_GRIP  = Color3.fromRGB(28, 33, 56)

local function addPart(parent: Instance, name: string, shape: Enum.PartType, size: Vector3, localCF: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = localCF
	p.Parent = parent
	return p
end

function GoldenWeaponFactory.CreateGatling(originCF: CFrame, scale: number?): Model
	local s = scale or 1.0
	local m = Instance.new("Model")
	m.Name = "GoldenGatlingModel"

	local body = addPart(m, "Receiver", Enum.PartType.Block, Vector3.new(0.85, 0.85, 1.8) * s, originCF, GOLD_MAIN, Enum.Material.Metal)
	m.PrimaryPart = body

	addPart(m, "SnowDrum", Enum.PartType.Cylinder, Vector3.new(0.95, 1.15, 1.15) * s,
		originCF * CFrame.new(0, -0.58 * s, 0.1 * s), SNOW_WHITE, Enum.Material.Snow)
	addPart(m, "DrumRim", Enum.PartType.Cylinder, Vector3.new(0.2, 1.22, 1.22) * s,
		originCF * CFrame.new(0, -0.58 * s, 0.1 * s), GOLD_DEEP, Enum.Material.Metal)

	addPart(m, "Grip", Enum.PartType.Block, Vector3.new(0.32, 0.78, 0.36) * s,
		originCF * CFrame.new(0, -0.55 * s, 0.72 * s) * CFrame.Angles(math.rad(-18), 0, 0), NAVY_GRIP)
	addPart(m, "TopHandleBar", Enum.PartType.Block, Vector3.new(0.22, 0.18, 1.1) * s,
		originCF * CFrame.new(0, 0.72 * s, 0.05 * s), NAVY_GRIP)
	for _, hz in ipairs({ -0.42, 0.48 }) do
		addPart(m, "HandlePost", Enum.PartType.Block, Vector3.new(0.22, 0.35, 0.18) * s,
			originCF * CFrame.new(0, 0.52 * s, hz * s), GOLD_DEEP, Enum.Material.Metal)
	end

	local barrelLen = 2.35 * s
	local ringRad = 0.24 * s
	for i = 1, 6 do
		local ang = (i - 1) * (math.pi * 2 / 6)
		local bx = math.cos(ang) * ringRad
		local by = math.sin(ang) * ringRad
		addPart(m, "Barrel_" .. i, Enum.PartType.Cylinder, Vector3.new(barrelLen, 0.14 * s, 0.14 * s),
			originCF * CFrame.new(bx, by, -1.95 * s) * CFrame.Angles(0, math.rad(90), 0),
			if i % 2 == 0 then ICE_CYAN else GOLD_MAIN,
			if i % 2 == 0 then Enum.Material.Neon else Enum.Material.Metal)
	end

	for _, cz in ipairs({ -1.35, -2.65 }) do
		addPart(m, "ClampRing", Enum.PartType.Cylinder, Vector3.new(0.18 * s, 0.76 * s, 0.76 * s),
			originCF * CFrame.new(0, 0, cz * s) * CFrame.Angles(0, math.rad(90), 0), GOLD_DEEP, Enum.Material.Metal)
	end

	return m
end

function GoldenWeaponFactory.CreateSniper(originCF: CFrame, scale: number?): Model
	local s = scale or 1.0
	local m = Instance.new("Model")
	m.Name = "GoldenSniperModel"

	local body = addPart(m, "Receiver", Enum.PartType.Block, Vector3.new(0.42, 0.58, 2.2) * s, originCF, GOLD_MAIN, Enum.Material.Metal)
	m.PrimaryPart = body

	addPart(m, "Stock", Enum.PartType.Block, Vector3.new(0.36, 0.52, 1.35) * s,
		originCF * CFrame.new(0, -0.08 * s, 1.65 * s), NAVY_GRIP)
	addPart(m, "StockGoldTrim", Enum.PartType.Block, Vector3.new(0.40, 0.56, 0.22) * s,
		originCF * CFrame.new(0, -0.08 * s, 2.28 * s), GOLD_DEEP, Enum.Material.Metal)
	addPart(m, "PistolGrip", Enum.PartType.Block, Vector3.new(0.28, 0.68, 0.30) * s,
		originCF * CFrame.new(0, -0.52 * s, 0.78 * s) * CFrame.Angles(math.rad(-20), 0, 0), NAVY_GRIP)

	addPart(m, "FrostMag", Enum.PartType.Block, Vector3.new(0.28, 0.65, 0.48) * s,
		originCF * CFrame.new(0, -0.52 * s, -0.15 * s), ICE_CYAN, Enum.Material.Neon)

	addPart(m, "LongBarrel", Enum.PartType.Cylinder, Vector3.new(3.1 * s, 0.20 * s, 0.20 * s),
		originCF * CFrame.new(0, 0.08 * s, -2.55 * s) * CFrame.Angles(0, math.rad(90), 0), SNOW_WHITE, Enum.Material.Ice)
	addPart(m, "BarrelGlowCore", Enum.PartType.Block, Vector3.new(0.26, 0.14, 1.8) * s,
		originCF * CFrame.new(0, 0.08 * s, -1.9 * s), ICE_CYAN, Enum.Material.Neon)
	addPart(m, "MuzzleBrake", Enum.PartType.Block, Vector3.new(0.32, 0.32, 0.45) * s,
		originCF * CFrame.new(0, 0.08 * s, -4.15 * s), GOLD_DEEP, Enum.Material.Metal)

	addPart(m, "ScopeTube", Enum.PartType.Cylinder, Vector3.new(1.55 * s, 0.34 * s, 0.34 * s),
		originCF * CFrame.new(0, 0.62 * s, -0.15 * s) * CFrame.Angles(0, math.rad(90), 0), GOLD_DEEP, Enum.Material.Metal)
	addPart(m, "ScopeLensFront", Enum.PartType.Cylinder, Vector3.new(0.12 * s, 0.40 * s, 0.40 * s),
		originCF * CFrame.new(0, 0.62 * s, -0.94 * s) * CFrame.Angles(0, math.rad(90), 0), ICE_CYAN, Enum.Material.Neon)
	for _, mz in ipairs({ -0.5, 0.2 }) do
		addPart(m, "ScopeMount", Enum.PartType.Block, Vector3.new(0.22, 0.32, 0.18) * s,
			originCF * CFrame.new(0, 0.40 * s, mz * s), NAVY_GRIP)
	end

	for _, bx in ipairs({ -0.28, 0.28 }) do
		addPart(m, "BipodLeg", Enum.PartType.Block, Vector3.new(0.10, 0.68, 0.10) * s,
			originCF * CFrame.new(bx * s, -0.40 * s, -1.85 * s) * CFrame.Angles(0, 0, math.rad(bx > 0 and 22 or -22)), NAVY_GRIP)
	end

	return m
end

function GoldenWeaponFactory.Create(weaponId: string, originCF: CFrame, scale: number?): Model?
	if weaponId == "GoldenGatling" then
		return GoldenWeaponFactory.CreateGatling(originCF, scale)
	elseif weaponId == "GoldenSniper" then
		return GoldenWeaponFactory.CreateSniper(originCF, scale)
	end
	return nil
end

return GoldenWeaponFactory
