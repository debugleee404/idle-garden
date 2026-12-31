-- ServerScriptService.DailyQuestSystem
-- Daily Quests (3) + Collection Tracker (7 Molds)
-- Quests: 1) Craft 1 duck (+30 snowflakes), 2) Spray ice 1x (+30), 3) Snowball hit 1x (+40)

local Players = game:GetService("Players")
local MOLDS = { "Duck", "Rabbit", "Bear", "Cat", "Penguin", "Snowman", "GoldDuck" }

local function initPlayer(p: Player)
	if p:GetAttribute("Snowflakes") == nil then p:SetAttribute("Snowflakes", 50) end
	if p:GetAttribute("QuestCraft") == nil then p:SetAttribute("QuestCraft", 0) end
	if p:GetAttribute("QuestIce") == nil then p:SetAttribute("QuestIce", 0) end
	if p:GetAttribute("QuestHit") == nil then p:SetAttribute("QuestHit", 0) end
	if p:GetAttribute("QuestsDone") == nil then p:SetAttribute("QuestsDone", 0) end

	local fId = tostring(p:GetAttribute("FactionId") or "Duck")
	for _, m in ipairs(MOLDS) do
		local key = "Col_" .. m
		if p:GetAttribute(key) == nil then
			p:SetAttribute(key, if m == fId then 1 else 0)
		end
	end
end

for _, p in ipairs(Players:GetPlayers()) do initPlayer(p) end
Players.PlayerAdded:Connect(initPlayer)

local function recomputeDone(p: Player)
	local done = 0
	if (p:GetAttribute("QuestCraft") or 0) >= 1 then done += 1 end
	if (p:GetAttribute("QuestIce") or 0) >= 1 then done += 1 end
	if (p:GetAttribute("QuestHit") or 0) >= 1 then done += 1 end
	p:SetAttribute("QuestsDone", done)
end

local recordEvent = Instance.new("BindableEvent")
recordEvent.Name = "RecordAction"
recordEvent.Event:Connect(function(player: Player?, actionType: string, extra: string?)
	if not player then return end
	initPlayer(player)

	if actionType == "Craft" then
		local mold = extra or tostring(player:GetAttribute("FactionId") or "Duck")
		local colKey = "Col_" .. mold
		player:SetAttribute(colKey, (player:GetAttribute(colKey) or 0) + 1)
		if (player:GetAttribute("QuestCraft") or 0) < 1 then
			player:SetAttribute("QuestCraft", 1)
			player:SetAttribute("Snowflakes", (player:GetAttribute("Snowflakes") or 0) + 30)
		end
	elseif actionType == "Ice" then
		if (player:GetAttribute("QuestIce") or 0) < 1 then
			player:SetAttribute("QuestIce", 1)
			player:SetAttribute("Snowflakes", (player:GetAttribute("Snowflakes") or 0) + 30)
		end
	elseif actionType == "Hit" then
		if (player:GetAttribute("QuestHit") or 0) < 1 then
			player:SetAttribute("QuestHit", 1)
			player:SetAttribute("Snowflakes", (player:GetAttribute("Snowflakes") or 0) + 40)
		end
	end
	recomputeDone(player)
end)
recordEvent.Parent = script
