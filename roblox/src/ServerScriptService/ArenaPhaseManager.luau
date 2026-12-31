-- ServerScriptService.ArenaPhaseManager
-- Stage A+: 4-Faction Mini Arena Phase Manager with Live Prep(30s) <-> War(90s) Countdown Loop
-- Handles PrivacyWall (ON in Prep, OFF in War) + Home Base Snow Refill

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SnowCharacterFactory = require(ReplicatedStorage:WaitForChild("SnowDuckModules"):WaitForChild("SnowCharacterFactory"))

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")

local FACTION_ORDER = { "Duck", "Bear", "Cat", "Penguin" }
local MAX_SNOW_AMMO = 10
local PREP_SECONDS = 30
local WAR_SECONDS = 120

local stateFolder = ReplicatedStorage:FindFirstChild("ArenaState") or Instance.new("Folder")
stateFolder.Name = "ArenaState"
stateFolder.Parent = ReplicatedStorage

local phaseVal = stateFolder:FindFirstChild("Phase") or Instance.new("StringValue")
phaseVal.Name = "Phase"
phaseVal.Value = "Prep"
phaseVal.Parent = stateFolder

local timeVal = stateFolder:FindFirstChild("TimeLeft") or Instance.new("IntValue")
timeVal.Name = "TimeLeft"
timeVal.Value = PREP_SECONDS
timeVal.Parent = stateFolder

local function seedStarterDucks()
	for _, fId in ipairs(FACTION_ORDER) do
		local base = basesFolder:FindFirstChild("Base_" .. fId)
		if not base then continue end
		local slots = base:FindFirstChild("Slots")
		local placed = base:FindFirstChild("PlacedDucks")
		if not (slots and placed) then continue end

		for col = 2, 4 do
			local slot = slots:FindFirstChild("Slot_R1_C" .. col)
			if slot and slot:IsA("BasePart") and not slot:GetAttribute("Occupied") then
				slot:SetAttribute("Occupied", true)
				local duckCF = slot.CFrame * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, math.pi, 0)
				local duck = SnowCharacterFactory.Create(fId, fId, duckCF)
				duck.Name = string.format("Duck_R1_C%d", col)
				duck:SetAttribute("Row", 1)
				duck:SetAttribute("Col", col)
				duck:SetAttribute("FactionId", fId)
				duck.Parent = placed
			end
		end
	end
end

local function awardWarWinners()
	local bestFaction = nil
	local bestScore = -1
	local nationScoresFolder = ReplicatedStorage:FindFirstChild("NationScores")
	for _, fId in ipairs(FACTION_ORDER) do
		local base = basesFolder:FindFirstChild("Base_" .. fId)
		local placed = base and base:FindFirstChild("PlacedDucks")
		local ducks = placed and #placed:GetChildren() or 0
		local scoreVal = nationScoresFolder and nationScoresFolder:FindFirstChild(fId)
		local combatPts = (scoreVal and scoreVal:IsA("IntValue")) and scoreVal.Value or 0
		local total = ducks * 10 + combatPts
		if total > bestScore then
			bestScore = total
			bestFaction = fId
		end
	end
	if not bestFaction then return end
	local lastWinner = stateFolder:FindFirstChild("LastWinner") or Instance.new("StringValue")
	lastWinner.Name = "LastWinner"
	lastWinner.Value = bestFaction
	lastWinner.Parent = stateFolder

	local lbSys = game:GetService("ServerScriptService"):FindFirstChild("LeaderboardSystem")
	local recFn = lbSys and lbSys:FindFirstChild("RecordWin")
	if recFn and recFn:IsA("BindableFunction") then
		for _, player in ipairs(Players:GetPlayers()) do
			if tostring(player:GetAttribute("FactionId")) == bestFaction then
				pcall(function() recFn:Invoke(player, 1) end)
			end
		end
	end
end

