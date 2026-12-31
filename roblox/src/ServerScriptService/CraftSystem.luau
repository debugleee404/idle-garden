-- ServerScriptService.CraftSystem
-- Stage 2: Server-authoritative Snow Duck Crafting System
-- Features: mold fill -> press stamp -> 10m server timer (first craft 2s tutorial) -> pop-out & auto-stack onto empty castle slot
-- Also supports offline accumulation (capped at 12h) using os.time().

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local SnowCharacterFactory = require(ReplicatedStorage:WaitForChild("SnowDuckModules"):WaitForChild("SnowCharacterFactory"))

local worldFolder = Workspace:WaitForChild("SnowDuckWorld")
local castle = worldFolder:WaitForChild("SnowDuckCastle")
local slotsFolder = castle:WaitForChild("Slots")
local station = worldFolder:WaitForChild("CraftStation")

local moldBase = station:WaitForChild("MoldBase")
local snowFill = station:WaitForChild("SnowFill")
local pressHead = station:WaitForChild("PressHead")
local tableTop = station:WaitForChild("TableTop")
local statusLabel = tableTop:WaitForChild("StatusGui"):WaitForChild("StatusLabel")
local snowBurst = moldBase:WaitForChild("BurstAttachment"):WaitForChild("SnowBurst")
local prompt = moldBase:WaitForChild("CraftPrompt")
local clickDetector = moldBase:WaitForChild("CraftClick")

local ducksFolder = castle:FindFirstChild("PlacedDucks")
if not ducksFolder then
	ducksFolder = Instance.new("Folder")
	ducksFolder.Name = "PlacedDucks"
	ducksFolder.Parent = castle
end

local BASIC_CRAFT_SECONDS = station:GetAttribute("CraftSeconds") or 600 -- 10 minutes
local OFFLINE_CAP_SECONDS = station:GetAttribute("OfflineCapSeconds") or 43200 -- 12 hours
local TUTORIAL_FIRST_SECONDS = 2

local isCrafting = false
local craftEndsAt = 0
local completedCrafts = 0
local activeMoldId = "Duck"
local activeNationId = "Duck"

local function formatTime(sec: number): string
	local s = math.max(0, math.ceil(sec))
	local m = math.floor(s / 60)
	local r = s % 60
	return string.format("%02d:%02d", m, r)
end

local function findNextEmptySlot(): BasePart?
	for row = 1, 4 do
		for col = 1, 6 do
			local slot = slotsFolder:FindFirstChild(string.format("Slot_R%d_C%d", row, col))
			if slot and slot:IsA("BasePart") and not slot:GetAttribute("Occupied") then
				return slot
			end
		end
	end
	return nil
end

local function tweenNumber(duration: number, onStep: (number) -> ())
	local elapsed = 0
	while elapsed < duration do
		local dt = RunService.Heartbeat:Wait()
		elapsed += dt
		onStep(math.clamp(elapsed / duration, 0, 1))
	end
	onStep(1)
end

local function placeDuckOnSlot(slot: BasePart, moldId: string, nationId: string, animateArc: boolean): Model
	slot:SetAttribute("Occupied", true)
	local row = slot:GetAttribute("Row")
	local col = slot:GetAttribute("Col")

	local targetCF = CFrame.new(slot.Position + Vector3.new(0, 0.08, 0))
	local startCF = CFrame.new(moldBase.Position + Vector3.new(0, 0.5, 0))

	local duck = SnowCharacterFactory.Create(moldId, nationId, if animateArc then startCF else targetCF)
	duck:SetAttribute("Row", row)
	duck:SetAttribute("Col", col)
	duck.Name = string.format("Duck_R%d_C%d", row, col)
	duck.Parent = ducksFolder

	if animateArc then
		snowBurst:Emit(32)
		local offsetY = duck:GetAttribute("BodyCenterOffsetY") or 1.5
		local startPos = startCF.Position + Vector3.new(0, offsetY, 0)
		local endPos = targetCF.Position + Vector3.new(0, offsetY, 0)
		tweenNumber(0.85, function(alpha)
			local pos = startPos:Lerp(endPos, alpha)
			pos += Vector3.new(0, math.sin(alpha * math.pi) * 9.5, 0)
			local rot = CFrame.Angles(0, alpha * math.pi * 2, 0)
			duck:PivotTo(CFrame.new(pos) * rot)
		end)
		duck:PivotTo(CFrame.new(endPos))
	end

	return duck
end

