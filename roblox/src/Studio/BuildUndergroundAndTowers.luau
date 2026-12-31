-- Studio Edit Script: Build 4 Diagonal Surface Watchtowers + Cross-Shaped Underground Ice Tunnel Network
-- Watchtowers: (±44, 0, ±44), height 16 observation deck, waist-high cover parapets, wooden stairs, and quick launch pad.
-- Underground Tunnels: Y = -24, 4 cardinal surface hatches at ±72 studs, glowing ice corridors, sealed central hub with Refill Crystal & Speed Boost Pad.
local Workspace = game:GetService("Workspace")
local arena = Workspace:WaitForChild("SnowDuckArena")

local oldExtras = arena:FindFirstChild("ArenaPlaygroundExtras")
if oldExtras then oldExtras:Destroy() end

local extras = Instance.new("Folder")
extras.Name = "ArenaPlaygroundExtras"
extras.Parent = arena

local SNOW_LIGHT = Color3.fromRGB(238, 245, 252)
local ICE_BLUE   = Color3.fromRGB(142, 206, 248)
local ICE_DEEP   = Color3.fromRGB(91, 125, 177)
local NAVY       = Color3.fromRGB(28, 33, 56)
local WOOD       = Color3.fromRGB(168, 126, 92)
local GOLD_GLOW  = Color3.fromRGB(255, 224, 130)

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

-- 1. 4 Surface Watchtowers
local towersFolder = Instance.new("Folder")
towersFolder.Name = "SurfaceWatchtowers"
towersFolder.Parent = extras

local TOWER_COORDS = {
	{ name = "Watchtower_NE", pos = Vector3.new(44, 0, -44),  yaw = math.rad(-135), color = Color3.fromRGB(245, 197, 66) },
	{ name = "Watchtower_NW", pos = Vector3.new(-44, 0, -44), yaw = math.rad(135),  color = Color3.fromRGB(111, 183, 233) },
	{ name = "Watchtower_SE", pos = Vector3.new(44, 0, 44),   yaw = math.rad(-45),  color = Color3.fromRGB(155, 126, 217) },
	{ name = "Watchtower_SW", pos = Vector3.new(-44, 0, 44),  yaw = math.rad(45),   color = Color3.fromRGB(169, 116, 79) },
}

