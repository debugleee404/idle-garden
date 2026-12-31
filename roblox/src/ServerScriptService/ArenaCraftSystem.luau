-- ServerScriptService.ArenaCraftSystem
-- Stage B: Arena Auto (1) + Manual (1) Snow Duck Crafting & Castle Completion Tracker
-- Manual station requires player action (Hold E or Click) -> snow fills -> press stamps -> duck arcs onto castle shelf.
-- Auto station steadily builds ducks on a timer.
-- Updates PlacedCount & CompletionPct (0..100%) attributes on each Base_<Faction> for the Top HUD bar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local SnowCharacterFactory = require(ReplicatedStorage:WaitForChild("SnowDuckModules"):WaitForChild("SnowCharacterFactory"))

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")

local TOTAL_SLOTS = 24
local AUTO_CRAFT_SECONDS = 18

local busyStations: { [Model]: boolean } = {}

local function tweenStep(duration: number, fn: (number) -> ())
	local elapsed = 0
	while elapsed < duration do
		local dt = RunService.Heartbeat:Wait()
		elapsed += dt
		fn(math.clamp(elapsed / duration, 0, 1))
	end
	fn(1)
end

local function updateCompletion(base: Model)
	local placed = base:FindFirstChild("PlacedDucks")
	local count = if placed then #placed:GetChildren() else 0
	local pct = math.clamp(math.floor((count / TOTAL_SLOTS) * 100 + 0.5), 0, 100)
	base:SetAttribute("PlacedCount", count)
	base:SetAttribute("TotalSlots", TOTAL_SLOTS)
	base:SetAttribute("CompletionPct", pct)
end

local function findNextEmptySlot(base: Model): BasePart?
	local slots = base:FindFirstChild("Slots")
	if not slots then return nil end
	for row = 1, 4 do
		for col = 1, 6 do
			local slot = slots:FindFirstChild(string.format("Slot_R%d_C%d", row, col))
			if slot and slot:IsA("BasePart") and not slot:GetAttribute("Occupied") then
				return slot
			end
		end
	end
	return nil
end

local function runCraftSequence(base: Model, station: Model, player: Player?): boolean
	if busyStations[station] then return false end

	local fId = tostring(base:GetAttribute("FactionId") or "Duck")
	local moldBase = station:FindFirstChild("MoldBase")
	local snowFill = station:FindFirstChild("SnowFill")
	local pressHead = station:FindFirstChild("PressHead")
	local tableTop = station:FindFirstChild("TableTop")
	if not (moldBase and snowFill and pressHead and tableTop) then return false end

	if player then
		local playerFaction = tostring(player:GetAttribute("FactionId") or "")
		if playerFaction ~= "" and playerFaction ~= fId then return false end
		if player.Character and player.Character.PrimaryPart then
			local dist = (player.Character.PrimaryPart.Position - moldBase.Position).Magnitude
			if dist > 40 then return false end
		end
	end

	local nextSlot = findNextEmptySlot(base)
	local statusLabel = tableTop:FindFirstChild("StatusGui") and tableTop.StatusGui:FindFirstChild("StatusLabel")
	if not nextSlot then
		if statusLabel then statusLabel.Text = "성벽 완성! (100%)" end
		return false
	end

	busyStations[station] = true
	local prompt = moldBase:FindFirstChild("ManualCraftPrompt")
	if prompt and prompt:IsA("ProximityPrompt") then prompt.Enabled = false end

	local burst = moldBase:FindFirstChild("BurstAttachment") and moldBase.BurstAttachment:FindFirstChild("SnowBurst")
	local stationCF = tableTop.CFrame * CFrame.new(0, -2.4, 0)

	if statusLabel then statusLabel.Text = "눈 채우는 중..." end
	snowFill.Transparency = 0
	tweenStep(0.45, function(a)
		local s = a * a * (3 - 2 * a)
		snowFill.Size = Vector3.new(2.5 * s + 0.1, 1.5 * s + 0.1, 2.5 * s + 0.1)
		snowFill.CFrame = stationCF * CFrame.new(0, 3.1 + 0.45 * s, 0)
	end)
	if burst and burst:IsA("ParticleEmitter") then burst:Emit(14) end

	if statusLabel then statusLabel.Text = "프레스 찍는 중..." end
	local homeY = pressHead:GetAttribute("HomeOffsetY") or 6.7
	local stampY = pressHead:GetAttribute("StampOffsetY") or 3.85
	local rot = CFrame.Angles(0, 0, math.rad(90))
	tweenStep(0.22, function(a)
		local y = homeY + (stampY - homeY) * (a * a)
		pressHead.CFrame = stationCF * CFrame.new(0, y, 0) * rot
	end)
	if burst and burst:IsA("ParticleEmitter") then burst:Emit(28) end
	task.wait(0.12)
	tweenStep(0.30, function(a)
		local e = 1 - (1 - a) * (1 - a)
		local y = stampY + (homeY - stampY) * e
		pressHead.CFrame = stationCF * CFrame.new(0, y, 0) * rot
	end)

	snowFill.Transparency = 1
	snowFill.Size = Vector3.new(0.1, 0.1, 0.1)

	local slot = findNextEmptySlot(base)
	local placed = base:FindFirstChild("PlacedDucks")
	if slot and placed then
		slot:SetAttribute("Occupied", true)
		local row = slot:GetAttribute("Row")
		local col = slot:GetAttribute("Col")

		local startCF = CFrame.new(moldBase.Position + Vector3.new(0, 0.5, 0))
		local targetCF = slot.CFrame * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, math.pi, 0)

		local duck = SnowCharacterFactory.Create(fId, fId, startCF)
		duck.Name = string.format("Duck_R%d_C%d", row, col)
		duck:SetAttribute("Row", row)
		duck:SetAttribute("Col", col)
		duck:SetAttribute("FactionId", fId)
		duck.Parent = placed

		local offsetY = duck:GetAttribute("BodyCenterOffsetY") or 1.45
		local startPos = startCF.Position + Vector3.new(0, offsetY, 0)
		local endPos = targetCF.Position + Vector3.new(0, offsetY, 0)
		local targetRot = targetCF - targetCF.Position

		if statusLabel then statusLabel.Text = "성벽에 쌓는 중!" end
		tweenStep(0.75, function(a)
			local pos = startPos:Lerp(endPos, a) + Vector3.new(0, math.sin(a * math.pi) * 9.0, 0)
			duck:PivotTo(CFrame.new(pos) * targetRot * CFrame.Angles(0, a * math.pi * 2, 0))
		end)
		duck:PivotTo(CFrame.new(endPos) * targetRot)

		updateCompletion(base)
	end

	if statusLabel then
		local pct = base:GetAttribute("CompletionPct") or 0
		if station:GetAttribute("IsManual") then
			statusLabel.Text = string.format("수동 틀 · 완성도 %d%%", pct)
		else
			statusLabel.Text = string.format("자동 틀 · 대기 중 (%d%%)", pct)
		end
	end

	if prompt and prompt:IsA("ProximityPrompt") then prompt.Enabled = true end
	busyStations[station] = false
	return true
