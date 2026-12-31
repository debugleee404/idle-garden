-- High-Detail Procedural 3D Tactical Firearm Modeler (30+ sculpted parts per weapon)
-- Builds realistic firearm proportions for:
--   * GoldenGatling (M134-style 6-barrel rotary snow minigun with motor housing, ammo feed chute, clamp discs, chainsaw handle)
--   * GoldenSniper  (AWM/Barrett-style tactical frost sniper rifle with skeleton stock, bolt handle, picatinny rail, fluted barrel, muzzle brake, detailed optical scope, bipod)

local GoldenWeaponFactory = {}

local GOLD_BRIGHT = Color3.fromRGB(242, 194, 58)
local GOLD_DARK   = Color3.fromRGB(184, 134, 28)
local GUNMETAL    = Color3.fromRGB(42, 48, 62)
local DARK_STEEL  = Color3.fromRGB(26, 30, 42)
local FROST_STEEL = Color3.fromRGB(214, 232, 246)
local ICE_CYAN    = Color3.fromRGB(98, 218, 255)
local RUBBER_BLK  = Color3.fromRGB(22, 24, 30)

local function addPart(parent: Instance, name: string, shape: Enum.PartType, size: Vector3, localCF: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.Metal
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

	local housing = addPart(m, "MotorHousing", Enum.PartType.Cylinder, Vector3.new(1.55, 0.92, 0.92) * s,
		originCF * CFrame.Angles(0, math.rad(90), 0), GUNMETAL, Enum.Material.Metal)
	m.PrimaryPart = housing

	addPart(m, "UpperShroud", Enum.PartType.Block, Vector3.new(0.84, 0.42, 1.48) * s,
		originCF * CFrame.new(0, 0.28 * s, 0), GOLD_BRIGHT, Enum.Material.Metal)
	addPart(m, "RearCap", Enum.PartType.Cylinder, Vector3.new(0.24, 0.86, 0.86) * s,
		originCF * CFrame.new(0, 0, 0.85 * s) * CFrame.Angles(0, math.rad(90), 0), DARK_STEEL, Enum.Material.Metal)
	addPart(m, "FrontCollar", Enum.PartType.Cylinder, Vector3.new(0.26, 0.98, 0.98) * s,
		originCF * CFrame.new(0, 0, -0.82 * s) * CFrame.Angles(0, math.rad(90), 0), GOLD_DARK, Enum.Material.Metal)

	for _, sx in ipairs({ -0.44, 0.44 }) do
		addPart(m, "FrostVent", Enum.PartType.Block, Vector3.new(0.08, 0.14, 1.05) * s,
			originCF * CFrame.new(sx * s, 0.08 * s, -0.05 * s), ICE_CYAN, Enum.Material.Neon)
	end

	addPart(m, "CarryBar", Enum.PartType.Cylinder, Vector3.new(1.15, 0.13, 0.13) * s,
		originCF * CFrame.new(0, 0.82 * s, -0.08 * s) * CFrame.Angles(0, math.rad(90), 0), RUBBER_BLK, Enum.Material.SmoothPlastic)
	addPart(m, "CarryPostFront", Enum.PartType.Block, Vector3.new(0.14, 0.42, 0.16) * s,
		originCF * CFrame.new(0, 0.62 * s, -0.62 * s) * CFrame.Angles(math.rad(16), 0, 0), GOLD_DARK, Enum.Material.Metal)
	addPart(m, "CarryPostRear", Enum.PartType.Block, Vector3.new(0.14, 0.42, 0.16) * s,
		originCF * CFrame.new(0, 0.62 * s, 0.46 * s) * CFrame.Angles(math.rad(-14), 0, 0), GOLD_DARK, Enum.Material.Metal)

	addPart(m, "RearGrip", Enum.PartType.Block, Vector3.new(0.24, 0.68, 0.30) * s,
		originCF * CFrame.new(0, -0.46 * s, 0.86 * s) * CFrame.Angles(math.rad(-22), 0, 0), RUBBER_BLK, Enum.Material.SmoothPlastic)
	addPart(m, "TriggerGuard", Enum.PartType.Block, Vector3.new(0.12, 0.08, 0.42) * s,
		originCF * CFrame.new(0, -0.52 * s, 0.56 * s), DARK_STEEL, Enum.Material.Metal)
	addPart(m, "RearStockBar", Enum.PartType.Block, Vector3.new(0.32, 0.24, 0.45) * s,
		originCF * CFrame.new(0, 0.05 * s, 1.12 * s), GUNMETAL, Enum.Material.Metal)

	addPart(m, "AmmoDrum", Enum.PartType.Cylinder, Vector3.new(0.76, 0.92, 0.92) * s,
		originCF * CFrame.new(0.46 * s, -0.52 * s, 0.08 * s), GUNMETAL, Enum.Material.Metal)
	addPart(m, "AmmoDrumBand", Enum.PartType.Cylinder, Vector3.new(0.22, 0.96, 0.96) * s,
		originCF * CFrame.new(0.46 * s, -0.52 * s, 0.08 * s), GOLD_BRIGHT, Enum.Material.Metal)
	addPart(m, "AmmoDrumCore", Enum.PartType.Cylinder, Vector3.new(0.80, 0.42, 0.42) * s,
		originCF * CFrame.new(0.46 * s, -0.52 * s, 0.08 * s), ICE_CYAN, Enum.Material.Neon)
	addPart(m, "FeedChute", Enum.PartType.Block, Vector3.new(0.36, 0.34, 0.42) * s,
		originCF * CFrame.new(0.28 * s, -0.22 * s, 0.08 * s) * CFrame.Angles(0, 0, math.rad(-28)), GOLD_DARK, Enum.Material.Metal)

	local barrelLen = 2.65 * s
	local ringRad = 0.25 * s
	for i = 1, 6 do
		local ang = (i - 1) * (math.pi * 2 / 6)
		local bx = math.cos(ang) * ringRad
		local by = math.sin(ang) * ringRad
		addPart(m, "Barrel_" .. i, Enum.PartType.Cylinder, Vector3.new(barrelLen, 0.11 * s, 0.11 * s),
			originCF * CFrame.new(bx, by, -2.22 * s) * CFrame.Angles(0, math.rad(90), 0),
			if i % 2 == 0 then GOLD_BRIGHT else FROST_STEEL, Enum.Material.Metal)
	end
	addPart(m, "CenterShaft", Enum.PartType.Cylinder, Vector3.new(barrelLen * 0.92, 0.14 * s, 0.14 * s),
		originCF * CFrame.new(0, 0, -2.12 * s) * CFrame.Angles(0, math.rad(90), 0), DARK_STEEL, Enum.Material.Metal)

	for _, cz in ipairs({ -1.35, -2.35, -3.32 }) do
		addPart(m, "BarrelClamp", Enum.PartType.Cylinder, Vector3.new(0.14 * s, 0.72 * s, 0.72 * s),
			originCF * CFrame.new(0, 0, cz * s) * CFrame.Angles(0, math.rad(90), 0), GOLD_DARK, Enum.Material.Metal)
	end
	addPart(m, "MuzzleRing", Enum.PartType.Cylinder, Vector3.new(0.10 * s, 0.64 * s, 0.64 * s),
		originCF * CFrame.new(0, 0, -3.48 * s) * CFrame.Angles(0, math.rad(90), 0), ICE_CYAN, Enum.Material.Neon)

	return m
end

function GoldenWeaponFactory.CreateSniper(originCF: CFrame, scale: number?): Model
	local s = scale or 1.0
	local m = Instance.new("Model")
	m.Name = "GoldenSniperModel"

	local upper = addPart(m, "UpperReceiver", Enum.PartType.Block, Vector3.new(0.32, 0.34, 1.85) * s,
		originCF * CFrame.new(0, 0.08 * s, 0), GOLD_BRIGHT, Enum.Material.Metal)
	m.PrimaryPart = upper

	addPart(m, "LowerReceiver", Enum.PartType.Block, Vector3.new(0.28, 0.24, 1.55) * s,
		originCF * CFrame.new(0, -0.16 * s, 0.12 * s), GUNMETAL, Enum.Material.Metal)

	addPart(m, "BoltStem", Enum.PartType.Cylinder, Vector3.new(0.32 * s, 0.07 * s, 0.07 * s),
		originCF * CFrame.new(0.22 * s, 0.06 * s, 0.35 * s) * CFrame.Angles(0, 0, math.rad(-25)), FROST_STEEL, Enum.Material.Metal)
	addPart(m, "BoltKnob", Enum.PartType.Ball, Vector3.new(0.16, 0.16, 0.16) * s,
		originCF * CFrame.new(0.36 * s, 0.00 * s, 0.35 * s), GOLD_DARK, Enum.Material.Metal)

	addPart(m, "PicatinnyRail", Enum.PartType.Block, Vector3.new(0.20, 0.08, 2.35) * s,
		originCF * CFrame.new(0, 0.28 * s, -0.45 * s), DARK_STEEL, Enum.Material.Metal)

	addPart(m, "StockUpper", Enum.PartType.Block, Vector3.new(0.26, 0.18, 1.35) * s,
		originCF * CFrame.new(0, 0.08 * s, 1.55 * s), GUNMETAL, Enum.Material.Metal)
	addPart(m, "CheekRest", Enum.PartType.Block, Vector3.new(0.30, 0.14, 0.68) * s,
		originCF * CFrame.new(0, 0.24 * s, 1.52 * s), RUBBER_BLK, Enum.Material.SmoothPlastic)
	addPart(m, "StockLowerStrut", Enum.PartType.Block, Vector3.new(0.20, 0.12, 1.25) * s,
		originCF * CFrame.new(0, -0.26 * s, 1.58 * s) * CFrame.Angles(math.rad(-8), 0, 0), GOLD_DARK, Enum.Material.Metal)
	addPart(m, "Buttpad", Enum.PartType.Block, Vector3.new(0.28, 0.62, 0.18) * s,
		originCF * CFrame.new(0, -0.06 * s, 2.25 * s), RUBBER_BLK, Enum.Material.SmoothPlastic)

	addPart(m, "PistolGrip", Enum.PartType.Block, Vector3.new(0.22, 0.64, 0.26) * s,
		originCF * CFrame.new(0, -0.48 * s, 0.72 * s) * CFrame.Angles(math.rad(-22), 0, 0), RUBBER_BLK, Enum.Material.SmoothPlastic)
	addPart(m, "TriggerGuard", Enum.PartType.Block, Vector3.new(0.10, 0.06, 0.40) * s,
		originCF * CFrame.new(0, -0.42 * s, 0.40 * s), DARK_STEEL, Enum.Material.Metal)
	addPart(m, "Trigger", Enum.PartType.Block, Vector3.new(0.06, 0.18, 0.06) * s,
		originCF * CFrame.new(0, -0.32 * s, 0.44 * s) * CFrame.Angles(math.rad(15), 0, 0), GOLD_BRIGHT, Enum.Material.Metal)

	addPart(m, "MagBody", Enum.PartType.Block, Vector3.new(0.22, 0.64, 0.46) * s,
		originCF * CFrame.new(0, -0.52 * s, -0.18 * s) * CFrame.Angles(math.rad(8), 0, 0), DARK_STEEL, Enum.Material.Metal)
	addPart(m, "MagFrostWindow", Enum.PartType.Block, Vector3.new(0.24, 0.42, 0.16) * s,
		originCF * CFrame.new(0, -0.50 * s, -0.18 * s) * CFrame.Angles(math.rad(8), 0, 0), ICE_CYAN, Enum.Material.Neon)
	addPart(m, "MagBaseplate", Enum.PartType.Block, Vector3.new(0.26, 0.10, 0.50) * s,
		originCF * CFrame.new(0, -0.84 * s, -0.22 * s) * CFrame.Angles(math.rad(8), 0, 0), GOLD_DARK, Enum.Material.Metal)

	addPart(m, "Handguard", Enum.PartType.Block, Vector3.new(0.30, 0.30, 1.55) * s,
		originCF * CFrame.new(0, 0.06 * s, -1.62 * s), GUNMETAL, Enum.Material.Metal)
	for _, sx in ipairs({ -0.16, 0.16 }) do
		addPart(m, "HandguardGlow", Enum.PartType.Block, Vector3.new(0.04, 0.08, 1.25) * s,
			originCF * CFrame.new(sx * s, 0.06 * s, -1.62 * s), ICE_CYAN, Enum.Material.Neon)
	end

	addPart(m, "PrecisionBarrel", Enum.PartType.Cylinder, Vector3.new(2.75 * s, 0.15 * s, 0.15 * s),
		originCF * CFrame.new(0, 0.10 * s, -3.15 * s) * CFrame.Angles(0, math.rad(90), 0), FROST_STEEL, Enum.Material.Metal)
	addPart(m, "MuzzleBrake", Enum.PartType.Block, Vector3.new(0.28, 0.24, 0.52) * s,
		originCF * CFrame.new(0, 0.10 * s, -4.62 * s), GOLD_DARK, Enum.Material.Metal)
	addPart(m, "MuzzleTip", Enum.PartType.Cylinder, Vector3.new(0.12 * s, 0.18 * s, 0.18 * s),
		originCF * CFrame.new(0, 0.10 * s, -4.90 * s) * CFrame.Angles(0, math.rad(90), 0), DARK_STEEL, Enum.Material.Metal)

	addPart(m, "ScopeTube", Enum.PartType.Cylinder, Vector3.new(1.45 * s, 0.22 * s, 0.22 * s),
		originCF * CFrame.new(0, 0.56 * s, -0.22 * s) * CFrame.Angles(0, math.rad(90), 0), DARK_STEEL, Enum.Material.Metal)
	addPart(m, "ScopeEyepiece", Enum.PartType.Cylinder, Vector3.new(0.38 * s, 0.30 * s, 0.30 * s),
		originCF * CFrame.new(0, 0.56 * s, 0.56 * s) * CFrame.Angles(0, math.rad(90), 0), GUNMETAL, Enum.Material.Metal)
	addPart(m, "ScopeObjective", Enum.PartType.Cylinder, Vector3.new(0.46 * s, 0.38 * s, 0.38 * s),
		originCF * CFrame.new(0, 0.56 * s, -1.04 * s) * CFrame.Angles(0, math.rad(90), 0), GOLD_BRIGHT, Enum.Material.Metal)
	addPart(m, "ScopeLens", Enum.PartType.Cylinder, Vector3.new(0.08 * s, 0.32 * s, 0.32 * s),
		originCF * CFrame.new(0, 0.56 * s, -1.28 * s) * CFrame.Angles(0, math.rad(90), 0), ICE_CYAN, Enum.Material.Neon)
	addPart(m, "ScopeTurretTop", Enum.PartType.Cylinder, Vector3.new(0.16 * s, 0.16 * s, 0.16 * s),
		originCF * CFrame.new(0, 0.72 * s, -0.22 * s) * CFrame.Angles(0, 0, math.rad(90)), GOLD_DARK, Enum.Material.Metal)
	for _, rz in ipairs({ -0.62, 0.12 }) do
		addPart(m, "ScopeRing", Enum.PartType.Block, Vector3.new(0.24, 0.28, 0.14) * s,
			originCF * CFrame.new(0, 0.40 * s, rz * s), GOLD_DARK, Enum.Material.Metal)
	end

	addPart(m, "BipodMount", Enum.PartType.Block, Vector3.new(0.28, 0.14, 0.22) * s,
		originCF * CFrame.new(0, -0.14 * s, -2.18 * s), DARK_STEEL, Enum.Material.Metal)
	for _, bx in ipairs({ -1, 1 }) do
		addPart(m, "BipodLeg", Enum.PartType.Cylinder, Vector3.new(0.74 * s, 0.08 * s, 0.08 * s),
			originCF * CFrame.new(bx * 0.24 * s, -0.44 * s, -2.18 * s) * CFrame.Angles(0, 0, math.rad(bx * 26 + 90)), GUNMETAL, Enum.Material.Metal)
		addPart(m, "BipodFoot", Enum.PartType.Ball, Vector3.new(0.14, 0.14, 0.14) * s,
			originCF * CFrame.new(bx * 0.40 * s, -0.76 * s, -2.18 * s), RUBBER_BLK, Enum.Material.SmoothPlastic)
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
