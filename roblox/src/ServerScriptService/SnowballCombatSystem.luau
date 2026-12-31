-- ServerScriptService.SnowballCombatSystem
-- Stage 4+ / Performance & Hit-Juice Upgrade:
-- - MAX_VALID_RANGE = 120 studs (blocks home-base sniping at 135-stud arena radius)
-- - Enhanced Hit FX: Expanding shockwave ring + 45 snow/ice shards + 32 golden stars + defender castle shelf shake
-- - Dual Scoreboard: Player Score + Nation Score (+5 IceCrack, +10 Knockdown)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local throwRemote = remotes:WaitForChild("ThrowSnowball")
local hitRemote = remotes:WaitForChild("HitFeedback")

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")

local GRAVITY = Vector3.new(0, -58, 0)
local MIN_SPEED = 78
local MAX_SPEED = 132
local MAX_VALID_RANGE = 120
local THROW_COOLDOWN = 0.25

local lastThrowAt: { [Player]: number } = {}

local function spawnImpactFX(pos: Vector3, isIce: boolean)
	local holder = Instance.new("Part")
	holder.Name = "ImpactFX"
	holder.Anchored = true
	holder.CanCollide = false
	holder.Transparency = 1
	holder.Size = Vector3.new(0.5, 0.5, 0.5)
	holder.Position = pos
	holder.Parent = Workspace

	local ring = Instance.new("Part")
	ring.Name = "ImpactRing"
	ring.Shape = Enum.PartType.Ball
	ring.Anchored = true
	ring.CanCollide = false
	ring.Material = Enum.Material.Neon
	ring.Color = if isIce then Color3.fromRGB(130, 220, 255) else Color3.fromRGB(255, 244, 210)
	ring.Transparency = 0.35
	ring.Size = Vector3.new(1.5, 1.5, 1.5)
	ring.Position = pos
	ring.Parent = Workspace
	TweenService:Create(ring, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(9.5, 9.5, 9.5),
		Transparency = 1,
	}):Play()
	Debris:AddItem(ring, 0.35)

	local burst = Instance.new("ParticleEmitter")
	burst.Enabled = false
	burst.Color = ColorSequence.new(if isIce then Color3.fromRGB(120, 215, 255) else Color3.fromRGB(255, 255, 255))
	burst.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 0) })
	burst.Lifetime = NumberRange.new(0.4, 0.8)
	burst.Speed = NumberRange.new(14, 28)
	burst.Acceleration = Vector3.new(0, -38, 0)
	burst.SpreadAngle = Vector2.new(180, 180)
	burst.Parent = holder
	burst:Emit(45)

	local stars = Instance.new("ParticleEmitter")
	stars.Enabled = false
	stars.Texture = "rbxassetid://243098098"
	stars.Color = ColorSequence.new(Color3.fromRGB(255, 222, 85))
	stars.LightEmission = 1
	stars.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.95), NumberSequenceKeypoint.new(1, 0) })
	stars.Lifetime = NumberRange.new(0.45, 0.85)
	stars.Speed = NumberRange.new(14, 28)
	stars.SpreadAngle = Vector2.new(180, 180)
	stars.Parent = holder
	stars:Emit(32)

	Debris:AddItem(holder, 1.5)
end

local function shakeDefenderShelves(defenderBase: Model)
	local shelves = defenderBase:FindFirstChild("Shelves")
	if not shelves then return end
	task.spawn(function()
		local orig: { [BasePart]: CFrame } = {}
		for _, p in ipairs(shelves:GetChildren()) do
			if p:IsA("BasePart") then orig[p] = p.CFrame end
		end
		for i = 1, 5 do
			local amp = 0.28 * (1 - i / 6)
			local jitter = Vector3.new((math.random() - 0.5) * amp, (math.random() - 0.5) * amp * 0.5, (math.random() - 0.5) * amp)
			for p, cf in pairs(orig) do
				if p.Parent then p.CFrame = cf + jitter end
			end
			task.wait(0.03)
		end
		for p, cf in pairs(orig) do
			if p.Parent then p.CFrame = cf end
		end
	end)