end

for _, base in ipairs(basesFolder:GetChildren()) do
	if not base:IsA("Model") then continue end
	updateCompletion(base)

	local placed = base:FindFirstChild("PlacedDucks")
	if placed then
		placed.ChildAdded:Connect(function() updateCompletion(base) end)
		placed.ChildRemoved:Connect(function()
			updateCompletion(base)
			local man = base:FindFirstChild("ManualCraftStation")
			local tt = man and man:FindFirstChild("TableTop")
			local lbl = tt and tt:FindFirstChild("StatusGui") and tt.StatusGui:FindFirstChild("StatusLabel")
			if lbl and not busyStations[man] then
				lbl.Text = "수동 틀 · 눌러서 찍기"
			end
		end)
	end

	local manual = base:FindFirstChild("ManualCraftStation")
	if manual and manual:IsA("Model") then
		local moldBase = manual:FindFirstChild("MoldBase")
		local prompt = moldBase and moldBase:FindFirstChild("ManualCraftPrompt")
		local click = moldBase and moldBase:FindFirstChild("ManualCraftClick")
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.Triggered:Connect(function(player) runCraftSequence(base, manual, player) end)
		end
		if click and click:IsA("ClickDetector") then
			click.MouseClick:Connect(function(player) runCraftSequence(base, manual, player) end)
		end
	end

	local auto = base:FindFirstChild("AutoCraftStation")
	if auto and auto:IsA("Model") then
		task.spawn(function()
			local tableTop = auto:FindFirstChild("TableTop")
			local statusLabel = tableTop and tableTop:FindFirstChild("StatusGui") and tableTop.StatusGui:FindFirstChild("StatusLabel")
			while true do
				if not findNextEmptySlot(base) then
					if statusLabel and not busyStations[auto] then
						statusLabel.Text = "자동 틀 · 성벽 가득 참 (대기)"
					end
					task.wait(1)
					continue
				end
				local abortedFull = false
				for remain = AUTO_CRAFT_SECONDS, 1, -1 do
					if not findNextEmptySlot(base) then
						abortedFull = true
						break
					end
					if statusLabel and not busyStations[auto] then
						statusLabel.Text = string.format("자동 틀 · %d초 후 완성", remain)
					end
					task.wait(1)
				end
				if not abortedFull and findNextEmptySlot(base) then
					runCraftSequence(base, auto, nil)
				end
			end
		end)
	end
end

local testManual = Instance.new("BindableFunction")
testManual.Name = "TriggerManualCraft"
testManual.OnInvoke = function(factionId: string)
	local base = basesFolder:FindFirstChild("Base_" .. (factionId or "Duck"))
	local manual = base and base:FindFirstChild("ManualCraftStation")
	if base and manual then
		return runCraftSequence(base, manual, nil)
	end
	return false
end
testManual.Parent = script
