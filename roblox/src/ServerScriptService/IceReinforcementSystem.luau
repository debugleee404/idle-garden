-- ServerScriptService.IceReinforcementSystem
-- Stage 3: Water-Spray Ice Reinforcement (Lv.0 -> Lv.1 -> Lv.2 -> Lv.3)
-- Click any placed snow character -> water droplets splash + ice shell upgrades 1 tier (max 3).
-- Melts 1 level per 24h (86400s); Penguin nation melts 40% slower (0.6x rate).
-- Supports SparkleWater gamepass attribute (from docs/ROBLOX-MONETIZATION.md).

local Workspace = game:GetService("Workspace")

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")

local MAX_ICE = 3
local MELT_SECONDS_BASE = 86400 -- 24 hours per level
local NATION_MELT_RATE = {
	Duck = 1.0,
	Bear = 1.0,
	Cat = 1.0,
	Penguin = 0.6,
}

local ICE_VISUALS = {
	[1] = {
		scale = Vector3.new(4.3, 5.2, 4.1),
		color = Color3.fromRGB(212, 240, 255),
		transparency = 0.72,
		reflectance = 0.20,
		sparkleRate = 3,
		sparkleSize = 0.20,
		lightBrightness = 0.35,
		lightRange = 6,
		outlineTrans = 0.65,
	},
	[2] = {
		scale = Vector3.new(4.7, 5.6, 4.5),
		color = Color3.fromRGB(154, 216, 255),
		transparency = 0.50,
		reflectance = 0.45,
		sparkleRate = 9,
		sparkleSize = 0.30,
		lightBrightness = 1.0,
		lightRange = 9,
		outlineTrans = 0.38,
	},
	[3] = {
		scale = Vector3.new(5.1, 6.0, 4.9),
		color = Color3.fromRGB(98, 194, 255),
		transparency = 0.34,
		reflectance = 0.75,
		sparkleRate = 18,
		sparkleSize = 0.42,
		lightBrightness = 2.0,
		lightRange = 13,
		outlineTrans = 0.12,
	},
}

local function emitWaterSplash(body: BasePart)
	local att = body:FindFirstChild("WaterAttachment")
	if not att then
		att = Instance.new("Attachment")
		att.Name = "WaterAttachment"
		att.Position = Vector3.new(0, 1.2, 0)
		att.Parent = body
	end
	local droplets = att:FindFirstChild("WaterDroplets")
	if not droplets then
		droplets = Instance.new("ParticleEmitter")
		droplets.Name = "WaterDroplets"
		droplets.Enabled = false
		droplets.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(130, 212, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 250, 255)),
		})
		droplets.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.32),
			NumberSequenceKeypoint.new(1, 0.06),
		})
		droplets.Lifetime = NumberRange.new(0.35, 0.65)
		droplets.Speed = NumberRange.new(7, 14)
		droplets.Acceleration = Vector3.new(0, -28, 0)
		droplets.SpreadAngle = Vector2.new(75, 75)
		droplets.Parent = att
	end
	droplets:Emit(28)
end

local function updateIceVisuals(duck: Model, level: number)
	local body = duck.PrimaryPart or duck:FindFirstChild("Body")
	if not (body and body:IsA("BasePart")) then return end

	local oldShell = duck:FindFirstChild("IceShell")
	local oldRim = duck:FindFirstChild("IceRimHighlight")

	if level <= 0 then
		if oldShell then oldShell:Destroy() end
		if oldRim then oldRim:Destroy() end
		return
	end

	local v = ICE_VISUALS[math.clamp(level, 1, MAX_ICE)]
	local shell = oldShell
	if not (shell and shell:IsA("BasePart")) then
		shell = Instance.new("Part")
		shell.Name = "IceShell"
		shell.Shape = Enum.PartType.Ball
		shell.Anchored = true
		shell.CanCollide = false
		shell.TopSurface = Enum.SurfaceType.Smooth
		shell.BottomSurface = Enum.SurfaceType.Smooth
		shell.Material = Enum.Material.Glass
		shell.Parent = duck
	end

	shell.Size = v.scale
	shell.CFrame = body.CFrame * CFrame.new(0, 0.9, 0)
	shell.Color = v.color
	shell.Transparency = v.transparency
	shell.Reflectance = v.reflectance

	local sparkle = shell:FindFirstChild("IceSparkle")
	if not (sparkle and sparkle:IsA("ParticleEmitter")) then
		sparkle = Instance.new("ParticleEmitter")
		sparkle.Name = "IceSparkle"
		sparkle.Texture = "rbxassetid://243098098"
		sparkle.LightEmission = 0.85
		sparkle.Lifetime = NumberRange.new(0.45, 0.9)
		sparkle.Speed = NumberRange.new(0.6, 1.8)
		sparkle.SpreadAngle = Vector2.new(180, 180)
		sparkle.Parent = shell
	end
	local hasSparklePass = duck:GetAttribute("SparkleWater") == true
	sparkle.Enabled = true
	sparkle.Rate = v.sparkleRate * (if hasSparklePass then 1.6 else 1)
	sparkle.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.35, v.sparkleSize),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparkle.Color = ColorSequence.new(
		if hasSparklePass then Color3.fromRGB(255, 245, 196) else Color3.fromRGB(225, 247, 255)
	)

	local light = shell:FindFirstChild("IceGlow")
	if not (light and light:IsA("PointLight")) then
		light = Instance.new("PointLight")
		light.Name = "IceGlow"
		light.Color = Color3.fromRGB(165, 228, 255)
		light.Parent = shell
	end
	light.Brightness = v.lightBrightness
	light.Range = v.lightRange

	local hl = oldRim
	if not (hl and hl:IsA("Highlight")) then
		hl = Instance.new("Highlight")
		hl.Name = "IceRimHighlight"
		hl.Adornee = shell
		hl.FillColor = Color3.fromRGB(150, 220, 255)
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.Parent = duck
	end
	hl.FillTransparency = 0.90 - level * 0.04
	hl.OutlineTransparency = v.outlineTrans
