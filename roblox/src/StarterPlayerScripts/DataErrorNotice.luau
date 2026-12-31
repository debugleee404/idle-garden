-- StarterPlayerScripts.DataErrorNotice
-- Stage 5: Data Load Failure Protection Modal
-- Shown ONLY when DataStore fails to load, preventing 0-reset and guiding the player to rejoin safely.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local loadFailedRemote = remotes:WaitForChild("DataLoadFailed")

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)    -- #1C2138
local ACCENT = Color3.fromRGB(91, 125, 177)  -- #5B7DB1

local function showErrorModal(message: string)
	local playerGui = player:WaitForChild("PlayerGui")
	if playerGui:FindFirstChild("DataLoadErrorHUD") then return end

	local gui = Instance.new("ScreenGui")
	gui.Name = "DataLoadErrorHUD"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100
	gui.Parent = playerGui

	local overlay = Instance.new("Frame")
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = NAVY
	overlay.BackgroundTransparency = 0.35
	overlay.BorderSizePixel = 0
	overlay.Parent = gui

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, 0)
	panel.Size = UDim2.new(0, 432, 0, 240)
	panel.BackgroundColor3 = WHITE
	panel.BorderSizePixel = 0
	panel.Parent = overlay

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 24)
	corner.Parent = panel

	local title = Instance.new("TextLabel")
	title.Position = UDim2.new(0, 24, 0, 24)
	title.Size = UDim2.new(1, -48, 0, 28)
	title.BackgroundTransparency = 1
	title.TextColor3 = NAVY
	title.Font = Enum.Font.GothamBold
	title.TextSize = 20
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "저장 데이터를 불러오지 못했습니다"
	title.Parent = panel

	local body = Instance.new("TextLabel")
	body.Position = UDim2.new(0, 24, 0, 68)
	body.Size = UDim2.new(1, -48, 0, 76)
	body.BackgroundTransparency = 1
	body.TextColor3 = NAVY
	body.Font = Enum.Font.Gotham
	body.TextSize = 15
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Text = message
	body.Parent = panel

	local closeBtn = Instance.new("TextButton")
	closeBtn.AnchorPoint = Vector2.new(0.5, 1)
	closeBtn.Position = UDim2.new(0.5, 0, 1, -24)
	closeBtn.Size = UDim2.new(1, -48, 0, 48)
	closeBtn.BackgroundColor3 = ACCENT
	closeBtn.TextColor3 = WHITE
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 15
	closeBtn.Text = "확인 (다시 접속해 주세요)"
	closeBtn.AutoButtonColor = false
	closeBtn.Parent = panel

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 14)
	btnCorner.Parent = closeBtn

	closeBtn.MouseButton1Click:Connect(function()
		gui:Destroy()
	end)
end

loadFailedRemote.OnClientEvent:Connect(showErrorModal)
if player:GetAttribute("DataLoadFailed") == true then
	showErrorModal("저장 데이터를 불러오지 못했습니다. 기록 보호를 위해 잠시 후 다시 접속해 주세요.")
end
