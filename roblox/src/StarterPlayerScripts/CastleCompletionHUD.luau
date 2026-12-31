-- StarterPlayerScripts.CastleCompletionHUD
-- Top Status, Live Phase Countdown & Castle Wall Completion Bar HUD
-- Strictly follows docs/UI-GUIDELINE.md: White (#FFFFFF), Deep Navy (#1C2138), Single Accent (#5B7DB1).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)    -- #1C2138
local ACCENT = Color3.fromRGB(91, 125, 177)  -- #5B7DB1
local TRACK  = Color3.fromRGB(224, 234, 246)

local FACTION_NAMES = {
	Duck = "오리국",
	Bear = "곰국",
	Cat = "고양이국",
	Penguin = "펭귄국",
}

local gui = Instance.new("ScreenGui")
gui.Name = "CastleCompletionHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local topStrip = Instance.new("Frame")
topStrip.Name = "TopStrip"
topStrip.AnchorPoint = Vector2.new(0.5, 0)
topStrip.Position = UDim2.new(0.5, 0, 0, 16)
topStrip.Size = UDim2.new(0, 660, 0, 56)
topStrip.BackgroundColor3 = WHITE
topStrip.BackgroundTransparency = 0.08
topStrip.BorderSizePixel = 0
topStrip.Parent = gui

local stripCorner = Instance.new("UICorner")
stripCorner.CornerRadius = UDim.new(0, 16)
stripCorner.Parent = topStrip

local stripStroke = Instance.new("UIStroke")
stripStroke.Color = NAVY
stripStroke.Transparency = 0.86
stripStroke.Thickness = 1
stripStroke.Parent = topStrip

local nationLabel = Instance.new("TextLabel")
nationLabel.Name = "NationLabel"
nationLabel.Position = UDim2.new(0, 20, 0, 0)
nationLabel.Size = UDim2.new(0, 190, 1, 0)
nationLabel.BackgroundTransparency = 1
nationLabel.TextColor3 = NAVY
nationLabel.Font = Enum.Font.GothamBold
nationLabel.TextSize = 15
nationLabel.TextXAlignment = Enum.TextXAlignment.Left
nationLabel.Text = "오리국 · 준비 30초"
nationLabel.Parent = topStrip

local barContainer = Instance.new("Frame")
barContainer.Name = "CompletionBarContainer"
barContainer.AnchorPoint = Vector2.new(0.5, 0.5)
barContainer.Position = UDim2.new(0.5, 16, 0.5, 0)
barContainer.Size = UDim2.new(0, 260, 0, 38)
barContainer.BackgroundTransparency = 1
barContainer.Parent = topStrip

local titleRow = Instance.new("TextLabel")
titleRow.Name = "CompletionText"
titleRow.Position = UDim2.new(0, 0, 0, 0)
titleRow.Size = UDim2.new(1, 0, 0, 20)
titleRow.BackgroundTransparency = 1
titleRow.TextColor3 = NAVY
titleRow.Font = Enum.Font.GothamBold
titleRow.TextSize = 14
titleRow.TextXAlignment = Enum.TextXAlignment.Center
titleRow.Text = "성벽 완성도 25% (6/24)"
titleRow.Parent = barContainer

local track = Instance.new("Frame")
track.Name = "Track"
track.Position = UDim2.new(0, 0, 0, 24)
track.Size = UDim2.new(1, 0, 0, 12)
track.BackgroundColor3 = TRACK
track.BorderSizePixel = 0
track.Parent = barContainer

local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(1, 0)
trackCorner.Parent = track

local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Position = UDim2.new(0, 0, 0, 0)
fill.Size = UDim2.new(0.25, 0, 1, 0)
fill.BackgroundColor3 = ACCENT
fill.BorderSizePixel = 0
fill.Parent = track

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = fill

local snowLabel = Instance.new("TextLabel")
snowLabel.Name = "SnowLabel"
snowLabel.AnchorPoint = Vector2.new(1, 0)
snowLabel.Position = UDim2.new(1, -20, 0, 0)
snowLabel.Size = UDim2.new(0, 105, 1, 0)
snowLabel.BackgroundTransparency = 1
snowLabel.TextColor3 = NAVY
snowLabel.Font = Enum.Font.GothamBold
snowLabel.TextSize = 14
snowLabel.TextXAlignment = Enum.TextXAlignment.Right
snowLabel.Text = "눈 10 / 10"
snowLabel.Parent = topStrip

local countdownBanner = Instance.new("TextLabel")
countdownBanner.Name = "CountdownBanner"
countdownBanner.AnchorPoint = Vector2.new(0.5, 0)
countdownBanner.Position = UDim2.new(0.5, 0, 0, 88)
countdownBanner.Size = UDim2.new(0, 320, 0, 44)
countdownBanner.BackgroundTransparency = 1
countdownBanner.TextColor3 = NAVY
countdownBanner.TextStrokeColor3 = WHITE
countdownBanner.TextStrokeTransparency = 0.05
countdownBanner.Font = Enum.Font.GothamBold
countdownBanner.TextSize = 24
countdownBanner.TextTransparency = 1
countdownBanner.Text = ""
countdownBanner.Parent = gui

local function pulseBanner(msg: string, useAccent: boolean)
	countdownBanner.Text = msg
	countdownBanner.TextColor3 = if useAccent then ACCENT else NAVY
	countdownBanner.TextTransparency = 0
	countdownBanner.Position = UDim2.new(0.5, 0, 0, 92)
	TweenService:Create(countdownBanner, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0, 82),
		TextTransparency = 1,
	}):Play()