end

local function computeCurrentIce(duck: Model, now: number): number
	local stored = duck:GetAttribute("IceLevel") or 0
	if stored <= 0 then return 0 end
	local icedAt = duck:GetAttribute("IcedAt") or now
	local nation = tostring(duck:GetAttribute("NationId") or "Duck")
	local rate = NATION_MELT_RATE[nation] or 1.0
	local meltInterval = MELT_SECONDS_BASE / rate
	local melted = math.floor(math.max(0, now - icedAt) / meltInterval)
	return math.max(0, stored - melted)
end

local function sprayDuck(duck: Model, player: Player?, now: number?): number
	local body = duck.PrimaryPart or duck:FindFirstChild("Body")
	if not (body and body:IsA("BasePart")) then return 0 end

	if player and player.Character and player.Character.PrimaryPart then
		local dist = (player.Character.PrimaryPart.Position - body.Position).Magnitude
		if dist > 45 then return duck:GetAttribute("IceLevel") or 0 end
	end

	local t = now or os.time()
	local current = computeCurrentIce(duck, t)
	emitWaterSplash(body)
	if current >= MAX_ICE then
		duck:SetAttribute("IcedAt", t)
		return MAX_ICE
	end

	local nextLv = current + 1
	duck:SetAttribute("IceLevel", nextLv)
	duck:SetAttribute("IcedAt", t)
	updateIceVisuals(duck, nextLv)
	return nextLv
end

local function wireDuck(duck: Instance)
	if not duck:IsA("Model") then return end
	local body = duck.PrimaryPart or duck:FindFirstChild("Body")
	if not (body and body:IsA("BasePart")) then return end
	if body:FindFirstChild("SprayClick") then return end

	local click = Instance.new("ClickDetector")
	click.Name = "SprayClick"
	click.MaxActivationDistance = 40
	click.Parent = body

	click.MouseClick:Connect(function(player)
		sprayDuck(duck, player)
	end)

	local cur = computeCurrentIce(duck, os.time())
	if cur > 0 then
		updateIceVisuals(duck, cur)
	end
end

for _, base in ipairs(basesFolder:GetChildren()) do
	local placed = base:FindFirstChild("PlacedDucks")
	if placed then
		for _, d in ipairs(placed:GetChildren()) do
			wireDuck(d)
		end
		placed.ChildAdded:Connect(function(d)
			task.wait(0.05)
			wireDuck(d)
		end)
	end
end

task.spawn(function()
	while true do
		task.wait(60)
		local now = os.time()
		for _, base in ipairs(basesFolder:GetChildren()) do
			local placed = base:FindFirstChild("PlacedDucks")
			if placed then
				for _, d in ipairs(placed:GetChildren()) do
					if d:IsA("Model") then
						local stored = d:GetAttribute("IceLevel") or 0
						if stored > 0 then
							local cur = computeCurrentIce(d, now)
							if cur ~= stored then
								d:SetAttribute("IceLevel", cur)
								updateIceVisuals(d, cur)
							end
						end
					end
				end
			end
		end
	end
end)

local sprayFn = Instance.new("BindableFunction")
sprayFn.Name = "SprayDuck"
sprayFn.OnInvoke = function(duck: Model, times: number?)
	local lv = 0
	for _ = 1, (times or 1) do
		lv = sprayDuck(duck, nil, os.time())
	end
	return lv
end
sprayFn.Parent = script

local meltFn = Instance.new("BindableFunction")
meltFn.Name = "SimulateMeltHours"
meltFn.OnInvoke = function(duck: Model, hours: number)
	local now = os.time()
	local fakeNow = now + math.floor(hours * 3600)
	local cur = computeCurrentIce(duck, fakeNow)
	duck:SetAttribute("IceLevel", cur)
	duck:SetAttribute("IcedAt", now)
	updateIceVisuals(duck, cur)
	return cur
end
meltFn.Parent = script
