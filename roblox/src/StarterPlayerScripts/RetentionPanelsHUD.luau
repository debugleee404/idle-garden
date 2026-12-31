-- StarterPlayerScripts.RetentionPanelsHUD
-- Daily Quests (3), Collection (7 Molds), and Photo Mode (Hide HUD + Day/Night Lighting Toggle)
-- Strictly follows docs/UI-GUIDELINE.md: White (#FFFFFF), Deep Navy (#1C2138), Accent (#5B7DB1), zero emoji.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)
local ACCENT = Color3.fromRGB(91, 125, 177)
local SOFT   = Color3.fromRGB(238, 244, 252)

local MOLDS = {
	{ id = "Duck",     name = "오리 틀" },
	{ id = "Rabbit",   name = "토끼 틀" },
	{ id = "Bear",     name = "곰 틀" },
	{ id = "Cat",      name = "고양이 틀" },
	{ id = "Penguin",  name = "펭귄 틀" },
	{ id = "Snowman",  name = "눈사람 틀" },
	{ id = "GoldDuck", name = "황금 오리" },
}

local gui = Instance.new("ScreenGui")
gui.Name = "RetentionPanelsHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 15
gui.Parent = playerGui

local pillStack = Instance.new("Frame")
pillStack.Name = "UtilityPills"
pillStack.Position = UDim2.new(0, 24, 0, 96)
pillStack.Size = UDim2.new(0, 124, 0, 180)
pillStack.BackgroundTransparency = 1
pillStack.Parent = gui

local function makePill(text: string, y: number): TextButton
	local b = Instance.new("TextButton")
	b.Position = UDim2.new(0, 0, 0, y)
	b.Size = UDim2.new(1, 0, 0, 38)
	b.BackgroundColor3 = WHITE
	b.BackgroundTransparency = 0.08
	b.TextColor3 = NAVY
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.Text = text
	b.AutoButtonColor = false
	b.Parent = pillStack
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = b
	local s = Instance.new("UIStroke"); s.Color = NAVY; s.Transparency = 0.85; s.Thickness = 1; s.Parent = b
	return b
end

local questPill = makePill("퀘스트 0/3", 0)
local colPill   = makePill("도감 1/7", 48)
local photoPill = makePill("사진 모드", 96)
local nightPill = makePill("밤 모드", 144)

local exitPhotoBtn = Instance.new("TextButton")
exitPhotoBtn.Name = "ExitPhotoBtn"
exitPhotoBtn.AnchorPoint = Vector2.new(0, 1)
exitPhotoBtn.Position = UDim2.new(0, 24, 1, -24)
exitPhotoBtn.Size = UDim2.new(0, 132, 0, 42)
exitPhotoBtn.BackgroundColor3 = WHITE
exitPhotoBtn.BackgroundTransparency = 0.25
exitPhotoBtn.TextColor3 = NAVY
exitPhotoBtn.Font = Enum.Font.GothamBold
exitPhotoBtn.TextSize = 14
exitPhotoBtn.Text = "사진 모드 종료"
exitPhotoBtn.Visible = false
exitPhotoBtn.Parent = gui
local epc = Instance.new("UICorner"); epc.CornerRadius = UDim.new(0, 12); epc.Parent = exitPhotoBtn

local modalOverlay = Instance.new("Frame")
modalOverlay.Size = UDim2.new(1, 0, 1, 0)
modalOverlay.BackgroundColor3 = NAVY
modalOverlay.BackgroundTransparency = 0.5
modalOverlay.BorderSizePixel = 0
modalOverlay.Visible = false
modalOverlay.ZIndex = 30
modalOverlay.Parent = gui

local modalBox = Instance.new("Frame")
modalBox.AnchorPoint = Vector2.new(0.5, 0.5)
modalBox.Position = UDim2.new(0.5, 0, 0.5, 0)
modalBox.Size = UDim2.new(0, 432, 0, 320)
modalBox.BackgroundColor3 = WHITE
modalBox.BorderSizePixel = 0
modalBox.ZIndex = 31
modalBox.Parent = modalOverlay
local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 24); mc.Parent = modalBox