for _, tInfo in ipairs(TOWER_COORDS) do
	local model = Instance.new("Model")
	model.Name = tInfo.name
	model.Parent = towersFolder

	local baseCF = CFrame.new(tInfo.pos) * CFrame.Angles(0, tInfo.yaw, 0)
	makePart({ Name = "TowerShaft", Size = Vector3.new(10, 15, 10), CFrame = baseCF * CFrame.new(0, 7.5, 0), Color = SNOW_LIGHT, Material = Enum.Material.Snow }, model)
	makePart({ Name = "TowerBaseTrim", Size = Vector3.new(11.2, 1.2, 11.2), CFrame = baseCF * CFrame.new(0, 0.6, 0), Color = ICE_DEEP, Material = Enum.Material.SmoothPlastic }, model)
	makePart({ Name = "TowerDeck", Size = Vector3.new(14, 1.2, 14), CFrame = baseCF * CFrame.new(0, 15.6, 0), Color = SNOW_LIGHT, Material = Enum.Material.Snow }, model)
	makePart({ Name = "TowerDeckTrim", Size = Vector3.new(14.6, 0.7, 14.6), CFrame = baseCF * CFrame.new(0, 15.0, 0), Color = tInfo.color, Material = Enum.Material.SmoothPlastic }, model)

	local parapets = {
		{ size = Vector3.new(1.2, 3.2, 7.6), pos = Vector3.new(-6.4, 17.8, 0) },
		{ size = Vector3.new(1.2, 3.2, 7.6), pos = Vector3.new(6.4, 17.8, 0) },
	}
	for idx, pp in ipairs(parapets) do
		makePart({ Name = "Parapet_" .. idx, Size = pp.size, CFrame = baseCF * CFrame.new(pp.pos), Color = SNOW_LIGHT, Material = Enum.Material.Snow }, model)
		makePart({ Name = "ParapetTrim_" .. idx, Size = pp.size + Vector3.new(0.3, -2.7, 0.3), CFrame = baseCF * CFrame.new(pp.pos + Vector3.new(0, 1.75, 0)), Color = tInfo.color, Material = Enum.Material.SmoothPlastic }, model)
	end

	makePart({ Name = "FlagPole", Size = Vector3.new(0.35, 7, 0.35), CFrame = baseCF * CFrame.new(-5.8, 22.8, -5.8), Color = WOOD, Material = Enum.Material.Wood }, model)
	makePart({ Name = "TowerFlag", Size = Vector3.new(3.4, 1.8, 0.2), CFrame = baseCF * CFrame.new(-4.1, 25.0, -5.8), Color = tInfo.color, Material = Enum.Material.SmoothPlastic }, model)

	-- Symmetric Left (+Z) and Right (-Z) staircases + smooth invisible ramp colliders
	for _, dir in ipairs({ 1, -1 }) do
		local tag = if dir == 1 then "L" else "R"
		for s = 1, 8 do
			makePart({ Name = "TowerStep_" .. tag .. "_" .. s, Size = Vector3.new(4.6, 0.85, 1.9), CFrame = baseCF * CFrame.new(0, s * 1.85 - 0.5, dir * (14.5 - s * 1.05)), Color = WOOD, Material = Enum.Material.Wood }, model)
		end
		local rampAngle = if dir == 1 then math.rad(60.5) else math.rad(-60.5)
		makePart({ Name = "StairRamp_" .. tag, Size = Vector3.new(4.6, 0.4, 17.2), CFrame = baseCF * CFrame.new(0, 7.8, dir * 10.1) * CFrame.Angles(rampAngle, 0, 0), Transparency = 1, CanCollide = true, CanQuery = false }, model)
	end

	local launchPad = makePart({
		Name = "TowerLaunchPad",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.7, 5.4, 5.4),
		CFrame = baseCF * CFrame.new(8.5, 0.35, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color = ICE_BLUE,
		Material = Enum.Material.Neon,
	}, model)
	launchPad:SetAttribute("LaunchY", 68)
	local lpBurst = Instance.new("ParticleEmitter")
	lpBurst.Name = "LaunchBurst"
	lpBurst.Enabled = false
	lpBurst.Lifetime = NumberRange.new(0.3, 0.55)
	lpBurst.Speed = NumberRange.new(8, 18)
	lpBurst.SpreadAngle = Vector2.new(50, 50)
	lpBurst.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	lpBurst.Parent = launchPad
end

-- 2. Underground Ice Tunnel Network
local tunnelsFolder = Instance.new("Folder")
tunnelsFolder.Name = "UndergroundTunnels"
tunnelsFolder.Parent = extras

local TUNNEL_Y = -24
local TUNNEL_H = 12
local TUNNEL_W = 14
local SHAFT_DIST = 72

makePart({ Name = "TunnelFloor_NS", Size = Vector3.new(TUNNEL_W, 1.5, SHAFT_DIST * 2 + 16), CFrame = CFrame.new(0, TUNNEL_Y - 0.75, 0), Color = Color3.fromRGB(214, 232, 248), Material = Enum.Material.Ice }, tunnelsFolder)
makePart({ Name = "TunnelCeil_NS", Size = Vector3.new(TUNNEL_W + 4, 1.5, SHAFT_DIST * 2 + 16), CFrame = CFrame.new(0, TUNNEL_Y + TUNNEL_H + 0.75, 0), Color = Color3.fromRGB(186, 212, 238), Material = Enum.Material.Snow }, tunnelsFolder)
makePart({ Name = "TunnelFloor_EW", Size = Vector3.new(SHAFT_DIST * 2 + 16, 1.5, TUNNEL_W), CFrame = CFrame.new(0, TUNNEL_Y - 0.75, 0), Color = Color3.fromRGB(214, 232, 248), Material = Enum.Material.Ice }, tunnelsFolder)
makePart({ Name = "TunnelCeil_EW", Size = Vector3.new(SHAFT_DIST * 2 + 16, 1.5, TUNNEL_W + 4), CFrame = CFrame.new(0, TUNNEL_Y + TUNNEL_H + 0.75, 0), Color = Color3.fromRGB(186, 212, 238), Material = Enum.Material.Snow }, tunnelsFolder)
makePart({ Name = "TunnelHubFloor", Size = Vector3.new(26, 1.6, 26), CFrame = CFrame.new(0, TUNNEL_Y - 0.7, 0), Color = Color3.fromRGB(228, 240, 252), Material = Enum.Material.SmoothPlastic }, tunnelsFolder)
makePart({ Name = "TunnelHubCeil", Size = Vector3.new(28, 1.6, 28), CFrame = CFrame.new(0, TUNNEL_Y + TUNNEL_H + 0.7, 0), Color = Color3.fromRGB(186, 212, 238), Material = Enum.Material.Snow }, tunnelsFolder)

