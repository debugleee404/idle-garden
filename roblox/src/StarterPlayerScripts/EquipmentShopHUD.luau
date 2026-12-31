-- Snow Backpack (10 -> 30) & Golden Weapons (GoldenGatling / GoldenSniper) Shop HUD + 1/2/3 Hotkeys
-- Follows docs/ROBLOX-UI-BENCHMARK.md: Deep Navy #1C2138, White #FFFFFF, Accent #5B7DB1, Gold #D4A024, zero emoji.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local shopRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("EquipmentShop") :: RemoteFunction

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)
local ACCENT = Color3.fromRGB(91, 125, 177)
local GOLD   = Color3.fromRGB(212, 160, 36)
local SOFT   = Color3.fromRGB(238, 244, 252)
local MUTED  = Color3.fromRGB(108, 118, 144)

local BAG_TIERS = {
	[1] = { name = "Lv.1 기본 눈 주머니", cap = 10 },
	[2] = { name = "Lv.2 큰 눈 주머니",   cap = 15, snow = 150,  robux = 0 },
	[3] = { name = "Lv.3 대용량 눈 배낭", cap = 20, snow = 350,  robux = 0 },
	[4] = { name = "Lv.4 서리 팩",       cap = 25, snow = 650,  robux = 79 },
	[5] = { name = "Lv.5 황금 눈 배낭",   cap = 30, snow = 1100, robux = 149 },
}

local WEAPON_DEFS = {
	{ id = "Snowball",      key = "1", name = "기본 눈덩이",     desc = "연사 0.25초 · 사거리 120 · 기본 무기", snow = 0,   robux = 0 },
	{ id = "GoldenGatling", key = "2", name = "황금 눈 기관총",   desc = "0.10초 초고속 황금 연사 · 근중거리 제압", snow = 600, robux = 149 },
	{ id = "GoldenSniper",  key = "3", name = "황금 서리 저격총", desc = "장거리 155 직선 저격 · 얼음 2단 파괴",   snow = 900, robux = 199 },
}

local gui = Instance.new("ScreenGui")
gui.Name = "EquipmentShopHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 18
gui.Parent = playerGui

local openBtn = Instance.new("TextButton")
openBtn.Name = "EquipShopPill"
openBtn.AnchorPoint = Vector2.new(1, 0)
openBtn.Position = UDim2.new(1, -16, 0, 280)
openBtn.Size = UDim2.new(0, 124, 0, 44)
openBtn.BackgroundColor3 = NAVY
openBtn.BackgroundTransparency = 0.16
openBtn.TextColor3 = WHITE
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 14
openBtn.Text = "배낭 · 무기"
openBtn.AutoButtonColor = false
openBtn.Parent = gui
local obc = Instance.new("UICorner"); obc.CornerRadius = UDim.new(0, 12); obc.Parent = openBtn
local obs = Instance.new("UIStroke"); obs.Color = GOLD; obs.Transparency = 0.3; obs.Thickness = 1.5; obs.Parent = openBtn

local weaponBadge = Instance.new("TextLabel")
weaponBadge.Name = "WeaponBadge"
weaponBadge.AnchorPoint = Vector2.new(1, 0)
weaponBadge.Position = UDim2.new(1, -16, 0, 330)
weaponBadge.Size = UDim2.new(0, 124, 0, 26)
weaponBadge.BackgroundColor3 = NAVY
weaponBadge.BackgroundTransparency = 0.28
weaponBadge.Font = Enum.Font.GothamBold
weaponBadge.TextSize = 11
weaponBadge.TextColor3 = Color3.fromRGB(255, 224, 128)
weaponBadge.Text = "무기: 기본 눈덩이"
weaponBadge.Parent = gui
local wbc = Instance.new("UICorner"); wbc.CornerRadius = UDim.new(0, 8); wbc.Parent = weaponBadge

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = NAVY
overlay.BackgroundTransparency = 0.45
overlay.Visible = false
overlay.Parent = gui

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(560, 520)
panel.BackgroundColor3 = WHITE
panel.Parent = overlay
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 16); pc.Parent = panel

local titleLbl = Instance.new("TextLabel")
titleLbl.Position = UDim2.fromOffset(24, 18)
titleLbl.Size = UDim2.fromOffset(340, 28)
titleLbl.BackgroundTransparency = 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 20
titleLbl.TextColor3 = NAVY
titleLbl.Text = "눈 배낭 · 황금 무기 상점"
titleLbl.Parent = panel

local snowLbl = Instance.new("TextLabel")
snowLbl.Position = UDim2.fromOffset(24, 46)
snowLbl.Size = UDim2.fromOffset(340, 20)
snowLbl.BackgroundTransparency = 1
snowLbl.TextXAlignment = Enum.TextXAlignment.Left
snowLbl.Font = Enum.Font.GothamBold
snowLbl.TextSize = 13
snowLbl.TextColor3 = ACCENT
snowLbl.Text = "보유 눈송이: 0"
snowLbl.Parent = panel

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