local modalTitle = Instance.new("TextLabel")
modalTitle.Position = UDim2.new(0, 24, 0, 24)
modalTitle.Size = UDim2.new(1, -96, 0, 28)
modalTitle.BackgroundTransparency = 1
modalTitle.TextColor3 = NAVY
modalTitle.Font = Enum.Font.GothamBold
modalTitle.TextSize = 20
modalTitle.TextXAlignment = Enum.TextXAlignment.Left
modalTitle.ZIndex = 32
modalTitle.Parent = modalBox

local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -24, 0, 20)
closeBtn.Size = UDim2.new(0, 64, 0, 34)
closeBtn.BackgroundColor3 = SOFT
closeBtn.TextColor3 = NAVY
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Text = "닫기"
closeBtn.ZIndex = 32
closeBtn.Parent = modalBox
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 10); cc.Parent = closeBtn
closeBtn.MouseButton1Click:Connect(function() modalOverlay.Visible = false end)

local modalBody = Instance.new("Frame")
modalBody.Position = UDim2.new(0, 24, 0, 68)
modalBody.Size = UDim2.new(1, -48, 1, -92)
modalBody.BackgroundTransparency = 1
modalBody.ZIndex = 32
modalBody.Parent = modalBox

local function renderQuests()
	modalBody:ClearAllChildren()
	modalTitle.Text = "일일 퀘스트 (눈송이 " .. tostring(player:GetAttribute("Snowflakes") or 50) .. ")"
	local items = {
		{ title = "눈오리 제작 1마리",  done = (player:GetAttribute("QuestCraft") or 0) >= 1, reward = "+30 눈송이" },
		{ title = "물 뿌리기 강화 1회", done = (player:GetAttribute("QuestIce") or 0) >= 1,   reward = "+30 눈송이" },
		{ title = "눈싸움 적중 1회",    done = (player:GetAttribute("QuestHit") or 0) >= 1,   reward = "+40 눈송이" },
	}
	for i, q in ipairs(items) do
		local row = Instance.new("Frame")
		row.Position = UDim2.new(0, 0, 0, (i - 1) * 68)
		row.Size = UDim2.new(1, 0, 0, 56)
		row.BackgroundColor3 = if q.done then SOFT else WHITE
		row.ZIndex = 33
		row.Parent = modalBody
		local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 14); rc.Parent = row
		local rs = Instance.new("UIStroke"); rs.Color = if q.done then ACCENT else NAVY; rs.Transparency = if q.done then 0.2 else 0.86; rs.Parent = row

		local t = Instance.new("TextLabel")
		t.Position = UDim2.new(0, 16, 0, 0)
		t.Size = UDim2.new(0.65, 0, 1, 0)
		t.BackgroundTransparency = 1
		t.TextColor3 = NAVY
		t.Font = Enum.Font.GothamBold
		t.TextSize = 15
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Text = q.title
		t.ZIndex = 34
		t.Parent = row

		local badge = Instance.new("TextLabel")
		badge.AnchorPoint = Vector2.new(1, 0.5)
		badge.Position = UDim2.new(1, -16, 0.5, 0)
		badge.Size = UDim2.new(0, 96, 0, 28)
		badge.BackgroundColor3 = if q.done then ACCENT else SOFT
		badge.TextColor3 = if q.done then WHITE else NAVY
		badge.Font = Enum.Font.GothamBold
		badge.TextSize = 13
		badge.Text = if q.done then "완료" else q.reward
		badge.ZIndex = 34
		badge.Parent = row
		local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = badge
	end
end

