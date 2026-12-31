-- Dedicated Snow Reload System (R Key / Mobile Button / Refill Zone ProximityPrompt)
-- At Home Base SnowRefillZone or Underground Hub: Fast 0.35s FULL reload.
-- Anywhere in the snowy field: 1.0s snow-scoop reload (+5 SnowAmmo).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local reloadRemote = remotes:WaitForChild("ReloadSnow") :: RemoteEvent
local juiceRemote = remotes:FindFirstChild("JuiceFeedback")

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")
local extras = arena:FindFirstChild("ArenaPlaygroundExtras")
local tunnels = extras and extras:FindFirstChild("UndergroundTunnels")
local crystal = tunnels and tunnels:FindFirstChild("UndergroundRefillCrystal")

local reloadingPlayers: { [Player]: boolean } = {}

local function isNearFastRefill(player: Player): boolean
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not (hrp and hrp:IsA("BasePart")) then return false end

	local fId = tostring(player:GetAttribute("FactionId") or "")
	local base = basesFolder:FindFirstChild("Base_" .. fId)
	local rz = base and base:FindFirstChild("SnowRefillZone")
	if rz and rz:IsA("BasePart") and (hrp.Position - rz.Position).Magnitude <= 14.5 then
		return true
	end
	if crystal and crystal:IsA("BasePart") and (hrp.Position - crystal.Position).Magnitude <= 14.5 then
		return true
	end
	return false
end

local function doReload(player: Player)
	if reloadingPlayers[player] then return end
	if player:GetAttribute("IsFrozenKO") == true then return end

	local curAmmo = tonumber(player:GetAttribute("SnowAmmo")) or 0
	local maxAmmo = tonumber(player:GetAttribute("MaxSnowAmmo")) or 10
	if curAmmo >= maxAmmo then
		reloadRemote:FireClient(player, "Full", curAmmo, maxAmmo)
		return
	end

	reloadingPlayers[player] = true
	local fastZone = isNearFastRefill(player)
	local duration = if fastZone then 0.35 else 1.0

	reloadRemote:FireClient(player, if fastZone then "StartFast" else "StartField", curAmmo, maxAmmo)

	task.delay(duration, function()
		reloadingPlayers[player] = nil
		if not player.Parent or player:GetAttribute("IsFrozenKO") == true then return end

		local nowAmmo = tonumber(player:GetAttribute("SnowAmmo")) or 0
		local nowMax = tonumber(player:GetAttribute("MaxSnowAmmo")) or 10
		local newAmmo = if fastZone then nowMax else math.min(nowMax, nowAmmo + 5)
		player:SetAttribute("SnowAmmo", newAmmo)

		if juiceRemote and juiceRemote:IsA("RemoteEvent") then
			juiceRemote:FireClient(player, "CraftPop")
		end
		reloadRemote:FireClient(player, if fastZone then "DoneFast" else "DoneField", newAmmo, nowMax)
	end)
end

reloadRemote.OnServerEvent:Connect(doReload)
Players.PlayerRemoving:Connect(function(p) reloadingPlayers[p] = nil end)

for _, base in ipairs(basesFolder:GetChildren()) do
	local rz = base:FindFirstChild("SnowRefillZone")
	local pr = rz and rz:FindFirstChild("SnowReloadPrompt")
	if pr and pr:IsA("ProximityPrompt") then
		pr.Triggered:Connect(doReload)
	end
end
if crystal then
	local pr = crystal:FindFirstChild("SnowReloadPrompt")
	if pr and pr:IsA("ProximityPrompt") then
		pr.Triggered:Connect(doReload)
	end
end
