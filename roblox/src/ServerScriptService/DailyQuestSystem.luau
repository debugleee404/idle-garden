-- Week 2 Retention System: 3 Daily Quests (claimable) + 7-Day Non-Resetting Attendance + Offline Popout + Onboarding Bonus
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local retRemote = remotes:WaitForChild("RetentionAction") :: RemoteFunction
local juiceRemote = remotes:FindFirstChild("JuiceFeedback")

local QUEST_DEFS = {
	{ id = "Craft3",  title = "눈오리 3마리 제작",     goal = 3, reward = 120 },
	{ id = "Ice3",    title = "얼음 강화 3회",        goal = 3, reward = 120 },
	{ id = "Battle1", title = "눈싸움 전투 1회 참여",  goal = 1, reward = 150 },
}

local ATTENDANCE_REWARDS = { 100, 120, 150, 180, 220, 260, 400 }

local function getKstDateStr(): string
	local dt = os.date("!*t", os.time() + 9 * 3600)
	return string.format("%04d-%02d-%02d", dt.year, dt.month, dt.day)
end

local playerState: { [Player]: any } = {}

local function ensureState(player: Player)
	if not playerState[player] then
		playerState[player] = {
			quests = { Craft3 = 0, Ice3 = 0, Battle1 = 0 },
			claimed = { Craft3 = false, Ice3 = false, Battle1 = false },
			attendanceDay = 1,
			lastCheckInDate = "",
			checkedInToday = false,
			offlinePending = 2,
			onboardingDone = false,
			unlockedMolds = { Duck = true, Rabbit = false, Bear = false, Cat = false, Penguin = false, Snowman = false, GoldDuck = false },
		}
	end
	if player:GetAttribute("Snowflakes") == nil then
		player:SetAttribute("Snowflakes", 450)
	end
	return playerState[player]
end

local function syncAttributes(player: Player)
	local st = ensureState(player)
	local doneCount = 0
	for _, q in ipairs(QUEST_DEFS) do
		if (st.quests[q.id] or 0) >= q.goal then doneCount += 1 end
	end
	player:SetAttribute("DailyQuestDone", doneCount)
	local moldCount = 0
	for _, owned in pairs(st.unlockedMolds) do
		if owned then moldCount += 1 end
	end
	player:SetAttribute("MoldCount", moldCount)
end

Players.PlayerAdded:Connect(function(player)
	ensureState(player)
	syncAttributes(player)
end)
Players.PlayerRemoving:Connect(function(p) playerState[p] = nil end)
for _, p in ipairs(Players:GetPlayers()) do
	ensureState(p)
	syncAttributes(p)
end

local recEvent = script:FindFirstChild("RecordAction") or Instance.new("BindableEvent")
recEvent.Name = "RecordAction"
recEvent.Parent = script

recEvent.Event:Connect(function(player: Player, actionType: string, extra: any)
	if not (player and player:IsA("Player")) then return end
	local st = ensureState(player)
	if actionType == "Craft" then
		st.quests.Craft3 = math.min(3, (st.quests.Craft3 or 0) + 1)
		if type(extra) == "string" and st.unlockedMolds[extra] ~= nil then
			st.unlockedMolds[extra] = true
		end
	elseif actionType == "Ice" then
		st.quests.Ice3 = math.min(3, (st.quests.Ice3 or 0) + 1)
	elseif actionType == "Hit" or actionType == "Battle" then
		st.quests.Battle1 = math.min(1, (st.quests.Battle1 or 0) + 1)
	end
	syncAttributes(player)
end)

