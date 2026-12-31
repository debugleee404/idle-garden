-- Castle Defense Tower Upgrade & Monetization Shop HUD
-- Follows docs/ROBLOX-UI-BENCHMARK.md: Deep Navy #1C2138, White #FFFFFF, Accent #5B7DB1, Gold #D4A024, zero emoji.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local upgradeRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("UpgradeTower") :: RemoteFunction

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)
local ACCENT = Color3.fromRGB(91, 125, 177)
local GOLD   = Color3.fromRGB(212, 160, 36)
local SOFT   = Color3.fromRGB(238, 244, 252)
local MUTED  = Color3.fromRGB(108, 118, 144)

local TIER_INFO = {
	[0] = { name = "미설치", speed = "공격 없음", range = 0 },
	[1] = { name = "Lv.1 기본 눈 타워", speed = "저속 공격 (2.2초)", range = 75, snow = 100, robux = 29 },
	[2] = { name = "Lv.2 중간 얼음 타워", speed = "중간 속도 (1.2초)", range = 90, snow = 300, robux = 79 },
	[3] = { name = "Lv.3 고급 황금 타워", speed = "고속 연사 (0.55초)", range = 105, snow = 800, robux = 199 },
}

local gui = Instance.new("ScreenGui")
gui.Name = "TowerUpgradeHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 17
gui.Parent = playerGui

local openBtn = Instance.new("TextButton")
openBtn.Name = "TowerShopPill"
openBtn.AnchorPoint = Vector2.new(1, 0)
openBtn.Position = UDim2.new(1, -16, 0, 228)
openBtn.Size = UDim2.new(0, 124, 0, 44)
openBtn.BackgroundColor3 = NAVY
openBtn.BackgroundTransparency = 0.16
openBtn.TextColor3 = WHITE
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 14
openBtn.Text = "타워 상점"
openBtn.AutoButtonColor = false
openBtn.Parent = gui
local obc = Instance.new("UICorner"); obc.CornerRadius = UDim.new(0, 12); obc.Parent = openBtn
local obs = Instance.new("UIStroke"); obs.Color = GOLD; obs.Transparency = 0.35; obs.Thickness = 1.5; obs.Parent = openBtn

local overlay = Instance.new("Frame")
overlay.Name = "TowerShopOverlay"
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = NAVY
overlay.BackgroundTransparency = 0.45
overlay.Visible = false
overlay.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "TowerShopPanel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(540, 456)
panel.BackgroundColor3 = WHITE
panel.Parent = overlay
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 16); pc.Parent = panel

local titleLbl = Instance.new("TextLabel")
titleLbl.Position = UDim2.fromOffset(24, 20)
titleLbl.Size = UDim2.fromOffset(320, 28)
titleLbl.BackgroundTransparency = 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 20
titleLbl.TextColor3 = NAVY
titleLbl.Text = "방어 타워 업그레이드"
titleLbl.Parent = panel

local snowLbl = Instance.new("TextLabel")
snowLbl.Position = UDim2.fromOffset(24, 50)
snowLbl.Size = UDim2.fromOffset(360, 20)
snowLbl.BackgroundTransparency = 1
snowLbl.TextXAlignment = Enum.TextXAlignment.Left
snowLbl.Font = Enum.Font.GothamBold
snowLbl.TextSize = 13
snowLbl.TextColor3 = ACCENT
snowLbl.Text = "보유 눈송이: 0"
snowLbl.Parent = panel

local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -18, 0, 18)
closeBtn.Size = UDim2.fromOffset(44, 44)
closeBtn.BackgroundColor3 = SOFT
closeBtn.TextColor3 = NAVY
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Text = "X"
closeBtn.AutoButtonColor = false
closeBtn.Parent = panel
local cbc = Instance.new("UICorner"); cbc.CornerRadius = UDim.new(0, 12); cbc.Parent = closeBtn

local legend = Instance.new("TextLabel")
legend.Position = UDim2.fromOffset(24, 78)
legend.Size = UDim2.new(1, -48, 0, 30)
legend.BackgroundColor3 = SOFT
legend.Font = Enum.Font.Gotham
legend.TextSize = 12
legend.TextColor3 = NAVY
legend.Text = "Lv.1 기본(저속 2.2초)  |  Lv.2 중간(중속 1.2초)  |  Lv.3 고급(고속 0.55초)"
legend.Parent = panel
local lc = Instance.new("UICorner"); lc.CornerRadius = UDim.new(0, 8); lc.Parent = legend

local slotUI: { [string]: any } = {}
local slotDefs = {
	{ key = "Left",  title = "좌측 성벽 방어 타워", y = 120 },
	{ key = "Right", title = "우측 성벽 방어 타워", y = 264 },
}