end

local function awardPoints(shooter: Player?, shooterFaction: string, points: number)
	local atkBase = basesFolder:FindFirstChild("Base_" .. shooterFaction)
	if atkBase then
		atkBase:SetAttribute("Score", (atkBase:GetAttribute("Score") or 0) + points)
	end
	if shooter then
		shooter:SetAttribute("Score", (shooter:GetAttribute("Score") or 0) + points)
	end
end

local function findHitDuck(part: BasePart): (Model?, Model?)
	local cur: Instance? = part
	while cur and cur ~= Workspace do
		if cur:IsA("Model") and cur.Parent and cur.Parent.Name == "PlacedDucks" then
			local base = cur.Parent.Parent
			if base and base:IsA("Model") then return cur, base end
		end
		cur = cur.Parent
	end
	return nil, nil
end

local function handleDuckHit(shooter: Player?, shooterFaction: string, duck: Model, defenderBase: Model, hitPos: Vector3, hitDir: Vector3): string
	local defenderFaction = tostring(defenderBase:GetAttribute("FactionId") or "")
	if defenderFaction == shooterFaction then return "FriendlyIgnored" end

	shakeDefenderShelves(defenderBase)

	local iceLv = duck:GetAttribute("IceLevel") or 0
	if iceLv > 0 then
		local newLv = iceLv - 1
		duck:SetAttribute("IceLevel", newLv)
		if newLv <= 0 then
			local shell = duck:FindFirstChild("IceShell")
			local rim = duck:FindFirstChild("IceRimHighlight")
			if shell then shell:Destroy() end
			if rim then rim:Destroy() end
		else
			local shell = duck:FindFirstChild("IceShell")
			if shell and shell:IsA("BasePart") then
				shell.Transparency = 0.34 + (3 - newLv) * 0.19
			end
			local rim = duck:FindFirstChild("IceRimHighlight")
			if rim and newLv < 3 then rim:Destroy() end
		end
		spawnImpactFX(hitPos, true)
		awardPoints(shooter, shooterFaction, 5)
		if shooter then
			hitRemote:FireClient(shooter, hitPos, "IceCrack", 5)
			local qSys = game:GetService("ServerScriptService"):FindFirstChild("DailyQuestSystem")
			if qSys and qSys:FindFirstChild("RecordAction") then qSys.RecordAction:Fire(shooter, "Hit") end
		end
		return "IceCrack"
	end

	local row = duck:GetAttribute("Row")
	local col = duck:GetAttribute("Col")
	local slots = defenderBase:FindFirstChild("Slots")
	if slots and row and col then
		local slot = slots:FindFirstChild(string.format("Slot_R%d_C%d", row, col))
		if slot then slot:SetAttribute("Occupied", false) end
	end

	duck.Parent = Workspace
	for _, p in ipairs(duck:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Anchored = false
			p.CanCollide = true
			p.AssemblyLinearVelocity = hitDir.Unit * 32 + Vector3.new(0, 16, 0)
			p.AssemblyAngularVelocity = Vector3.new(math.random(-10, 10), math.random(-10, 10), math.random(-10, 10))
		end
	end
	Debris:AddItem(duck, 2.2)

	spawnImpactFX(hitPos, false)
	awardPoints(shooter, shooterFaction, 10)
	if shooter then
		hitRemote:FireClient(shooter, hitPos, "Knockdown", 10)
		local qSys = game:GetService("ServerScriptService"):FindFirstChild("DailyQuestSystem")
		if qSys and qSys:FindFirstChild("RecordAction") then qSys.RecordAction:Fire(shooter, "Hit") end
	end
	return "Knockdown"
end

local function launchSnowball(shooter: Player?, shooterFaction: string, origin: Vector3, direction: Vector3, chargeRatio: number): string
	local dir = direction.Unit
	local speed = MIN_SPEED + math.clamp(chargeRatio, 0, 1) * (MAX_SPEED - MIN_SPEED)
	local vel = dir * speed
	local pos = origin

	local ball = Instance.new("Part")
	ball.Name = "SnowballProjectile"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(1.15, 1.15, 1.15)
	ball.Color = Color3.fromRGB(252, 254, 255)
	ball.Material = Enum.Material.Snow
	ball.Anchored = true
	ball.CanCollide = false
	ball.Position = pos
	ball.Parent = Workspace

	local a0 = Instance.new("Attachment"); a0.Position = Vector3.new(0, 0.4, 0); a0.Parent = ball
	local a1 = Instance.new("Attachment"); a1.Position = Vector3.new(0, -0.4, 0); a1.Parent = ball
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0; trail.Attachment1 = a1
	trail.Lifetime = 0.25
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) })
	trail.Parent = ball

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { ball }
	if shooter and shooter.Character then table.insert(ignore, shooter.Character) end
	rayParams.FilterDescendantsInstances = ignore

	local resultTag = "Miss"
	local traveled = 0
	local elapsed = 0

	while elapsed < 3.5 do
		local dt = RunService.Heartbeat:Wait()
		elapsed += dt
		vel += GRAVITY * dt
		local step = vel * dt
		traveled += step.Magnitude

		if traveled > MAX_VALID_RANGE then
			resultTag = "OutOfRangeRejected"
			break
		end

		local hit = Workspace:Spherecast(pos, 1.2, step, rayParams)
		if hit then
			ball.Position = hit.Position
			local duck, defenderBase = findHitDuck(hit.Instance)
			if duck and defenderBase then
				resultTag = handleDuckHit(shooter, shooterFaction, duck, defenderBase, hit.Position, vel)
			else
				spawnImpactFX(hit.Position, false)
				resultTag = "TerrainHit"
			end
			break
		end

		pos += step
		ball.Position = pos
	end

	ball:Destroy()
	return resultTag
