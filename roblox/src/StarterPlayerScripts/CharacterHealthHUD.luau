-- Bottom-Center Combat Status HUD: Character HP Bar + Prominent Snow Ammo Counter
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)
local GREEN  = Color3.fromRGB(46, 158, 91)
local GOLD   = Color3.fromRGB(245, 197, 66)
local CORAL  = Color3.fromRGB(224, 90, 71)
local CYAN   = Color3.fromRGB(118, 222, 255)

local gui = Instance.new("ScreenGui")
gui.Name = "CharacterHealthHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 14
gui.Parent = playerGui

local container = Instance.new("Frame")
container.Name = "BottomCombatBar"
container.AnchorPoint = Vector2.new(0.5, 1)
container.Position = UDim2.new(0.5, 0, 1, -138)
container.Size = UDim2.fromOffset(336, 70)
container.BackgroundColor3 = NAVY
container.BackgroundTransparency = 0.14
container.Parent = gui
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 16); cc.Parent = container
local cs = Instance.new("UIStroke"); cs.Color = WHITE; cs.Transparency = 0.72; cs.Thickness = 1.4; cs.Parent = container

local hpTrack = Instance.new("Frame")
hpTrack.Position = UDim2.fromOffset(10, 8)
hpTrack.Size = UDim2.new(1, -20, 0, 24)
hpTrack.BackgroundColor3 = Color3.fromRGB(46, 54, 84)
hpTrack.Parent = container
local htc = Instance.new("UICorner"); htc.CornerRadius = UDim.new(1, 0); htc.Parent = hpTrack

local hpFill = Instance.new("Frame")
hpFill.Name = "HPFill"
hpFill.Size = UDim2.fromScale(1, 1)
hpFill.BackgroundColor3 = GREEN
hpFill.Parent = hpTrack
local hfc = Instance.new("UICorner"); hfc.CornerRadius = UDim.new(1, 0); hfc.Parent = hpFill

local hpLbl = Instance.new("TextLabel")
hpLbl.Size = UDim2.fromScale(1, 1)
hpLbl.BackgroundTransparency = 1
hpLbl.Font = Enum.Font.GothamBold
hpLbl.TextSize = 13
hpLbl.TextColor3 = WHITE
hpLbl.TextStrokeColor3 = NAVY
hpLbl.TextStrokeTransparency = 0.25
hpLbl.Text = "HP 100 / 100"
hpLbl.ZIndex = 3
hpLbl.Parent = hpTrack

local ammoTrack = Instance.new("Frame")
ammoTrack.Position = UDim2.fromOffset(10, 38)
ammoTrack.Size = UDim2.new(1, -20, 0, 24)
ammoTrack.BackgroundColor3 = Color3.fromRGB(40, 48, 76)
ammoTrack.Parent = container
local atc = Instance.new("UICorner"); atc.CornerRadius = UDim.new(1, 0); atc.Parent = ammoTrack

local ammoFill = Instance.new("Frame")
ammoFill.Name = "AmmoFill"
ammoFill.Size = UDim2.fromScale(1, 1)
ammoFill.BackgroundColor3 = CYAN
ammoFill.Parent = ammoTrack
local afc = Instance.new("UICorner"); afc.CornerRadius = UDim.new(1, 0); afc.Parent = ammoFill

local ammoLbl = Instance.new("TextLabel")
ammoLbl.Size = UDim2.fromScale(1, 1)
ammoLbl.BackgroundTransparency = 1
ammoLbl.Font = Enum.Font.GothamBold
ammoLbl.TextSize = 13
ammoLbl.TextColor3 = WHITE
ammoLbl.TextStrokeColor3 = NAVY
ammoLbl.TextStrokeTransparency = 0.2
ammoLbl.Text = "SNOW 10 / 10"
ammoLbl.ZIndex = 3
ammoLbl.Parent = ammoTrack

local frozenBanner = Instance.new("TextLabel")
frozenBanner.Name = "FrozenKOBanner"
frozenBanner.AnchorPoint = Vector2.new(0.5, 0.5)
frozenBanner.Position = UDim2.fromScale(0.5, 0.44)
frozenBanner.Size = UDim2.fromOffset(360, 52)
frozenBanner.BackgroundColor3 = NAVY
frozenBanner.BackgroundTransparency = 0.12
frozenBanner.Font = Enum.Font.GothamBold
frozenBanner.TextSize = 18
frozenBanner.TextColor3 = CYAN
frozenBanner.Text = "FROZEN! Respawning at Home Castle (3s)"
frozenBanner.Visible = false
frozenBanner.Parent = gui
local fbc = Instance.new("UICorner"); fbc.CornerRadius = UDim.new(0, 14); fbc.Parent = frozenBanner

local function syncStats()
	local hp = math.floor((tonumber(player:GetAttribute("HP")) or 100) + 0.5)
	local maxHP = math.max(1, tonumber(player:GetAttribute("MaxHP")) or 100)
	local healRate = tonumber(player:GetAttribute("HealRate")) or 0
	local isFrozen = player:GetAttribute("IsFrozenKO") == true

	local hpRatio = math.clamp(hp / maxHP, 0, 1)
	TweenService:Create(hpFill, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(hpRatio, 1),
	}):Play()
	hpFill.BackgroundColor3 = if hpRatio >= 0.7 then GREEN elseif hpRatio >= 0.3 then GOLD else CORAL

	if isFrozen then
		hpLbl.Text = "FROZEN · 0 / " .. tostring(maxHP)
	elseif healRate > 0 then
		hpLbl.Text = string.format("HP %d / %d  (HOME +%d/s)", hp, maxHP, healRate)
	else
		hpLbl.Text = string.format("HP %d / %d", hp, maxHP)
	end
	frozenBanner.Visible = isFrozen

	local ammo = math.floor(tonumber(player:GetAttribute("SnowAmmo")) or 0)
	local maxAmmo = math.max(1, math.floor(tonumber(player:GetAttribute("MaxSnowAmmo")) or 10))
	local ammoRatio = math.clamp(ammo / maxAmmo, 0, 1)
	TweenService:Create(ammoFill, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(ammoRatio, 1),
	}):Play()

	if ammo <= 0 then
		ammoFill.BackgroundColor3 = CORAL
		ammoLbl.Text = string.format("SNOW 0 / %d  [R] RELOAD!", maxAmmo)
	elseif ammo <= 2 then
		ammoFill.BackgroundColor3 = GOLD
		ammoLbl.Text = string.format("SNOW %d / %d  [R] RELOAD", ammo, maxAmmo)
	else
		ammoFill.BackgroundColor3 = CYAN
		ammoLbl.Text = string.format("SNOW %d / %d", ammo, maxAmmo)
	end
end

for _, attr in ipairs({ "HP", "MaxHP", "HealRate", "IsFrozenKO", "SnowAmmo", "MaxSnowAmmo" }) do
	player:GetAttributeChangedSignal(attr):Connect(syncStats)
end
syncStats()