local bagCard = Instance.new("Frame")
bagCard.Position = UDim2.fromOffset(24, 76)
bagCard.Size = UDim2.new(1, -48, 0, 114)
bagCard.BackgroundColor3 = SOFT
bagCard.Parent = panel
local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 12); bc.Parent = bagCard

local bagTitle = Instance.new("TextLabel")
bagTitle.Position = UDim2.fromOffset(16, 10)
bagTitle.Size = UDim2.new(1, -32, 0, 22)
bagTitle.BackgroundTransparency = 1
bagTitle.TextXAlignment = Enum.TextXAlignment.Left
bagTitle.Font = Enum.Font.GothamBold
bagTitle.TextSize = 15
bagTitle.TextColor3 = NAVY
bagTitle.Text = "눈 배낭 확장 (10발 -> 30발)"
bagTitle.Parent = bagCard

local bagCur = Instance.new("TextLabel")
bagCur.Position = UDim2.fromOffset(16, 34)
bagCur.Size = UDim2.new(1, -32, 0, 18)
bagCur.BackgroundTransparency = 1
bagCur.TextXAlignment = Enum.TextXAlignment.Left
bagCur.Font = Enum.Font.Gotham
bagCur.TextSize = 12
bagCur.TextColor3 = MUTED
bagCur.Text = "현재: Lv.1 기본 눈 주머니 (10발)"
bagCur.Parent = bagCard

local bagSnowBtn = Instance.new("TextButton")
bagSnowBtn.Position = UDim2.fromOffset(16, 60)
bagSnowBtn.Size = UDim2.new(0.5, -22, 0, 42)
bagSnowBtn.BackgroundColor3 = ACCENT
bagSnowBtn.TextColor3 = WHITE
bagSnowBtn.Font = Enum.Font.GothamBold
bagSnowBtn.TextSize = 13
bagSnowBtn.Text = "눈송이 강화"
bagSnowBtn.AutoButtonColor = false
bagSnowBtn.Parent = bagCard
local bsbc = Instance.new("UICorner"); bsbc.CornerRadius = UDim.new(0, 10); bsbc.Parent = bagSnowBtn

local bagRobuxBtn = Instance.new("TextButton")
bagRobuxBtn.Position = UDim2.new(0.5, 6, 0, 60)
bagRobuxBtn.Size = UDim2.new(0.5, -22, 0, 42)
bagRobuxBtn.BackgroundColor3 = GOLD
bagRobuxBtn.TextColor3 = WHITE
bagRobuxBtn.Font = Enum.Font.GothamBold
bagRobuxBtn.TextSize = 13
bagRobuxBtn.Text = "Lv.4부터 Robux 지원"
bagRobuxBtn.AutoButtonColor = false
bagRobuxBtn.Parent = bagCard
local brbc = Instance.new("UICorner"); brbc.CornerRadius = UDim.new(0, 10); brbc.Parent = bagRobuxBtn

local weaponRows: { [string]: any } = {}
for idx, w in ipairs(WEAPON_DEFS) do
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(24, 202 + (idx - 1) * 90)
	row.Size = UDim2.new(1, -48, 0, 82)
	row.BackgroundColor3 = SOFT
	row.Parent = panel
	local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 12); rc.Parent = row

	local wName = Instance.new("TextLabel")
	wName.Position = UDim2.fromOffset(16, 10)
	wName.Size = UDim2.new(0.55, 0, 0, 22)
	wName.BackgroundTransparency = 1
	wName.TextXAlignment = Enum.TextXAlignment.Left
	wName.Font = Enum.Font.GothamBold
	wName.TextSize = 14
	wName.TextColor3 = NAVY
	wName.Text = string.format("[%s] %s", w.key, w.name)
	wName.Parent = row

	local wDesc = Instance.new("TextLabel")
	wDesc.Position = UDim2.fromOffset(16, 36)
	wDesc.Size = UDim2.new(0.58, 0, 0, 34)
	wDesc.BackgroundTransparency = 1
	wDesc.TextXAlignment = Enum.TextXAlignment.Left
	wDesc.TextWrapped = true
	wDesc.Font = Enum.Font.Gotham
	wDesc.TextSize = 11
	wDesc.TextColor3 = MUTED
	wDesc.Text = w.desc
	wDesc.Parent = row

	local btnA = Instance.new("TextButton")
	btnA.AnchorPoint = Vector2.new(1, 0.5)
	btnA.Position = UDim2.new(1, -114, 0.5, 0)
	btnA.Size = UDim2.fromOffset(96, 42)
	btnA.BackgroundColor3 = ACCENT
	btnA.TextColor3 = WHITE
	btnA.Font = Enum.Font.GothamBold
	btnA.TextSize = 12
	btnA.Text = "장착"
	btnA.AutoButtonColor = false
	btnA.Parent = row
	local bac = Instance.new("UICorner"); bac.CornerRadius = UDim.new(0, 10); bac.Parent = btnA

	local btnB = Instance.new("TextButton")
	btnB.AnchorPoint = Vector2.new(1, 0.5)
	btnB.Position = UDim2.new(1, -12, 0.5, 0)
	btnB.Size = UDim2.fromOffset(94, 42)
	btnB.BackgroundColor3 = GOLD
	btnB.TextColor3 = WHITE
	btnB.Font = Enum.Font.GothamBold
	btnB.TextSize = 12
	btnB.Text = "R$ 해금"
	btnB.AutoButtonColor = false
	btnB.Parent = row
	local bbc = Instance.new("UICorner"); bbc.CornerRadius = UDim.new(0, 10); bbc.Parent = btnB

	weaponRows[w.id] = { def = w, btnA = btnA, btnB = btnB }
