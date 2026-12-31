-- Handles Underground Tunnel Portals (Down/Up), Underground Center Refill + Speed Boost, and Watchtower Launch Pads.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local arena = Workspace:WaitForChild("SnowDuckArena")
local extras = arena:WaitForChild("ArenaPlaygroundExtras")
local towersFolder = extras:WaitForChild("SurfaceWatchtowers")
local tunnelsFolder = extras:WaitForChild("UndergroundTunnels")

local portalCooldowns: { [Model]: number } = {}
local launchCooldowns: { [Model]: number } = {}
local speedBoostUntil: { [Player]: number } = {}

-- 1. Watchtower Launch Pads
for _, tower in ipairs(towersFolder:GetChildren()) do
	local pad = tower:FindFirstChild("TowerLaunchPad")
	if pad and pad:IsA("BasePart") then
		local burst = pad:FindFirstChild("LaunchBurst")
		local launchY = tonumber(pad:GetAttribute("LaunchY")) or 68
		pad.Touched:Connect(function(hit)
			local char = hit.Parent
			if not (char and char:IsA("Model")) then return end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not (hrp and hrp:IsA("BasePart")) then return end

			local now = os.clock()
			if launchCooldowns[char] and (now - launchCooldowns[char]) < 0.7 then return end
			launchCooldowns[char] = now

			hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, launchY, hrp.AssemblyLinearVelocity.Z)
			if burst and burst:IsA("ParticleEmitter") then burst:Emit(20) end
		end)
	end
end

-- 2. Tunnel Enter / Exit Portals
for _, obj in ipairs(tunnelsFolder:GetChildren()) do
	if obj:IsA("BasePart") and obj:GetAttribute("PortalDirection") then
		obj.Touched:Connect(function(hit)
			local char = hit.Parent
			if not (char and char:IsA("Model")) then return end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not (hrp and hrp:IsA("BasePart")) then return end

			local now = os.clock()
			if portalCooldowns[char] and (now - portalCooldowns[char]) < 1.35 then return end
			portalCooldowns[char] = now

			local dx = tonumber(obj:GetAttribute("DestX")) or 0
			local dy = tonumber(obj:GetAttribute("DestY")) or 4
			local dz = tonumber(obj:GetAttribute("DestZ")) or 0
			char:PivotTo(CFrame.new(dx, dy, dz))
		end)
	end
end

-- 3. Underground Center Hub: Refill Crystal + Speed Boost Pad
local speedPad = tunnelsFolder:FindFirstChild("TunnelSpeedPad")
if speedPad and speedPad:IsA("BasePart") then
	speedPad.Touched:Connect(function(hit)
		local char = hit.Parent
		local player = char and Players:GetPlayerFromCharacter(char)
		if not player then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then return end

		local now = os.clock()
		local alreadyBoosted = speedBoostUntil[player] and speedBoostUntil[player] > now
		speedBoostUntil[player] = now + 4.5
		if not alreadyBoosted then
			local baseSpeed = hum.WalkSpeed
			hum.WalkSpeed = math.max(baseSpeed + 8, 30)
			task.spawn(function()
				while speedBoostUntil[player] and os.clock() < speedBoostUntil[player] do
					task.wait(0.25)
				end
				if hum and hum.Parent and hum.WalkSpeed > 26 then
					hum.WalkSpeed = math.max(22, hum.WalkSpeed - 8)
				end
			end)
		end
	end)
end

-- Underground Center Refill loop
local crystal = tunnelsFolder:FindFirstChild("UndergroundRefillCrystal")
task.spawn(function()
	while true do
		task.wait(0.45)
		if not (crystal and crystal:IsA("BasePart")) then continue end
		for _, player in ipairs(Players:GetPlayers()) do
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not (hrp and hrp:IsA("BasePart")) then continue end
			if (hrp.Position - crystal.Position).Magnitude <= 11 then
				local ammo = tonumber(player:GetAttribute("SnowAmmo")) or 0
				local maxAmmo = tonumber(player:GetAttribute("MaxSnowAmmo")) or 10
				if ammo < maxAmmo then
					player:SetAttribute("SnowAmmo", math.min(maxAmmo, ammo + 3))
				end
			end
		end
	end
end)