for _, def in ipairs(slotDefs) do
	local card = Instance.new("Frame")
	card.Position = UDim2.fromOffset(24, def.y)
	card.Size = UDim2.new(1, -48, 0, 130)
	card.BackgroundColor3 = SOFT
	card.Parent = panel
	local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 12); cc.Parent = card

	local h = Instance.new("TextLabel")
	h.Position = UDim2.fromOffset(16, 12)
	h.Size = UDim2.new(1, -32, 0, 22)
	h.BackgroundTransparency = 1
	h.TextXAlignment = Enum.TextXAlignment.Left
	h.Font = Enum.Font.GothamBold
	h.TextSize = 15
	h.TextColor3 = NAVY
	h.Text = def.title
	h.Parent = card

	local cur = Instance.new("TextLabel")
	cur.Position = UDim2.fromOffset(16, 38)
	cur.Size = UDim2.new(1, -32, 0, 20)
	cur.BackgroundTransparency = 1
	cur.TextXAlignment = Enum.TextXAlignment.Left
	cur.Font = Enum.Font.Gotham
	cur.TextSize = 13
	cur.TextColor3 = MUTED
	cur.Text = "현재: 확인 중..."
	cur.Parent = card

	local snowBtn = Instance.new("TextButton")
	snowBtn.Position = UDim2.fromOffset(16, 72)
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
	robuxBtn.Position = UDim2.new(0.5, 6, 0, 72)
	robuxBtn.Size = UDim2.new(0.5, -22, 0, 44)
	robuxBtn.BackgroundColor3 = GOLD
	robuxBtn.TextColor3 = WHITE
	robuxBtn.Font = Enum.Font.GothamBold
	robuxBtn.TextSize = 13
	robuxBtn.Text = "R$ 즉시 강화"
	robuxBtn.AutoButtonColor = false
	robuxBtn.Parent = card
	local rbc = Instance.new("UICorner"); rbc.CornerRadius = UDim.new(0, 10); rbc.Parent = robuxBtn

	slotUI[def.key] = { cur = cur, snowBtn = snowBtn, robuxBtn = robuxBtn }
end

local msgLbl = Instance.new("TextLabel")
msgLbl.Position = UDim2.new(0, 24, 1, -44)
msgLbl.Size = UDim2.new(1, -48, 0, 28)
msgLbl.BackgroundTransparency = 1
msgLbl.Font = Enum.Font.GothamBold
msgLbl.TextSize = 13
msgLbl.TextColor3 = NAVY
msgLbl.Text = "전쟁 시 성벽 위 타워가 접근하는 적군을 자동으로 공격합니다."
msgLbl.Parent = panel

local function applyState(res: any)
	if type(res) ~= "table" then return end
	if res.snowflakes ~= nil then
		snowLbl.Text = string.format("보유 눈송이: %d", tonumber(res.snowflakes) or 0)
	end
	if res.message then
		msgLbl.Text = tostring(res.message)
	end
	if type(res.slots) ~= "table" then return end

	for _, key in ipairs({ "Left", "Right" }) do
		local tier = tonumber(res.slots[key]) or 0
		local ui = slotUI[key]
		local curInfo = TIER_INFO[tier]
		ui.cur.Text = string.format("현재: %s · %s (사거리 %d)", curInfo.name, curInfo.speed, curInfo.range)
		if tier >= 3 then
			ui.snowBtn.Text = "최고 단계 완료"
			ui.snowBtn.BackgroundColor3 = MUTED
			ui.robuxBtn.Text = "MAX"
			ui.robuxBtn.BackgroundColor3 = MUTED
		else
			local nxt = TIER_INFO[tier + 1]
			ui.snowBtn.Text = string.format("Lv.%d 강화 (%d 눈송이)", tier + 1, nxt.snow)
			ui.snowBtn.BackgroundColor3 = ACCENT
			ui.robuxBtn.Text = string.format("즉시 강화 (%d R$)", nxt.robux)
			ui.robuxBtn.BackgroundColor3 = GOLD
		end
	end
end

local function refresh()
	local ok, res = pcall(function()
		return upgradeRemote:InvokeServer("GetState")
	end)
	if ok then applyState(res) end
end

for _, key in ipairs({ "Left", "Right" }) do
	slotUI[key].snowBtn.MouseButton1Click:Connect(function()
		local ok, res = pcall(function()
			return upgradeRemote:InvokeServer("UpgradeSnow", key)
		end)
		if ok then applyState(res) end
	end)
	slotUI[key].robuxBtn.MouseButton1Click:Connect(function()
		local ok, res = pcall(function()
			return upgradeRemote:InvokeServer("UpgradeRobux", key)
		end)
		if ok then applyState(res) end
	end)
end

openBtn.MouseButton1Click:Connect(function()
	overlay.Visible = not overlay.Visible
	if overlay.Visible then refresh() end
end)

closeBtn.MouseButton1Click:Connect(function()
	overlay.Visible = false
end)