local function renderCollection()
	modalBody:ClearAllChildren()
	local unlocked = 0
	for _, m in ipairs(MOLDS) do
		if (player:GetAttribute("Col_" .. m.id) or 0) > 0 then unlocked += 1 end
	end
	modalTitle.Text = string.format("수집 도감 (%d / %d)", unlocked, #MOLDS)

	for i, m in ipairs(MOLDS) do
		local cnt = player:GetAttribute("Col_" .. m.id) or 0
		local col = (i - 1) % 3
		local row = math.floor((i - 1) / 3)
		local cell = Instance.new("Frame")
		cell.Position = UDim2.new(0, col * 132, 0, row * 74)
		cell.Size = UDim2.new(0, 120, 0, 62)
		cell.BackgroundColor3 = if cnt > 0 then SOFT else WHITE
		cell.ZIndex = 33
		cell.Parent = modalBody
		local cc2 = Instance.new("UICorner"); cc2.CornerRadius = UDim.new(0, 12); cc2.Parent = cell
		local cs = Instance.new("UIStroke"); cs.Color = if cnt > 0 then ACCENT else NAVY; cs.Transparency = if cnt > 0 then 0.25 else 0.88; cs.Parent = cell

		local nameL = Instance.new("TextLabel")
		nameL.Position = UDim2.new(0, 8, 0, 8)
		nameL.Size = UDim2.new(1, -16, 0, 22)
		nameL.BackgroundTransparency = 1
		nameL.TextColor3 = NAVY
		nameL.Font = Enum.Font.GothamBold
		nameL.TextSize = 14
		nameL.Text = m.name
		nameL.ZIndex = 34
		nameL.Parent = cell

		local cntL = Instance.new("TextLabel")
		cntL.Position = UDim2.new(0, 8, 0, 32)
		cntL.Size = UDim2.new(1, -16, 0, 20)
		cntL.BackgroundTransparency = 1
		cntL.TextColor3 = if cnt > 0 then ACCENT else NAVY
		cntL.Font = Enum.Font.Gotham
		cntL.TextSize = 13
		cntL.Text = if cnt > 0 then string.format("%d마리 수집", cnt) else "미발견"
		cntL.ZIndex = 34
		cntL.Parent = cell
	end
end

local function refreshPills()
	local done = player:GetAttribute("QuestsDone") or 0
	questPill.Text = string.format("퀘스트 %d/3", done)
	local unlocked = 0
	for _, m in ipairs(MOLDS) do
		if (player:GetAttribute("Col_" .. m.id) or 0) > 0 then unlocked += 1 end
	end
	colPill.Text = string.format("도감 %d/%d", unlocked, #MOLDS)
end

questPill.MouseButton1Click:Connect(function() renderQuests(); modalOverlay.Visible = true end)
colPill.MouseButton1Click:Connect(function() renderCollection(); modalOverlay.Visible = true end)

local function setPhotoMode(on: boolean)
	pillStack.Visible = not on
	modalOverlay.Visible = false
	exitPhotoBtn.Visible = on
	for _, g in ipairs(playerGui:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= gui and (g.Name == "CastleCompletionHUD" or g.Name == "CombatActionHUD" or g.Name == "NationQuizUI") then
			g.Enabled = not on
		end
	end
end
photoPill.MouseButton1Click:Connect(function() setPhotoMode(true) end)
exitPhotoBtn.MouseButton1Click:Connect(function() setPhotoMode(false) end)

local isNight = false
nightPill.MouseButton1Click:Connect(function()
	isNight = not isNight
	if isNight then
		Lighting.ClockTime = 21.5
		Lighting.Brightness = 1.2
		Lighting.Ambient = Color3.fromRGB(68, 92, 138)
		nightPill.Text = "낮 모드"
		nightPill.BackgroundColor3 = ACCENT
		nightPill.TextColor3 = WHITE
	else
		Lighting.ClockTime = 10.5
		Lighting.Brightness = 1.95
		Lighting.Ambient = Color3.fromRGB(155, 178, 206)
		nightPill.Text = "밤 모드"
		nightPill.BackgroundColor3 = WHITE
		nightPill.TextColor3 = NAVY
	end
end)

player.AttributeChanged:Connect(refreshPills)
refreshPills()
