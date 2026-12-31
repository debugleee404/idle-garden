-- Win-Based Period Leaderboard System (Daily / Weekly / Monthly / Yearly)
-- Uses OrderedDataStore in published games and falls back gracefully to local preview data in unpublished Studio.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local getLeaderboardRemote = remotes:WaitForChild("GetLeaderboard") :: RemoteFunction

local VALID_PERIODS = {
	Daily = "일간",
	Weekly = "주간",
	Monthly = "월간",
	Yearly = "연간",
}

local CACHE_TTL = 30
local cache: { [string]: { fetchedAt: number, data: any } } = {}
local nameCache: { [number]: string } = {}
local isLocalPreview = false

-- KST (UTC+9) period bucket keys
local function getBucketInfo(period: string): (string, string)
	local kst = os.time() + 9 * 3600
	local dt = os.date("!*t", kst)
	if period == "Daily" then
		return string.format("SnowDuckWins_D_%04d%02d%02d", dt.year, dt.month, dt.day),
			string.format("%04d년 %02d월 %02d일 일간", dt.year, dt.month, dt.day)
	elseif period == "Weekly" then
		local weekStr = os.date("!%W", kst)
		return string.format("SnowDuckWins_W_%04d_%s", dt.year, weekStr),
			string.format("%04d년 %s주차 주간", dt.year, weekStr)
	elseif period == "Monthly" then
		return string.format("SnowDuckWins_M_%04d%02d", dt.year, dt.month),
			string.format("%04d년 %02d월 월간", dt.year, dt.month)
	else
		return string.format("SnowDuckWins_Y_%04d", dt.year),
			string.format("%04d년 연간", dt.year)
	end
end

-- Local fallback leaderboard (used only when DataStore API is unavailable in unpublished Studio)
local localWins: { [string]: { [string]: { userId: number, name: string, wins: number, nation: string } } } = {
	Daily = {
		["sample_1"] = { userId = 1001, name = "SnowAce", wins = 9, nation = "Duck" },
		["sample_2"] = { userId = 1002, name = "FrostBear", wins = 7, nation = "Bear" },
		["sample_3"] = { userId = 1003, name = "LunaCat", wins = 5, nation = "Cat" },
		["sample_4"] = { userId = 1004, name = "IcePengu", wins = 4, nation = "Penguin" },
		["sample_5"] = { userId = 1005, name = "WinterKing", wins = 3, nation = "Duck" },
	},
	Weekly = {
		["sample_1"] = { userId = 1001, name = "SnowAce", wins = 34, nation = "Duck" },
		["sample_2"] = { userId = 1004, name = "IcePengu", wins = 29, nation = "Penguin" },
		["sample_3"] = { userId = 1002, name = "FrostBear", wins = 24, nation = "Bear" },
		["sample_4"] = { userId = 1003, name = "LunaCat", wins = 19, nation = "Cat" },
		["sample_5"] = { userId = 1006, name = "BlizzardPro", wins = 15, nation = "Duck" },
	},
	Monthly = {
		["sample_1"] = { userId = 1004, name = "IcePengu", wins = 118, nation = "Penguin" },
		["sample_2"] = { userId = 1001, name = "SnowAce", wins = 104, nation = "Duck" },
		["sample_3"] = { userId = 1003, name = "LunaCat", wins = 87, nation = "Cat" },
		["sample_4"] = { userId = 1002, name = "FrostBear", wins = 76, nation = "Bear" },
		["sample_5"] = { userId = 1007, name = "GlacierStar", wins = 64, nation = "Penguin" },
	},
	Yearly = {
		["sample_1"] = { userId = 1001, name = "SnowAce", wins = 542, nation = "Duck" },
		["sample_2"] = { userId = 1004, name = "IcePengu", wins = 498, nation = "Penguin" },
		["sample_3"] = { userId = 1002, name = "FrostBear", wins = 431, nation = "Bear" },
		["sample_4"] = { userId = 1003, name = "LunaCat", wins = 389, nation = "Cat" },
		["sample_5"] = { userId = 1008, name = "PolarLegend", wins = 312, nation = "Duck" },
	},
}

local function resolveUsername(userId: number): string
	if nameCache[userId] then return nameCache[userId] end
	local p = Players:GetPlayerByUserId(userId)
	if p then
		nameCache[userId] = p.Name
		return p.Name
	end
	local ok, result = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	if ok and type(result) == "string" then
		nameCache[userId] = result
		return result
	end
	return "Player_" .. tostring(userId)
end

-- Setup leaderstats.Wins for every player
local function ensureLeaderstats(player: Player)
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = player
	end
	local winsVal = ls:FindFirstChild("Wins")
	if not winsVal then
		winsVal = Instance.new("IntValue")
		winsVal.Name = "Wins"
		winsVal.Value = tonumber(player:GetAttribute("Wins")) or 0
		winsVal.Parent = ls
	end
	return winsVal :: IntValue
end

