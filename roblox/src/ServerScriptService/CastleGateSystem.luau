-- Castle Perimeter & Team-Only Gate Access System
-- Uses PhysicsService CollisionGroups so ONLY the owner & teammates can pass through their nation's TeamGateBarrier.
-- Also prevents enemy intruders from glitching inside another nation's courtyard.

local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local FACTIONS = { "Duck", "Bear", "Cat", "Penguin" }

local function ensureGroup(name: string)
	pcall(function()
		PhysicsService:RegisterCollisionGroup(name)
	end)
end

for _, fId in ipairs(FACTIONS) do
	ensureGroup("Team_" .. fId)
	ensureGroup("Gate_" .. fId)
end

for _, teamF in ipairs(FACTIONS) do
	for _, gateF in ipairs(FACTIONS) do
		local canCollide = (teamF ~= gateF)
		pcall(function()
			PhysicsService:CollisionGroupSetCollidable("Team_" .. teamF, "Gate_" .. gateF, canCollide)
		end)
	end
end

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")
for _, base in ipairs(basesFolder:GetChildren()) do
	local interior = base:FindFirstChild("CastleInterior")
	local barrier = interior and interior:FindFirstChild("TeamGateBarrier")
	if barrier and barrier:IsA("BasePart") then
		local fId = tostring(barrier:GetAttribute("FactionId") or "")
		if fId ~= "" then
			barrier.CollisionGroup = "Gate_" .. fId
		end
	end
end

local function applyTeamCollisionGroup(player: Player, char: Model?)
	local targetChar = char or player.Character
	if not targetChar then return end
	local fId = tostring(player:GetAttribute("FactionId") or "Duck")
	local groupName = "Team_" .. fId
	for _, desc in ipairs(targetChar:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.CollisionGroup = groupName
		end
	end
end

local function hookPlayer(player: Player)
	player.CharacterAdded:Connect(function(char)
		applyTeamCollisionGroup(player, char)
		char.DescendantAdded:Connect(function(desc)
			if desc:IsA("BasePart") then
				local fId = tostring(player:GetAttribute("FactionId") or "Duck")
				desc.CollisionGroup = "Team_" .. fId
			end
		end)
	end)

	player:GetAttributeChangedSignal("FactionId"):Connect(function()
		applyTeamCollisionGroup(player, player.Character)
	end)

	if player.Character then
		applyTeamCollisionGroup(player, player.Character)
	end
end

Players.PlayerAdded:Connect(hookPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	hookPlayer(p)
end

-- Intruder safety net: push any enemy player who glitches inside another nation's courtyard right outside its gate
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, player in ipairs(Players:GetPlayers()) do
			local myFaction = tostring(player:GetAttribute("FactionId") or "")
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not (myFaction ~= "" and hrp and hrp:IsA("BasePart")) then continue end

			for _, base in ipairs(basesFolder:GetChildren()) do
				local baseFaction = string.gsub(base.Name, "^Base_", "")
				if baseFaction == myFaction then continue end

				local floor = base:FindFirstChild("BaseFloor")
				if floor and floor:IsA("BasePart") then
					local rel = floor.CFrame:PointToObjectSpace(hrp.Position)
					if math.abs(rel.X) < 35.0 and rel.Z > -20.5 and rel.Z < 30.5 and rel.Y >= -2 and rel.Y < 42 then
						local ejectCF = floor.CFrame * CFrame.new(44, 3.5, -9)
						char:PivotTo(ejectCF)
					end
				end
			end
		end
	end
end)
