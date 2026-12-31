-- ServerScriptService.PlayerDataManager
-- Stage 5: Safe DataStore Persistence (Nation, Molds, Castle Layout, Score, LastSeenAt)
-- CRITICAL RULE: If loading fails, NEVER initialize to 0 and NEVER overwrite saved data!
-- Instead, block writes for that session and notify the client to rejoin safely.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SnowCharacterFactory = require(ReplicatedStorage:WaitForChild("SnowDuckModules"):WaitForChild("SnowCharacterFactory"))
local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local loadFailedRemote = remotes:WaitForChild("DataLoadFailed")

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")

local STORE_NAME = "SnowDuckPlayerData_v1"
local AUTO_SAVE_INTERVAL = 90

local storeOk, playerStore = pcall(function()
	return DataStoreService:GetDataStore(STORE_NAME)
end)

local loadedOk: { [number]: boolean } = {}
local playerProfiles: { [number]: any } = {}

local function defaultProfile(nationId: string)
	return {
		nation = nationId,
		molds = { Duck = true },
		castle = {},
		score = 0,
		lastSeenAt = os.time(),
	}
end

local function snapshotPlayerData(player: Player): any?
	local profile = playerProfiles[player.UserId]
	if not profile then return nil end

	local fId = tostring(player:GetAttribute("FactionId") or profile.nation or "Duck")
	profile.nation = fId
	profile.lastSeenAt = os.time()

	local base = basesFolder:FindFirstChild("Base_" .. fId)
	if base then
		profile.score = base:GetAttribute("Score") or profile.score or 0
		local placed = base:FindFirstChild("PlacedDucks")
		if placed then
			local list = {}
			for _, duck in ipairs(placed:GetChildren()) do
				if duck:IsA("Model") then
					table.insert(list, {
						row = duck:GetAttribute("Row") or 1,
						col = duck:GetAttribute("Col") or 1,
						mold = tostring(duck:GetAttribute("MoldId") or fId),
						ice = duck:GetAttribute("IceLevel") or 0,
						icedAt = duck:GetAttribute("IcedAt") or 0,
					})
				end
			end
			profile.castle = list
		end
	end
	return profile
end

local function applyProfile(player: Player, profile: any)
	local fId = tostring(profile.nation or "Duck")
	player:SetAttribute("FactionId", fId)
	player:SetAttribute("SavedScore", profile.score or 0)
	player:SetAttribute("DataLoaded", true)
	player:SetAttribute("DataLoadFailed", false)

	local base = basesFolder:FindFirstChild("Base_" .. fId)
	if not base then return end
	base:SetAttribute("Score", profile.score or 0)

	if typeof(profile.castle) == "table" and #profile.castle > 0 then
		local slots = base:FindFirstChild("Slots")
		local placed = base:FindFirstChild("PlacedDucks")
		if slots and placed then
			placed:ClearAllChildren()
			for _, pad in ipairs(slots:GetChildren()) do
				if pad:IsA("BasePart") then pad:SetAttribute("Occupied", false) end
			end
			for _, entry in ipairs(profile.castle) do
				local slot = slots:FindFirstChild(string.format("Slot_R%d_C%d", entry.row, entry.col))
				if slot and slot:IsA("BasePart") then
					slot:SetAttribute("Occupied", true)
					local duckCF = slot.CFrame * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, math.pi, 0)
					local duck = SnowCharacterFactory.Create(entry.mold or fId, fId, duckCF)
					duck.Name = string.format("Duck_R%d_C%d", entry.row, entry.col)
					duck:SetAttribute("Row", entry.row)
					duck:SetAttribute("Col", entry.col)
					duck:SetAttribute("FactionId", fId)
					duck:SetAttribute("IceLevel", entry.ice or 0)
					duck:SetAttribute("IcedAt", entry.icedAt or 0)
					duck.Parent = placed
				end
			end
		end
	end
end

local function loadWithRetry(key: string): (boolean, any)
	if not (storeOk and playerStore) then
		return false, "DataStore unavailable"
	end
	for attempt = 1, 2 do
		local ok, result = pcall(function()
			return playerStore:GetAsync(key)
		end)
		if ok then
			return true, result
		end
		if attempt < 2 then task.wait(0.5) end
	end
	return false, "GetAsync failed after retries"
end

local function savePlayer(player: Player): boolean
	if not loadedOk[player.UserId] then
		return false
	end
	if not (storeOk and playerStore) then
		return false
	end
	local payload = snapshotPlayerData(player)
	if not payload then return false end

	local key = "player_" .. tostring(player.UserId)
	local ok, err = pcall(function()
		playerStore:SetAsync(key, payload)
	end)
	if not ok then
		warn("[PlayerDataManager] Save failed for " .. player.Name .. ": " .. tostring(err))
	end
	return ok
end

local function handleLoadFailure(player: Player, reason: string)
	loadedOk[player.UserId] = false
	playerProfiles[player.UserId] = nil
	player:SetAttribute("DataLoaded", false)
	player:SetAttribute("DataLoadFailed", true)
	warn("[PlayerDataManager] Load failed for " .. player.Name .. " (" .. reason .. ") -> Blocking 0-reset & notifying client.")
	loadFailedRemote:FireClient(player, "저장 데이터를 불러오지 못했습니다. 기록 보호를 위해 잠시 후 다시 접속해 주세요.")
end

Players.PlayerAdded:Connect(function(player)
	local key = "player_" .. tostring(player.UserId)
	local ok, data = loadWithRetry(key)
	if not ok then
		handleLoadFailure(player, tostring(data))
		return
	end

	loadedOk[player.UserId] = true
	local assignedNation = tostring(player:GetAttribute("FactionId") or "Duck")
	local profile = if typeof(data) == "table" then data else defaultProfile(assignedNation)
	playerProfiles[player.UserId] = profile
	applyProfile(player, profile)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayer(player)
	loadedOk[player.UserId] = nil
	playerProfiles[player.UserId] = nil
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		savePlayer(player)
	end
end)

task.spawn(function()
	while true do
		task.wait(AUTO_SAVE_INTERVAL)
		for _, player in ipairs(Players:GetPlayers()) do
			savePlayer(player)
		end
	end
end)

local testCycle = Instance.new("BindableFunction")
testCycle.Name = "TestSerializeRestore"
testCycle.OnInvoke = function(player: Player)
	loadedOk[player.UserId] = true
	playerProfiles[player.UserId] = defaultProfile("Duck")
	local snap = snapshotPlayerData(player)
	applyProfile(player, snap)
	return string.format("Nation=%s Ducks=%d Score=%d", tostring(snap.nation), #snap.castle, snap.score)
end
testCycle.Parent = script

local testFail = Instance.new("BindableFunction")
testFail.Name = "TestLoadFailureGuard"
testFail.OnInvoke = function(player: Player)
	handleLoadFailure(player, "SimulatedOutage")
	local savedAfterFail = savePlayer(player)
	return string.format("LoadFailedAttr=%s | SaveBlocked=%s",
		tostring(player:GetAttribute("DataLoadFailed")),
		tostring(not savedAfterFail)
	)
end
testFail.Parent = script
