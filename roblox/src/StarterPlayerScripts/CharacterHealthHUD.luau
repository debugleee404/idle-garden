-- Character HP Bar HUD (Deep Navy #1C2138 capsule, Green/Gold/Coral fill, Heal Rate badge, Freeze KO notice)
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

local barFrame = Instance.new("Frame")
barFrame.Name = "HPBarContainer"
barFrame.AnchorPoint = Vector2.new(0.5, 1)
barFrame.Position = UDim2.new(0.5, 0, 1, -138)
barFrame.Size = UDim2.fromOffset(264, 34)
barFrame.BackgroundColor3 = NAVY
barFrame.BackgroundTransparency = 0.14
barFrame.Parent = gui
local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = barFrame
local bs = Instance.new("UIStroke"); bs.Color = WHITE; bs.Transparency = 0.72; bs.Thickness = 1.4; bs.Parent = barFrame

local track = Instance.new("Frame")
track.Position = UDim2.fromOffset(6, 6)
track.Size = UDim2.new(1, -12, 1, -12)
track.BackgroundColor3 = Color3.fromRGB(46, 54, 84)
track.Parent = barFrame
local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track

local fill = Instance.new("Frame")
fill.Name = "HPFill"
fill.Size = UDim2.fromScale(1, 1)
fill.BackgroundColor3 = GREEN
fill.Parent = track
local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill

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
hpLbl.Parent = barFrame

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
frozenBanner.Text = "FROZEN! Respawning at Castle (3s)"
frozenBanner.Visible = false
frozenBanner.Parent = gui
local fbc = Instance.new("UICorner"); fbc.CornerRadius = UDim.new(0, 14); fbc.Parent = frozenBanner

local function syncHP()
	local hp = math.floor((tonumber(player:GetAttribute("HP")) or 100) + 0.5)
	local maxHP = math.max(1, tonumber(player:GetAttribute("MaxHP")) or 100)
	local healRate = tonumber(player:GetAttribute("HealRate")) or 0
	local isFrozen = player:GetAttribute("IsFrozenKO") == true

	local ratio = math.clamp(hp / maxHP, 0, 1)
	TweenService:Create(fill, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(ratio, 1),
	}):Play()

	fill.BackgroundColor3 = if ratio >= 0.7 then GREEN elseif ratio >= 0.3 then GOLD else CORAL

	if isFrozen then
		hpLbl.Text = "FROZEN · 0 / " .. tostring(maxHP)
	elseif healRate > 0 then
		hpLbl.Text = string.format("HP %d / %d  (+%d/s)", hp, maxHP, healRate)
	else
		hpLbl.Text = string.format("HP %d / %d", hp, maxHP)
	end
	frozenBanner.Visible = isFrozen
end

player:GetAttributeChangedSignal("HP"):Connect(syncHP)
player:GetAttributeChangedSignal("MaxHP"):Connect(syncHP)
player:GetAttributeChangedSignal("HealRate"):Connect(syncHP)
player:GetAttributeChangedSignal("IsFrozenKO"):Connect(syncHP)
syncHP()
