-- First 30-Second Guided Onboarding (Muse Order 5)
-- Step 1: Craft 3 starter snow ducks immediately
-- Step 2: 3-question Nation Quiz
-- Step 3: Enter First Snowball Battle (+100 Snowflakes bonus)
-- Shows ONE instruction at a time, with a persistent "건너뛰기" (Skip) button.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local retRemote = remotes:WaitForChild("RetentionAction") :: RemoteFunction
local togglePhaseRemote = remotes:WaitForChild("TogglePhase") :: RemoteEvent

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)
local ACCENT = Color3.fromRGB(91, 125, 177)
local GREEN  = Color3.fromRGB(46, 158, 91)

local gui = Instance.new("ScreenGui")
gui.Name = "First30sOnboardingUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 22
gui.Parent = playerGui

local card = Instance.new("Frame")
card.Name = "OnboardingCard"
card.AnchorPoint = Vector2.new(0.5, 1)
card.Position = UDim2.new(0.5, 0, 1, -24)
card.Size = UDim2.fromOffset(440, 104)
card.BackgroundColor3 = NAVY
card.BackgroundTransparency = 0.08
card.Parent = gui
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 16); cc.Parent = card
local cs = Instance.new("UIStroke"); cs.Color = ACCENT; cs.Thickness = 1.5; cs.Parent = card

local stepLbl = Instance.new("TextLabel")
stepLbl.Position = UDim2.fromOffset(18, 12)
stepLbl.Size = UDim2.new(1, -110, 0, 20)
stepLbl.BackgroundTransparency = 1
stepLbl.TextXAlignment = Enum.TextXAlignment.Left
stepLbl.Font = Enum.Font.GothamBold
stepLbl.TextSize = 12
stepLbl.TextColor3 = Color3.fromRGB(168, 208, 255)
stepLbl.Text = "첫 30초 안내 · 1 / 3"
stepLbl.Parent = card

local bodyLbl = Instance.new("TextLabel")
bodyLbl.Position = UDim2.fromOffset(18, 34)
bodyLbl.Size = UDim2.new(1, -172, 0, 52)
bodyLbl.BackgroundTransparency = 1
bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
bodyLbl.TextWrapped = true
bodyLbl.Font = Enum.Font.GothamBold
bodyLbl.TextSize = 14
bodyLbl.TextColor3 = WHITE
bodyLbl.Text = "먼저 눈오리 3마리를 바로 만들어 성벽을 채워 보세요!"
bodyLbl.Parent = card

local actionBtn = Instance.new("TextButton")
actionBtn.AnchorPoint = Vector2.new(1, 1)
actionBtn.Position = UDim2.new(1, -16, 1, -14)
actionBtn.Size = UDim2.fromOffset(142, 44)
actionBtn.BackgroundColor3 = GREEN
actionBtn.TextColor3 = WHITE
actionBtn.Font = Enum.Font.GothamBold
actionBtn.TextSize = 13
actionBtn.Text = "3마리 즉시 제작"
actionBtn.AutoButtonColor = false
actionBtn.Parent = card
local ac = Instance.new("UICorner"); ac.CornerRadius = UDim.new(0, 10); ac.Parent = actionBtn

local skipBtn = Instance.new("TextButton")
skipBtn.AnchorPoint = Vector2.new(1, 0)
skipBtn.Position = UDim2.new(1, -14, 0, 8)
skipBtn.Size = UDim2.fromOffset(82, 32)
skipBtn.BackgroundTransparency = 1
skipBtn.TextColor3 = Color3.fromRGB(190, 204, 228)
skipBtn.Font = Enum.Font.Gotham
skipBtn.TextSize = 12
skipBtn.Text = "건너뛰기"
skipBtn.Parent = card

local step = 1
local function renderStep()
	if step == 1 then
		stepLbl.Text = "첫 30초 안내 · 1 / 3"
		bodyLbl.Text = "먼저 눈오리 3마리를 바로 만들어 성벽을 채워 보세요!"
		actionBtn.Text = "3마리 즉시 제작"
		actionBtn.BackgroundColor3 = GREEN
	elseif step == 2 then
		stepLbl.Text = "첫 30초 안내 · 2 / 3"
		bodyLbl.Text = "성격 질문 3개로 나와 잘 맞는 나라를 골라 보세요!"
		actionBtn.Text = "나라 퀴즈 진행"
		actionBtn.BackgroundColor3 = ACCENT
	elseif step == 3 then
		stepLbl.Text = "첫 30초 안내 · 3 / 3"
		bodyLbl.Text = "준비 완료! 첫 눈싸움 전투를 시작하고 보너스를 받으세요."
		actionBtn.Text = "첫 전투 (+100)"
		actionBtn.BackgroundColor3 = GREEN
	else
		gui.Enabled = false
	end
end

actionBtn.MouseButton1Click:Connect(function()
	if step == 1 then
		pcall(function() retRemote:InvokeServer("QuickOnboardingCraft") end)
		step = 2
		renderStep()
	elseif step == 2 then
		local qGui = playerGui:FindFirstChild("NationQuizUI")
		if qGui and qGui:IsA("ScreenGui") then qGui.Enabled = true end
		step = 3
		renderStep()
	elseif step == 3 then
		pcall(function() retRemote:InvokeServer("CompleteOnboarding") end)
		togglePhaseRemote:FireServer()
		step = 4
		renderStep()
	end
end)

skipBtn.MouseButton1Click:Connect(function()
	pcall(function() retRemote:InvokeServer("CompleteOnboarding") end)
	gui.Enabled = false
end)

renderStep()