end

throwRemote.OnServerEvent:Connect(function(player: Player, aimDir: Vector3, chargeRatio: number)
	if typeof(aimDir) ~= "Vector3" or aimDir.Magnitude < 0.01 then return end
	if typeof(chargeRatio) ~= "number" then chargeRatio = 0 end

	local now = os.clock()
	if lastThrowAt[player] and (now - lastThrowAt[player]) < THROW_COOLDOWN then return end

	local ammo = player:GetAttribute("SnowAmmo") or 0
	if ammo <= 0 then return end

	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not (hrp and hrp:IsA("BasePart")) then return end

	lastThrowAt[player] = now
	player:SetAttribute("SnowAmmo", ammo - 1)

	local fId = tostring(player:GetAttribute("FactionId") or "Duck")
	local launchOrigin = hrp.Position + Vector3.new(0, 1.8, 0) + aimDir.Unit * 2.5

	task.spawn(function()
		launchSnowball(player, fId, launchOrigin, aimDir, chargeRatio)
	end)
end)

Players.PlayerRemoving:Connect(function(p) lastThrowAt[p] = nil end)

local testThrow = Instance.new("BindableFunction")
testThrow.Name = "TestThrowAt"
testThrow.OnInvoke = function(shooterFaction: string, origin: Vector3, targetPos: Vector3)
	local diff = targetPos - origin
	local dist = diff.Magnitude
	if dist > MAX_VALID_RANGE then return "OutOfRangeRejected" end
	local speed = MAX_SPEED
	local flightTime = dist / speed
	local aim = (diff - 0.5 * GRAVITY * flightTime * flightTime).Unit
	return launchSnowball(nil, shooterFaction, origin, aim, 1.0)
end
testThrow.Parent = script