local function setPhase(newPhase: string)
	local prevPhase = phaseVal.Value
	if prevPhase == "War" and newPhase == "Prep" then
		awardWarWinners()
	end
	phaseVal.Value = newPhase
	local isWar = (newPhase == "War")
	timeVal.Value = if isWar then WAR_SECONDS else PREP_SECONDS

	for _, base in ipairs(basesFolder:GetChildren()) do
		local wall = base:FindFirstChild("PrivacyWall")
		if wall and wall:IsA("BasePart") then
			local burst = wall:FindFirstChild("DissolveBurst")
			if isWar then
				if burst and burst:IsA("ParticleEmitter") then
					burst:Emit(45)
				end
				wall.CanCollide = false
				wall.CanQuery = false
				wall.Transparency = 1
			else
				wall.CanCollide = true
				wall.CanQuery = true
				wall.Transparency = 0.08
			end
		end
	end
end

local nextFactionIdx = 1
Players.PlayerAdded:Connect(function(player)
	local fId = FACTION_ORDER[nextFactionIdx]
	nextFactionIdx = (nextFactionIdx % #FACTION_ORDER) + 1
	player:SetAttribute("FactionId", fId)
	player:SetAttribute("SnowAmmo", MAX_SNOW_AMMO)
	player:SetAttribute("MaxSnowAmmo", MAX_SNOW_AMMO)

	player.CharacterAdded:Connect(function(char)
		task.wait(0.1)
		local base = basesFolder:FindFirstChild("Base_" .. fId)
		local sp = base and base:FindFirstChild("Spawn_" .. fId)
		if sp and sp:IsA("BasePart") and char.PrimaryPart then
			char:PivotTo(sp.CFrame + Vector3.new(0, 3.5, 0))
		end
	end)
end)

task.spawn(function()
	while true do
		task.wait(0.4)
		for _, player in ipairs(Players:GetPlayers()) do
			local fId = player:GetAttribute("FactionId")
			local ammo = player:GetAttribute("SnowAmmo") or 0
			local maxAmmo = player:GetAttribute("MaxSnowAmmo") or MAX_SNOW_AMMO
			if ammo >= maxAmmo then continue end

			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not (fId and hrp and hrp:IsA("BasePart")) then continue end

			local base = basesFolder:FindFirstChild("Base_" .. tostring(fId))
			local refillZone = base and base:FindFirstChild("SnowRefillZone")
			if refillZone and refillZone:IsA("BasePart") then
				if (hrp.Position - refillZone.Position).Magnitude <= 10.5 then
					player:SetAttribute("SnowAmmo", math.min(maxAmmo, ammo + 2))
				end
			end
		end
	end
end)

-- Live 1-second match countdown loop (Prep 30s -> War 90s -> Prep 30s...)
task.spawn(function()
	while true do
		task.wait(1)
		if timeVal.Value > 1 then
			timeVal.Value -= 1
		else
			if phaseVal.Value == "Prep" then
				setPhase("War")
			else
				setPhase("Prep")
			end
		end
	end
end)

local setPhaseFn = Instance.new("BindableFunction")
setPhaseFn.Name = "SetPhase"
setPhaseFn.OnInvoke = function(phaseName: string)
	setPhase(phaseName)
	return phaseVal.Value
end
setPhaseFn.Parent = script

local toggleRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("TogglePhase")
toggleRemote.OnServerEvent:Connect(function()
	local nextP = if phaseVal.Value == "Prep" then "War" else "Prep"
	setPhase(nextP)
end)

seedStarterDucks()
setPhase("Prep")

-- Stage 6: Nation Selection Remote (from 3-question personality quiz)
local selectNationRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("SelectNation")
local VALID_NATIONS = { Duck = true, Bear = true, Cat = true, Penguin = true }
selectNationRemote.OnServerEvent:Connect(function(player: Player, nationId: string)
	if not VALID_NATIONS[nationId] then return end
	player:SetAttribute("FactionId", nationId)
	local base = basesFolder:FindFirstChild("Base_" .. nationId)
	local sp = base and base:FindFirstChild("Spawn_" .. nationId)
	if sp and sp:IsA("BasePart") and player.Character and player.Character.PrimaryPart then
		player.Character:PivotTo(sp.CFrame + Vector3.new(0, 3.5, 0))
	end
end)