local function buildSnapshot(player: Player, msg: string?)
	local st = ensureState(player)
	local today = getKstDateStr()
	st.checkedInToday = (st.lastCheckInDate == today)
	local qList = {}
	for _, q in ipairs(QUEST_DEFS) do
		table.insert(qList, {
			id = q.id,
			title = q.title,
			progress = st.quests[q.id] or 0,
			goal = q.goal,
			reward = q.reward,
			claimed = st.claimed[q.id] == true,
		})
	end
	return {
		ok = true,
		message = msg,
		snowflakes = tonumber(player:GetAttribute("Snowflakes")) or 0,
		quests = qList,
		attendance = {
			day = st.attendanceDay,
			checkedInToday = st.checkedInToday,
			rewards = ATTENDANCE_REWARDS,
			graceProtected = true,
		},
		unlockedMolds = table.clone(st.unlockedMolds),
		offlinePending = st.offlinePending,
		onboardingDone = st.onboardingDone,
	}
end

retRemote.OnServerInvoke = function(player: Player, action: string, param: any)
	local st = ensureState(player)

	if action == "GetState" then
		return buildSnapshot(player)
	elseif action == "ClaimQuest" then
		local qId = tostring(param or "")
		for _, q in ipairs(QUEST_DEFS) do
			if q.id == qId then
				if st.claimed[qId] then return buildSnapshot(player, "이미 수령한 퀘스트입니다.") end
				if (st.quests[qId] or 0) < q.goal then return buildSnapshot(player, "아직 퀘스트 목표를 달성하지 않았습니다.") end
				st.claimed[qId] = true
				player:SetAttribute("Snowflakes", (tonumber(player:GetAttribute("Snowflakes")) or 0) + q.reward)
				if juiceRemote and juiceRemote:IsA("RemoteEvent") then juiceRemote:FireClient(player, "CraftPop") end
				return buildSnapshot(player, string.format("%s 보상 +%d 눈송이 수령!", q.title, q.reward))
			end
		end
	elseif action == "ClaimAttendance" then
		local today = getKstDateStr()
		if st.lastCheckInDate == today then return buildSnapshot(player, "오늘 출석 보상을 이미 받았습니다.") end
		local day = st.attendanceDay
		local reward = ATTENDANCE_REWARDS[day] or 100
		st.lastCheckInDate = today
		st.checkedInToday = true
		st.attendanceDay = (day % 7) + 1
		player:SetAttribute("Snowflakes", (tonumber(player:GetAttribute("Snowflakes")) or 0) + reward)
		local extraMsg = ""
		if day == 7 then
			st.unlockedMolds.GoldDuck = true
			extraMsg = " + 황금 오리 틀 해금!"
		end
		syncAttributes(player)
		if juiceRemote and juiceRemote:IsA("RemoteEvent") then juiceRemote:FireClient(player, "CraftPop") end
		return buildSnapshot(player, string.format("%d일차 출석 완료! +%d 눈송이%s", day, reward, extraMsg))
	elseif action == "ClaimOfflinePopout" then
		local cnt = st.offlinePending
		st.offlinePending = 0
		if cnt > 0 then
			player:SetAttribute("Snowflakes", (tonumber(player:GetAttribute("Snowflakes")) or 0) + cnt * 25)
			if juiceRemote and juiceRemote:IsA("RemoteEvent") then juiceRemote:FireClient(player, "CraftPop") end
		end
		return buildSnapshot(player, string.format("오프라인 완성 캐릭터 %d마리 팝아웃 완료!", cnt))
	elseif action == "QuickOnboardingCraft" then
		st.quests.Craft3 = 3
		syncAttributes(player)
		if juiceRemote and juiceRemote:IsA("RemoteEvent") then juiceRemote:FireClient(player, "CraftPop") end
		return buildSnapshot(player, "첫 눈오리 3마리 제작 완료!")
	elseif action == "CompleteOnboarding" then
		if not st.onboardingDone then
			st.onboardingDone = true
			player:SetAttribute("Snowflakes", (tonumber(player:GetAttribute("Snowflakes")) or 0) + 100)
		end
		return buildSnapshot(player, "온보딩 완료! +100 눈송이 보너스 지급")
	end

	return buildSnapshot(player)
end
