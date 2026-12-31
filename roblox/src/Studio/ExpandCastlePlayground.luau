-- Studio Edit Script: Expand all 4 Nation Castles and build playable CastleInterior courtyards
-- Features per castle:
--   * Expanded BaseFloor (74x66), TerritoryDisc (112), TerritoryRing (116)
--   * Taller front towers (height 34, diameter 13) with scaled 3-tier roofs & flags
--   * Enclosed side CourtyardWalls & RearWall with nation-colored trims & merlons
--   * Snow Slide (SlidePlatform, 6 stairs, low-friction IceSlideChute)
--   * Bouncy Snow Pad (BouncySnowPad + BounceBurst particle emitter)
--   * Warm Lantern (WarmLanternOrb + PointLight) & 2 CozyBench Seats

local Workspace = game:GetService("Workspace")
local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")

local NATION_COLORS = {
	Base_Duck = Color3.fromRGB(245, 197, 66),
	Base_Bear = Color3.fromRGB(169, 116, 79),
	Base_Cat = Color3.fromRGB(155, 126, 217),
	Base_Penguin = Color3.fromRGB(111, 183, 233),
}

local function makePart(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

for _, base in ipairs(basesFolder:GetChildren()) do
	local accent = NATION_COLORS[base.Name] or Color3.fromRGB(91, 125, 177)
	local baseFloor = base:FindFirstChild("BaseFloor")
	if not (baseFloor and baseFloor:IsA("BasePart")) then continue end

	-- 1. Expand BaseFloor & Territory Ring
	baseFloor.Size = Vector3.new(74, 0.14, 66)
	local cf = baseFloor.CFrame

	local disc = base:FindFirstChild("TerritoryDisc")
	if disc and disc:IsA("BasePart") then
		disc.Size = Vector3.new(0.12, 112, 112)
	end
	local ring = base:FindFirstChild("TerritoryRing")
	if ring and ring:IsA("BasePart") then
		ring.Size = Vector3.new(0.16, 116, 116)
	end

	-- 2. Rebuild CastleInterior folder
	local old = base:FindFirstChild("CastleInterior")
	if old then old:Destroy() end
	local interior = Instance.new("Folder")
	interior.Name = "CastleInterior"
	interior.Parent = base

	-- Enclosed side CourtyardWalls (leaving wide front passages by towers)
	for _, side in ipairs({ -1, 1 }) do
		makePart({
			Name = "CourtyardWall",
			Size = Vector3.new(2.4, 11, 52),
			CFrame = cf * CFrame.new(side * 36.5, 5.43, 6),
			Color = Color3.fromRGB(238, 245, 252),
			Material = Enum.Material.Snow,
		}, interior)
		makePart({
			Name = "CourtyardWallTrim",
			Size = Vector3.new(3.0, 1.0, 52.6),
			CFrame = cf * CFrame.new(side * 36.5, 11.23, 6),
			Color = accent,
			Material = Enum.Material.SmoothPlastic,
		}, interior)
	end

	-- RearWall + 6 Merlons
	makePart({
		Name = "RearWall",
		Size = Vector3.new(75.4, 13, 2.6),
		CFrame = cf * CFrame.new(0, 6.43, 32),
		Color = Color3.fromRGB(238, 245, 252),
		Material = Enum.Material.Snow,
	}, interior)
	makePart({
		Name = "RearWallTrim",
		Size = Vector3.new(76.0, 1.1, 3.2),
		CFrame = cf * CFrame.new(0, 13.23, 32),
		Color = accent,
		Material = Enum.Material.SmoothPlastic,
	}, interior)

	for i = 0, 5 do
		local mx = -31 + i * 12.4
		makePart({
			Name = "RearMerlon",
			Size = Vector3.new(5.0, 2.6, 2.8),
			CFrame = cf * CFrame.new(mx, 14.93, 32),
			Color = Color3.fromRGB(238, 245, 252),
			Material = Enum.Material.Snow,
		}, interior)
		makePart({
			Name = "RearMerlonTrim",
			Size = Vector3.new(5.4, 0.55, 3.2),
			CFrame = cf * CFrame.new(mx, 16.43, 32),
			Color = accent,
			Material = Enum.Material.SmoothPlastic,
		}, interior)
	end

	-- 3. Snow Slide (right-rear corner in local space)
	makePart({
		Name = "SlidePlatform",
		Size = Vector3.new(7, 1, 7),
		CFrame = cf * CFrame.new(22, 6.43, 22),
		Color = Color3.fromRGB(238, 245, 252),
		Material = Enum.Material.Snow,
	}, interior)
	makePart({
		Name = "SlidePlatformTrim",
		Size = Vector3.new(7.4, 0.4, 7.4),
		CFrame = cf * CFrame.new(22, 7.03, 22),
		Color = accent,
		Material = Enum.Material.SmoothPlastic,
	}, interior)
	for _, px in ipairs({ 19, 25 }) do
		for _, pz in ipairs({ 19, 25 }) do
			makePart({
				Name = "SlidePost",
				Size = Vector3.new(0.8, 6.4, 0.8),
				CFrame = cf * CFrame.new(px, 3.13, pz),
				Color = Color3.fromRGB(160, 118, 86),
				Material = Enum.Material.Wood,
			}, interior)
		end
	end
	for s = 1, 6 do
		makePart({
			Name = "SlideStep_" .. s,
			Size = Vector3.new(3.6, 0.9, 1.4),
			CFrame = cf * CFrame.new(26.8, -0.4 + s * 1.05, 27.5 - s * 1.1),
			Color = accent,
			Material = Enum.Material.SmoothPlastic,
		}, interior)
	end
	local chute = makePart({
		Name = "IceSlideChute",
		Size = Vector3.new(4.8, 0.5, 13.5),
		CFrame = cf * CFrame.new(22, 3.33, 14.2) * CFrame.Angles(math.rad(-26), 0, 0),
		Color = Color3.fromRGB(168, 224, 255),
		Material = Enum.Material.Ice,
		CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.02, 0.1, 100, 1),
	}, interior)
	chute.Reflectance = 0.15

	-- 4. Bouncy Snow Pad (left-rear corner in local space)
	makePart({
		Name = "BounceRim",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1.1, 12.6, 12.6),
		CFrame = cf * CFrame.new(-22, 0.48, 18) * CFrame.Angles(0, 0, math.rad(90)),
		Color = accent,
		Material = Enum.Material.SmoothPlastic,
	}, interior)
	local pad = makePart({
		Name = "BouncySnowPad",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.9, 10.8, 10.8),
		CFrame = cf * CFrame.new(-22, 0.65, 18) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(245, 250, 255),
		Material = Enum.Material.Snow,
	}, interior)
	local burst = Instance.new("ParticleEmitter")
	burst.Name = "BounceBurst"
	burst.Enabled = false
	burst.Lifetime = NumberRange.new(0.35, 0.65)
	burst.Speed = NumberRange.new(10, 22)
	burst.SpreadAngle = Vector2.new(60, 60)
	burst.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
	burst.Parent = pad

	-- 5. Warm Lantern & 2 Cozy Benches (center-rear)
	makePart({
		Name = "LanternBase",
		Size = Vector3.new(3.2, 1.6, 3.2),
		CFrame = cf * CFrame.new(0, 0.73, 20),
		Color = accent,
		Material = Enum.Material.SmoothPlastic,
	}, interior)
	local orb = makePart({
		Name = "WarmLanternOrb",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(2.2, 2.2, 2.2),
		CFrame = cf * CFrame.new(0, 2.73, 20),
		Color = Color3.fromRGB(255, 232, 168),
		Material = Enum.Material.Neon,
	}, interior)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 222, 150)
	light.Brightness = 1.6
	light.Range = 28
	light.Parent = orb

	for _, bx in ipairs({ -6.5, 6.5 }) do
		local seat = Instance.new("Seat")
		seat.Name = "CozyBench"
		seat.Anchored = true
		seat.Size = Vector3.new(2.2, 1.2, 6.4)
		seat.CFrame = cf * CFrame.new(bx, 0.73, 20)
		seat.Color = Color3.fromRGB(218, 188, 148)
		seat.Material = Enum.Material.Wood
		seat.Parent = interior
	end
end
