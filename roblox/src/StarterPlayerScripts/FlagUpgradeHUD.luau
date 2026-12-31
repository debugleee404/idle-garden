-- Order 8: Castle Flag Upgrade & Emblem Selector HUD
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local flagRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("FlagUpgrade") :: RemoteFunction

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)
local ACCENT = Color3.fromRGB(91, 125, 177)
local GOLD   = Color3.fromRGB(212, 160, 36)
local SOFT   = Color3.fromRGB(238, 244, 252)
local MUTED  = Color3.fromRGB(74, 85, 115)

local TIERS = {
	[1] = { name = "Lv.1 나라 깃발",         snow = 0,    robux = 0 },
	[2] = { name = "Lv.2 금테두리 깃발",     snow = 180,  robux = 39 },
	[3] = { name = "Lv.3 별 장식 깃발",      snow = 420,  robux = 79 },
	[4] = { name = "Lv.4 빛나는 오로라 깃발", snow = 780,  robux = 129 },
	[5] = { name = "Lv.5 왕관 깃발",         snow = 1200, robux = 199 },
}

local EMBLEM_LIST = {
	{ id = "Nation",    label = "기본 나라" },
	{ id = "Snowflake", label = "눈꽃 문양" },
	{ id = "Shield",    label = "수호 방패" },
	{ id = "StarCrest", label = "북극성" },
	{ id = "Contest1",  label = "콘테스트 우승" },
}

local gui = Instance.new("ScreenGui")
gui.Name = "FlagUpgradeHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 18
gui.Parent = playerGui

local openBtn = Instance.new("TextButton")
openBtn.Name = "FlagUpgradePill"
openBtn.AnchorPoint = Vector2.new(1, 0)
openBtn.Position = UDim2.new(1, -16, 0, 362)
openBtn.Size = UDim2.fromOffset(124, 44)
openBtn.BackgroundColor3 = NAVY
openBtn.BackgroundTransparency = 0.16
openBtn.TextColor3 = WHITE
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 14
openBtn.Text = "깃발 강화"
openBtn.AutoButtonColor = false
openBtn.Parent = gui
local obc = Instance.new("UICorner"); obc.CornerRadius = UDim.new(0, 12); obc.Parent = openBtn
local obs = Instance.new("UIStroke"); obs.Color = GOLD; obs.Transparency = 0.35; obs.Thickness = 1.5; obs.Parent = openBtn

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = NAVY
overlay.BackgroundTransparency = 0.45
overlay.Visible = false
overlay.Parent = gui

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(540, 444)
panel.BackgroundColor3 = WHITE
panel.Parent = overlay
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 16); pc.Parent = panel

local title = Instance.new("TextLabel")
title.Position = UDim2.fromOffset(24, 18)
title.Size = UDim2.fromOffset(320, 28)
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextColor3 = NAVY
title.Text = "성 깃발 업그레이드"
title.Parent = panel

local sub = Instance.new("TextLabel")
sub.Position = UDim2.fromOffset(24, 48)
sub.Size = UDim2.fromOffset(420, 20)
sub.BackgroundTransparency = 1
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Font = Enum.Font.GothamBold
sub.TextSize = 12
sub.TextColor3 = ACCENT
sub.Text = "보유 눈송이: 0 · 누적 승리 리본: 0개 (패배해도 유지)"
sub.Parent = panel

local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -18, 0, 16)
closeBtn.Size = UDim2.fromOffset(44, 44)
closeBtn.BackgroundColor3 = SOFT
closeBtn.TextColor3 = NAVY
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Text = "X"
closeBtn.AutoButtonColor = false
closeBtn.Parent = panel
local cbc = Instance.new("UICorner"); cbc.CornerRadius = UDim.new(0, 12); cbc.Parent = closeBtn

local card = Instance.new("Frame")
card.Position = UDim2.fromOffset(24, 78)
card.Size = UDim2.new(1, -48, 0, 126)
card.BackgroundColor3 = SOFT
card.Parent = panel
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 12); cc.Parent = card

local curLbl = Instance.new("TextLabel")
curLbl.Position = UDim2.fromOffset(16, 12)
curLbl.Size = UDim2.new(1, -32, 0, 24)
curLbl.BackgroundTransparency = 1
curLbl.TextXAlignment = Enum.TextXAlignment.Left
curLbl.Font = Enum.Font.GothamBold
curLbl.TextSize = 16
curLbl.TextColor3 = NAVY
curLbl.Text = "현재: Lv.1 나라 깃발"
curLbl.Parent = card

local tierTrack = Instance.new("TextLabel")
tierTrack.Position = UDim2.fromOffset(16, 38)
tierTrack.Size = UDim2.new(1, -32, 0, 20)
tierTrack.BackgroundTransparency = 1
tierTrack.TextXAlignment = Enum.TextXAlignment.Left
tierTrack.Font = Enum.Font.Gotham
tierTrack.TextSize = 12
tierTrack.TextColor3 = MUTED
tierTrack.Text = "1 나라 -> 2 금테두리 -> 3 별 장식 -> 4 오로라 -> 5 왕관"
tierTrack.Parent = card