end

local msgLbl = Instance.new("TextLabel")
msgLbl.Position = UDim2.new(0, 24, 1, -40)
msgLbl.Size = UDim2.new(1, -48, 0, 24)
msgLbl.BackgroundTransparency = 1
msgLbl.Font = Enum.Font.GothamBold
msgLbl.TextSize = 12
msgLbl.TextColor3 = NAVY
msgLbl.Text = "단축키: 1(눈덩이) · 2(황금 기관총) · 3(황금 저격총)"
msgLbl.Parent = panel

local weaponNameMap = {
	Snowball = "기본 눈덩이",
	GoldenGatling = "황금 기관총",
	GoldenSniper = "황금 저격총",
}

local function applyState(res: any)
	if type(res) ~= "table" then return end
	if res.snowflakes ~= nil then
		snowLbl.Text = string.format("보유 눈송이: %d", tonumber(res.snowflakes) or 0)
	end
	if res.message then
		msgLbl.Text = tostring(res.message)
	end
	if res.equipped then
		weaponBadge.Text = "무기: " .. (weaponNameMap[res.equipped] or res.equipped)
	end

	local lv = tonumber(res.bagLv) or 1
	local curBag = BAG_TIERS[lv]
	bagCur.Text = string.format("현재: %s (최대 %d발)", curBag.name, curBag.cap)
	if lv >= 5 then
		bagSnowBtn.Text = "최대 용량 (30발)"
		bagSnowBtn.BackgroundColor3 = MUTED
		bagRobuxBtn.Text = "MAX"
		bagRobuxBtn.BackgroundColor3 = MUTED
	else
		local nxt = BAG_TIERS[lv + 1]
		bagSnowBtn.Text = string.format("Lv.%d (%d발) · %d 눈송이", lv + 1, nxt.cap, nxt.snow)
		bagSnowBtn.BackgroundColor3 = ACCENT
		if nxt.robux > 0 then
			bagRobuxBtn.Text = string.format("즉시 확장 (%d R$)", nxt.robux)
			bagRobuxBtn.BackgroundColor3 = GOLD
		else
			bagRobuxBtn.Text = "무료 구간 (눈송이 전용)"
			bagRobuxBtn.BackgroundColor3 = MUTED
		end
	end

	local unlocked = res.unlocked or { Snowball = true }
	for _, w in ipairs(WEAPON_DEFS) do
		local r = weaponRows[w.id]
		local isUnlocked = unlocked[w.id] == true
		local isEq = (res.equipped == w.id)
		if isEq then
			r.btnA.Text = "장착 중"
			r.btnA.BackgroundColor3 = NAVY
			r.btnB.Visible = false
		elseif isUnlocked then
			r.btnA.Text = "장착하기"
			r.btnA.BackgroundColor3 = ACCENT
			r.btnB.Visible = false
		else
			r.btnA.Text = string.format("%d 눈송이", w.snow)
			r.btnA.BackgroundColor3 = ACCENT
			r.btnB.Visible = true
			r.btnB.Text = string.format("%d R$", w.robux)
			r.btnB.BackgroundColor3 = GOLD
		end
	end
end

local function callShop(action: string, param: string?)
	local ok, res = pcall(function()
		return shopRemote:InvokeServer(action, param)
	end)
	if ok then applyState(res) end
end

bagSnowBtn.MouseButton1Click:Connect(function() callShop("UpgradeBagSnow") end)
bagRobuxBtn.MouseButton1Click:Connect(function() callShop("UpgradeBagRobux") end)

for _, w in ipairs(WEAPON_DEFS) do
	local r = weaponRows[w.id]
	r.btnA.MouseButton1Click:Connect(function()
		if r.btnA.Text == "장착하기" then
			callShop("EquipWeapon", w.id)
		elseif r.btnA.Text ~= "장착 중" then
			callShop("UnlockWeaponSnow", w.id)
		end
	end)
	r.btnB.MouseButton1Click:Connect(function()
		callShop("UnlockWeaponRobux", w.id)
	end)
end

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.One then
		callShop("EquipWeapon", "Snowball")
	elseif input.KeyCode == Enum.KeyCode.Two then
		callShop("EquipWeapon", "GoldenGatling")
	elseif input.KeyCode == Enum.KeyCode.Three then
		callShop("EquipWeapon", "GoldenSniper")
	end
end)

openBtn.MouseButton1Click:Connect(function()
	overlay.Visible = not overlay.Visible
	if overlay.Visible then callShop("GetState") end
end)
closeBtn.MouseButton1Click:Connect(function()
	overlay.Visible = false
end)