local function applyOfflineCrafts(offlineSeconds: number, moldId: string?, nationId: string?): number
	local capped = math.clamp(offlineSeconds, 0, OFFLINE_CAP_SECONDS)
	local count = math.floor(capped / BASIC_CRAFT_SECONDS)
	local placed = 0
	for _ = 1, count do
		local slot = findNextEmptySlot()
		if not slot then break end
		placeDuckOnSlot(slot, moldId or activeMoldId, nationId or activeNationId, false)
		completedCrafts += 1
		placed += 1
	end
	if placed > 0 then
		statusLabel.Text = string.format("오프라인 %d마리 자동 배치!", placed)
	end
	return placed
end

local function startCraft(player: Player?)
	if isCrafting then return end
	if player and player.Character and player.Character.PrimaryPart then
		local dist = (player.Character.PrimaryPart.Position - moldBase.Position).Magnitude
		if dist > 40 then return end
	end

	local nextSlot = findNextEmptySlot()
	if not nextSlot then
		statusLabel.Text = "성 선반이 가득 찼어요 (24/24)"
		return
	end

	isCrafting = true
	prompt.Enabled = false

	statusLabel.Text = "눈 채우는 중..."
	snowFill.Transparency = 0
	local fillOrigin = moldBase.Position + Vector3.new(0, 0.35, 0)
	tweenNumber(0.65, function(a)
		local s = a * a * (3 - 2 * a)
		snowFill.Size = Vector3.new(2.5 * s + 0.1, 1.6 * s + 0.1, 2.5 * s + 0.1)
		snowFill.Position = fillOrigin + Vector3.new(0, 0.45 * s, 0)
	end)
	snowBurst:Emit(16)

	statusLabel.Text = "틀로 꾹 찍는 중..."
	local homeY = pressHead:GetAttribute("HomeY") or 7.6
	local stampY = 4.35
	local px, pz = pressHead.Position.X, pressHead.Position.Z
	local baseRot = CFrame.Angles(0, 0, math.rad(90))

	tweenNumber(0.28, function(a)
		local y = homeY + (stampY - homeY) * (a * a)
		pressHead.CFrame = CFrame.new(px, y, pz) * baseRot
	end)
	snowBurst:Emit(28)
	task.wait(0.18)
	tweenNumber(0.38, function(a)
		local easeOut = 1 - (1 - a) * (1 - a)
		local y = stampY + (homeY - stampY) * easeOut
		pressHead.CFrame = CFrame.new(px, y, pz) * baseRot
	end)

	local duration = if completedCrafts == 0 then TUTORIAL_FIRST_SECONDS else BASIC_CRAFT_SECONDS
	craftEndsAt = os.time() + duration
	station:SetAttribute("CraftStartedAt", os.time())
	station:SetAttribute("CraftEndsAt", craftEndsAt)

	while os.time() < craftEndsAt do
		local remaining = craftEndsAt - os.time()
		statusLabel.Text = "굳는 중 " .. formatTime(remaining)
		task.wait(0.25)
	end

	snowFill.Transparency = 1
	snowFill.Size = Vector3.new(0.1, 0.1, 0.1)
	local targetSlot = findNextEmptySlot()
	if targetSlot then
		statusLabel.Text = "완성! 성으로 이동 중"
		placeDuckOnSlot(targetSlot, activeMoldId, activeNationId, true)
		completedCrafts += 1
		station:SetAttribute("CompletedCrafts", completedCrafts)
		statusLabel.Text = string.format("배치 완료 (%d/24) · 다시 찍기", #ducksFolder:GetChildren())
	end

	isCrafting = false
	prompt.Enabled = true
end

prompt.Triggered:Connect(startCraft)
clickDetector.MouseClick:Connect(startCraft)

local testTrigger = Instance.new("BindableFunction")
testTrigger.Name = "TriggerCraft"
testTrigger.OnInvoke = function()
	task.spawn(startCraft, nil)
	return true
end
testTrigger.Parent = script

local testOffline = Instance.new("BindableFunction")
testOffline.Name = "SimulateOffline"
testOffline.OnInvoke = function(seconds: number)
	return applyOfflineCrafts(seconds, activeMoldId, activeNationId)
end
testOffline.Parent = script

Players.PlayerAdded:Connect(function(player)
	local lastSeen = player:GetAttribute("LastSeenAt")
	if typeof(lastSeen) == "number" and lastSeen > 0 then
		applyOfflineCrafts(os.time() - lastSeen, activeMoldId, activeNationId)
	end
end)