local snowBtn = Instance.new("TextButton")
snowBtn.Position = UDim2.fromOffset(16, 68)
snowBtn.Size = UDim2.new(0.5, -22, 0, 44)
snowBtn.BackgroundColor3 = ACCENT
snowBtn.TextColor3 = WHITE
snowBtn.Font = Enum.Font.GothamBold
snowBtn.TextSize = 13
snowBtn.Text = "눈송이 강화"
snowBtn.AutoButtonColor = false
snowBtn.Parent = card
local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 10); sbc.Parent = snowBtn

local robuxBtn = Instance.new("TextButton")
robuxBtn.Position = UDim2.new(0.5, 6, 0, 68)
robuxBtn.Size = UDim2.new(0.5, -22, 0, 44)
robuxBtn.BackgroundColor3 = GOLD
robuxBtn.TextColor3 = WHITE
robuxBtn.Font = Enum.Font.GothamBold
robuxBtn.TextSize = 13
robuxBtn.Text = "시간 단축 (R$)"
robuxBtn.AutoButtonColor = false
robuxBtn.Parent = card
local rbc = Instance.new("UICorner"); rbc.CornerRadius = UDim.new(0, 10); rbc.Parent = robuxBtn

local embTitle = Instance.new("TextLabel")
embTitle.Position = UDim2.fromOffset(24, 218)
embTitle.Size = UDim2.new(1, -48, 0, 22)
embTitle.BackgroundTransparency = 1
embTitle.TextXAlignment = Enum.TextXAlignment.Left
embTitle.Font = Enum.Font.GothamBold
embTitle.TextSize = 14
embTitle.TextColor3 = NAVY
embTitle.Text = "개인 문양 & 디자인 콘테스트 우승 문양 선택"
embTitle.Parent = panel

local embButtons: { [string]: TextButton } = {}
for idx, em in ipairs(EMBLEM_LIST) do
	local col = (idx - 1) % 3
	local row = math.floor((idx - 1) / 3)
	local b = Instance.new("TextButton")
	b.Position = UDim2.fromOffset(24 + col * 168, 248 + row * 54)
	b.Size = UDim2.fromOffset(156, 44)
	b.BackgroundColor3 = SOFT
	b.TextColor3 = NAVY
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Text = em.label
	b.AutoButtonColor = false
	b.Parent = panel
	local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 10); bc.Parent = b
	embButtons[em.id] = b
end

local msgLbl = Instance.new("TextLabel")
msgLbl.Position = UDim2.new(0, 24, 1, -44)
msgLbl.Size = UDim2.new(1, -48, 0, 26)
msgLbl.BackgroundTransparency = 1
msgLbl.Font = Enum.Font.GothamBold
msgLbl.TextSize = 12
msgLbl.TextColor3 = NAVY
msgLbl.Text = "전쟁 승리 시 깃발 아래에 승리 리본이 영구적으로 1개씩 달립니다."
msgLbl.Parent = panel

local function applyState(res: any)
	if type(res) ~= "table" then return end
	sub.Text = string.format("보유 눈송이: %d · 누적 승리 리본: %d개 (패배해도 유지)", tonumber(res.snowflakes) or 0, tonumber(res.ribbons) or 0)
	if res.message then msgLbl.Text = tostring(res.message) end

	local lv = tonumber(res.level) or 1
	curLbl.Text = "현재: " .. TIERS[lv].name
	if lv >= 5 then
		snowBtn.Text = "최고 단계 (왕관 깃발)"
		snowBtn.BackgroundColor3 = MUTED
		robuxBtn.Text = "MAX"
		robuxBtn.BackgroundColor3 = MUTED
	else
		local nxt = TIERS[lv + 1]
		snowBtn.Text = string.format("Lv.%d 강화 (%d 눈송이)", lv + 1, nxt.snow)
		snowBtn.BackgroundColor3 = ACCENT
		robuxBtn.Text = string.format("시간 단축 (%d R$)", nxt.robux)
		robuxBtn.BackgroundColor3 = GOLD
	end

	for id, btn in pairs(embButtons) do
		local active = (res.emblem == id)
		btn.BackgroundColor3 = if active then ACCENT else SOFT
		btn.TextColor3 = if active then WHITE else NAVY
	end
end

local function callFlag(action: string, param: string?)
	local ok, res = pcall(function() return flagRemote:InvokeServer(action, param) end)
	if ok then applyState(res) end
end

snowBtn.MouseButton1Click:Connect(function() callFlag("UpgradeSnow") end)
robuxBtn.MouseButton1Click:Connect(function() callFlag("UpgradeRobux") end)
for _, em in ipairs(EMBLEM_LIST) do
	embButtons[em.id].MouseButton1Click:Connect(function() callFlag("SetEmblem", em.id) end)
end
openBtn.MouseButton1Click:Connect(function()
	overlay.Visible = not overlay.Visible
	if overlay.Visible then callFlag("GetState") end
end)
closeBtn.MouseButton1Click:Connect(function() overlay.Visible = false end)