Players.PlayerAdded:Connect(function(player)
	ensureLeaderstats(player)
end)
for _, p in ipairs(Players:GetPlayers()) do
	ensureLeaderstats(p)
end

-- Record +amount wins across all 4 periods (Daily, Weekly, Monthly, Yearly)
local function recordWin(player: Player, amount: number?)
	local delta = math.max(1, math.floor(amount or 1))
	local lsWins = ensureLeaderstats(player)
	lsWins.Value += delta
	player:SetAttribute("Wins", lsWins.Value)

	local uidKey = tostring(player.UserId)
	local nation = tostring(player:GetAttribute("FactionId") or "Duck")

	for period in pairs(VALID_PERIODS) do
		local bucket = localWins[period]
		if not bucket[uidKey] then
			bucket[uidKey] = { userId = player.UserId, name = player.Name, wins = 0, nation = nation }
		end
		bucket[uidKey].wins += delta
		bucket[uidKey].nation = nation

		local storeName = getBucketInfo(period)
		local ok = pcall(function()
			local ods = DataStoreService:GetOrderedDataStore(storeName)
			ods:IncrementAsync(uidKey, delta)
		end)
		if not ok then
			isLocalPreview = true
		end
		cache[period] = nil
	end
end

local recordWinFn = Instance.new("BindableFunction")
recordWinFn.Name = "RecordWin"
recordWinFn.OnInvoke = function(player: Player, amount: number?)
	recordWin(player, amount)
	return true
end
recordWinFn.Parent = script

local function buildLocalLeaderboard(period: string, requester: Player)
	local _, displayLabel = getBucketInfo(period)
	local list = {}
	for _, entry in pairs(localWins[period]) do
		table.insert(list, {
			userId = entry.userId,
			name = entry.name,
			wins = entry.wins,
			nation = entry.nation,
		})
	end
	table.sort(list, function(a, b)
		if a.wins ~= b.wins then return a.wins > b.wins end
		return a.name < b.name
	end)

	local top = {}
	local myRank: number? = nil
	local myWins = 0
	for i, item in ipairs(list) do
		if item.userId == requester.UserId then
			myRank = i
			myWins = item.wins
		end
		if i <= 10 then
			table.insert(top, {
				rank = i,
				userId = item.userId,
				name = item.name,
				wins = item.wins,
				nation = item.nation,
			})
		end
	end

	return {
		period = period,
		periodLabel = VALID_PERIODS[period],
		bucketLabel = displayLabel,
		entries = top,
		myRank = myRank,
		myWins = myWins,
		isLocalPreview = true,
	}
end

local function fetchLeaderboard(period: string, requester: Player)
	if not VALID_PERIODS[period] then
		period = "Daily"
	end

	local storeName, displayLabel = getBucketInfo(period)
	local now = os.clock()
	local cached = cache[period]
	if cached and (now - cached.fetchedAt) < CACHE_TTL and not isLocalPreview then
		local res = table.clone(cached.data)
		res.myRank = nil
		res.myWins = tonumber(requester:GetAttribute("Wins")) or 0
		for _, e in ipairs(res.entries) do
			if e.userId == requester.UserId then
				res.myRank = e.rank
				res.myWins = e.wins
				break
			end
		end
		return res
	end

	local ok, pages = pcall(function()
		local ods = DataStoreService:GetOrderedDataStore(storeName)
		return ods:GetSortedAsync(false, 10)
	end)

	if not ok or not pages then
		isLocalPreview = true
		return buildLocalLeaderboard(period, requester)
	end

	isLocalPreview = false
	local top = {}
	local myRank: number? = nil
	local myWins = 0
	local pageData = pages:GetCurrentPage()
	for idx, row in ipairs(pageData) do
		local uid = tonumber(row.key) or 0
		local wins = tonumber(row.value) or 0
		local livePlayer = Players:GetPlayerByUserId(uid)
		local nation = livePlayer and tostring(livePlayer:GetAttribute("FactionId") or "") or ""
		table.insert(top, {
			rank = idx,
			userId = uid,
			name = resolveUsername(uid),
			wins = wins,
			nation = nation,
		})
		if uid == requester.UserId then
			myRank = idx
			myWins = wins
		end
	end

	if not myRank then
		local okSelf, val = pcall(function()
			local ods = DataStoreService:GetOrderedDataStore(storeName)
			return ods:GetAsync(tostring(requester.UserId))
		end)
		if okSelf and tonumber(val) then
			myWins = tonumber(val) :: number
		end
	end

	local result = {
		period = period,
		periodLabel = VALID_PERIODS[period],
		bucketLabel = displayLabel,
		entries = top,
		myRank = myRank,
		myWins = myWins,
		isLocalPreview = false,
	}
	cache[period] = { fetchedAt = now, data = result }
	return result
end

getLeaderboardRemote.OnServerInvoke = function(player: Player, period: string)
	return fetchLeaderboard(period, player)
end