local segLen = (SHAFT_DIST + 8) - 13
local segCenter = 13 + segLen * 0.5
for _, sign in ipairs({ -1, 1 }) do
	for _, side in ipairs({ -1, 1 }) do
		makePart({ Name = "TunnelWall_NS", Size = Vector3.new(2, TUNNEL_H, segLen), CFrame = CFrame.new(side * (TUNNEL_W * 0.5 + 1), TUNNEL_Y + TUNNEL_H * 0.5, sign * segCenter), Color = Color3.fromRGB(198, 222, 244), Material = Enum.Material.Snow }, tunnelsFolder)
		makePart({ Name = "TunnelWall_EW", Size = Vector3.new(segLen, TUNNEL_H, 2), CFrame = CFrame.new(sign * segCenter, TUNNEL_Y + TUNNEL_H * 0.5, side * (TUNNEL_W * 0.5 + 1)), Color = Color3.fromRGB(198, 222, 244), Material = Enum.Material.Snow }, tunnelsFolder)
		makePart({ Name = "TunnelHubCorner", Size = Vector3.new(2, TUNNEL_H, 7), CFrame = CFrame.new(sign * 13, TUNNEL_Y + TUNNEL_H * 0.5, side * 10.5), Color = Color3.fromRGB(198, 222, 244), Material = Enum.Material.Snow }, tunnelsFolder)
		makePart({ Name = "TunnelHubCorner", Size = Vector3.new(7, TUNNEL_H, 2), CFrame = CFrame.new(sign * 10.5, TUNNEL_Y + TUNNEL_H * 0.5, side * 13), Color = Color3.fromRGB(198, 222, 244), Material = Enum.Material.Snow }, tunnelsFolder)
	end
	makePart({ Name = "TunnelEnd_NS", Size = Vector3.new(TUNNEL_W + 4, TUNNEL_H, 2), CFrame = CFrame.new(0, TUNNEL_Y + TUNNEL_H * 0.5, sign * (SHAFT_DIST + 8)), Color = ICE_DEEP, Material = Enum.Material.Snow }, tunnelsFolder)
	makePart({ Name = "TunnelEnd_EW", Size = Vector3.new(2, TUNNEL_H, TUNNEL_W + 4), CFrame = CFrame.new(sign * (SHAFT_DIST + 8), TUNNEL_Y + TUNNEL_H * 0.5, 0), Color = ICE_DEEP, Material = Enum.Material.Snow }, tunnelsFolder)
end

for _, dist in ipairs({ -56, -28, 28, 56 }) do
	for _, pos in ipairs({ Vector3.new(0, TUNNEL_Y + TUNNEL_H - 1.2, dist), Vector3.new(dist, TUNNEL_Y + TUNNEL_H - 1.2, 0) }) do
		local lamp = makePart({ Name = "TunnelLamp", Shape = Enum.PartType.Ball, Size = Vector3.new(2.0, 2.0, 2.0), CFrame = CFrame.new(pos), Color = Color3.fromRGB(190, 236, 255), Material = Enum.Material.Neon, CanCollide = false }, tunnelsFolder)
		local pl = Instance.new("PointLight"); pl.Color = Color3.fromRGB(175, 228, 255); pl.Brightness = 1.4; pl.Range = 36; pl.Parent = lamp
	end