end

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")
local arenaState = ReplicatedStorage:WaitForChild("ArenaState")
local phaseVal = arenaState:WaitForChild("Phase")
local timeVal = arenaState:WaitForChild("TimeLeft")

local function formatClock(sec: number): string
	if sec >= 60 then
		return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
	end
	return string.format("%d초", sec)
end

local function refresh()
	local fId = tostring(player:GetAttribute("FactionId") or "Duck")
	local fName = FACTION_NAMES[fId] or fId
	local phaseLabel = if phaseVal.Value == "Prep" then "준비" else "전쟁"
	nationLabel.Text = string.format("%s · %s %s", fName, phaseLabel, formatClock(timeVal.Value))

	local ammo = player:GetAttribute("SnowAmmo") or 10
	local maxAmmo = player:GetAttribute("MaxSnowAmmo") or 10
	snowLabel.Text = string.format("눈 %d / %d", ammo, maxAmmo)

	local base = basesFolder:FindFirstChild("Base_" .. fId)
	if base then
		local count = base:GetAttribute("PlacedCount") or 0
		local total = base:GetAttribute("TotalSlots") or 24
		local pct = base:GetAttribute("CompletionPct") or 0
		titleRow.Text = string.format("성벽 완성도 %d%% (%d/%d)", pct, count, total)
		local ratio = math.clamp(count / math.max(1, total), 0, 1)
		TweenService:Create(fill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(ratio, 0, 1, 0),
		}):Play()
	end
end

timeVal.Changed:Connect(function(sec)
	refresh()
	if phaseVal.Value == "Prep" and sec <= 5 and sec >= 1 then
		pulseBanner(string.format("전쟁 시작 %d초 전", sec), false)
	end
end)

phaseVal.Changed:Connect(function(newP)
	refresh()
	if newP == "War" then
		pulseBanner("전쟁 시작!", true)
	else
		pulseBanner("준비 시간 시작", false)
	end
end)

player:GetAttributeChangedSignal("FactionId"):Connect(refresh)
player:GetAttributeChangedSignal("SnowAmmo"):Connect(refresh)

local function bindBase()
	local fId = tostring(player:GetAttribute("FactionId") or "Duck")
	local base = basesFolder:FindFirstChild("Base_" .. fId)
	if base then
		base:GetAttributeChangedSignal("PlacedCount"):Connect(refresh)
		base:GetAttributeChangedSignal("CompletionPct"):Connect(refresh)
	end
	refresh()
end

task.delay(0.3, bindBase)
refresh()