end

local crystal = makePart({ Name = "UndergroundRefillCrystal", Size = Vector3.new(3.4, 5.4, 3.4), CFrame = CFrame.new(0, TUNNEL_Y + 3.0, 0) * CFrame.Angles(0, math.rad(45), 0), Color = Color3.fromRGB(130, 220, 255), Material = Enum.Material.Neon, CanCollide = false }, tunnelsFolder)
local cLight = Instance.new("PointLight"); cLight.Color = Color3.fromRGB(130, 220, 255); cLight.Brightness = 2.0; cLight.Range = 38; cLight.Parent = crystal
makePart({ Name = "TunnelSpeedPad", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 13, 13), CFrame = CFrame.new(0, TUNNEL_Y + 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = GOLD_GLOW, Material = Enum.Material.Neon, CanCollide = false }, tunnelsFolder)

local PORTALS = {
	{ id = "North", label = "오리국 방면 땅굴",   surfPos = Vector3.new(0, 0, -SHAFT_DIST), ugPos = Vector3.new(0, TUNNEL_Y, -SHAFT_DIST), color = Color3.fromRGB(245, 197, 66) },
	{ id = "South", label = "곰국 방면 땅굴",     surfPos = Vector3.new(0, 0, SHAFT_DIST),  ugPos = Vector3.new(0, TUNNEL_Y, SHAFT_DIST),  color = Color3.fromRGB(169, 116, 79) },
	{ id = "East",  label = "고양이국 방면 땅굴", surfPos = Vector3.new(SHAFT_DIST, 0, 0),  ugPos = Vector3.new(SHAFT_DIST, TUNNEL_Y, 0),  color = Color3.fromRGB(155, 126, 217) },
	{ id = "West",  label = "펭귄국 방면 땅굴",   surfPos = Vector3.new(-SHAFT_DIST, 0, 0), ugPos = Vector3.new(-SHAFT_DIST, TUNNEL_Y, 0), color = Color3.fromRGB(111, 183, 233) },
}

for _, pInfo in ipairs(PORTALS) do
	makePart({ Name = "SurfaceHatchRim_" .. pInfo.id, Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.0, 9.6, 9.6), CFrame = CFrame.new(pInfo.surfPos + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = pInfo.color, Material = Enum.Material.SmoothPlastic }, tunnelsFolder)
	local surfPad = makePart({ Name = "TunnelEnterPad_" .. pInfo.id, Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.6, 7.6, 7.6), CFrame = CFrame.new(pInfo.surfPos + Vector3.new(0, 0.75, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = NAVY, Material = Enum.Material.Neon, CanCollide = false }, tunnelsFolder)
	surfPad:SetAttribute("PortalId", pInfo.id); surfPad:SetAttribute("PortalDirection", "Down")
	surfPad:SetAttribute("DestX", pInfo.ugPos.X); surfPad:SetAttribute("DestY", pInfo.ugPos.Y + 3.5); surfPad:SetAttribute("DestZ", pInfo.ugPos.Z)

	makePart({ Name = "UndergroundRim_" .. pInfo.id, Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.8, 8.6, 8.6), CFrame = CFrame.new(pInfo.ugPos + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = pInfo.color, Material = Enum.Material.SmoothPlastic }, tunnelsFolder)
	local ugPad = makePart({ Name = "TunnelExitPad_" .. pInfo.id, Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 6.8, 6.8), CFrame = CFrame.new(pInfo.ugPos + Vector3.new(0, 0.65, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = ICE_BLUE, Material = Enum.Material.Neon, CanCollide = false }, tunnelsFolder)
	ugPad:SetAttribute("PortalId", pInfo.id); ugPad:SetAttribute("PortalDirection", "Up")
	ugPad:SetAttribute("DestX", pInfo.surfPos.X); ugPad:SetAttribute("DestY", pInfo.surfPos.Y + 3.8); ugPad:SetAttribute("DestZ", pInfo.surfPos.Z)
end
