-- StarterPlayerScripts.FastActionController
-- Stage 4 / Stage C: Fast Roblox Arena Movement, Snowball Shooter, Action Buttons & One-Time Tutorial
-- UI-GUIDELINE.md strict palette: White (#FFFFFF), Deep Navy (#1C2138), Single Accent (#5B7DB1), zero emoji.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local throwRemote = remotes:WaitForChild("ThrowSnowball")
local hitRemote = remotes:WaitForChild("HitFeedback")
local togglePhaseRemote = remotes:WaitForChild("TogglePhase")
local arenaState = ReplicatedStorage:WaitForChild("ArenaState")
local phaseVal = arenaState:WaitForChild("Phase")

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)    -- #1C2138
local ACCENT = Color3.fromRGB(91, 125, 177)  -- #5B7DB1

local BASE_SPEED = 22
local SPRINT_SPEED = 30
local DASH_SPEED = 66
local DASH_DURATION = 0.18
local DASH_COOLDOWN = 1.6

local GRAVITY = Vector3.new(0, -58, 0)
local MIN_SPEED = 78
local MAX_SPEED = 138
local CHARGE_TIME = 0.65

local isCharging = false
local chargeStart = 0
local lastDashAt = -10
local tutorialOpen = true

local gui = Instance.new("ScreenGui")
gui.Name = "CombatActionHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function attachScaleFeedback(btn: GuiButton)
	local baseSize = btn.Size
	btn.MouseButton1Down:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(baseSize.X.Scale, baseSize.X.Offset * 0.92, baseSize.Y.Scale, baseSize.Y.Offset * 0.92),
		}):Play()
	end)
	local function restore()
		TweenService:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = baseSize,
		}):Play()
	end
	btn.MouseButton1Up:Connect(restore)
	btn.MouseLeave:Connect(restore)
end

local hitLabel = Instance.new("TextLabel")
hitLabel.Name = "HitBanner"
hitLabel.AnchorPoint = Vector2.new(0.5, 0.5)
hitLabel.Position = UDim2.new(0.5, 0, 0.36, 0)
hitLabel.Size = UDim2.new(0, 280, 0, 44)
hitLabel.BackgroundTransparency = 1
hitLabel.TextColor3 = NAVY
hitLabel.TextStrokeColor3 = WHITE
hitLabel.TextStrokeTransparency = 0.1
hitLabel.Font = Enum.Font.GothamBold
hitLabel.TextSize = 26
hitLabel.TextTransparency = 1
hitLabel.Text = ""
hitLabel.Parent = gui

local function showFeedback(text: string, useAccent: boolean)
	hitLabel.Text = text
	hitLabel.TextColor3 = if useAccent then ACCENT else NAVY
	hitLabel.TextTransparency = 0
	hitLabel.Position = UDim2.new(0.5, 0, 0.38, 0)
	TweenService:Create(hitLabel, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.31, 0),
		TextTransparency = 1,
	}):Play()
end

-- 1. Bottom-Right Circular Action Buttons (공격 · 대시) + Bottom-Left Phase Toggle
local attackBtn = Instance.new("TextButton")
attackBtn.Name = "AttackButton"
attackBtn.AnchorPoint = Vector2.new(1, 1)
attackBtn.Position = UDim2.new(1, -24, 1, -24)
attackBtn.Size = UDim2.new(0, 88, 0, 88)
attackBtn.BackgroundColor3 = ACCENT
attackBtn.TextColor3 = WHITE
attackBtn.Font = Enum.Font.GothamBold
attackBtn.TextSize = 18
attackBtn.Text = "공격"
attackBtn.AutoButtonColor = false
attackBtn.Parent = gui

local atkCorner = Instance.new("UICorner")
atkCorner.CornerRadius = UDim.new(1, 0)
atkCorner.Parent = attackBtn

local atkStroke = Instance.new("UIStroke")
atkStroke.Color = WHITE
atkStroke.Thickness = 2.5
atkStroke.Parent = attackBtn
attachScaleFeedback(attackBtn)

local dashBtn = Instance.new("TextButton")
dashBtn.Name = "DashButton"
dashBtn.AnchorPoint = Vector2.new(1, 1)
dashBtn.Position = UDim2.new(1, -136, 1, -32)
dashBtn.Size = UDim2.new(0, 68, 0, 68)
dashBtn.BackgroundColor3 = WHITE
dashBtn.BackgroundTransparency = 0.06
dashBtn.TextColor3 = NAVY
dashBtn.Font = Enum.Font.GothamBold
dashBtn.TextSize = 15
dashBtn.Text = "대시 Q"
dashBtn.AutoButtonColor = false
dashBtn.Parent = gui

local dashCorner = Instance.new("UICorner")
dashCorner.CornerRadius = UDim.new(1, 0)
dashCorner.Parent = dashBtn

local dashStroke = Instance.new("UIStroke")
dashStroke.Color = ACCENT
dashStroke.Thickness = 2
dashStroke.Parent = dashBtn
attachScaleFeedback(dashBtn)

local phaseBtn = Instance.new("TextButton")
phaseBtn.Name = "PhaseToggleButton"
phaseBtn.AnchorPoint = Vector2.new(0, 1)
phaseBtn.Position = UDim2.new(0, 24, 1, -24)
phaseBtn.Size = UDim2.new(0, 144, 0, 48)
phaseBtn.BackgroundColor3 = WHITE
phaseBtn.BackgroundTransparency = 0.06
phaseBtn.TextColor3 = NAVY
phaseBtn.Font = Enum.Font.GothamBold
phaseBtn.TextSize = 15
phaseBtn.Text = "전쟁 시작"
phaseBtn.AutoButtonColor = false
phaseBtn.Parent = gui

local phaseCorner = Instance.new("UICorner")
phaseCorner.CornerRadius = UDim.new(0, 16)
phaseCorner.Parent = phaseBtn

local phaseStroke = Instance.new("UIStroke")
phaseStroke.Color = NAVY
phaseStroke.Transparency = 0.84
phaseStroke.Thickness = 1.5
phaseStroke.Parent = phaseBtn
attachScaleFeedback(phaseBtn)

local function syncPhaseBtn()
	if phaseVal.Value == "Prep" then
		phaseBtn.Text = "전쟁 시작"
		phaseBtn.BackgroundColor3 = ACCENT
		phaseBtn.TextColor3 = WHITE
	else
		phaseBtn.Text = "준비로 돌아가기"
		phaseBtn.BackgroundColor3 = WHITE
		phaseBtn.TextColor3 = NAVY
	end
end
phaseVal.Changed:Connect(syncPhaseBtn)
syncPhaseBtn()

phaseBtn.MouseButton1Click:Connect(function()
	togglePhaseRemote:FireServer()
end)

-- 2. One-Time Tutorial Overlay (shown ONCE on join, dismisses cleanly)
local tutOverlay = Instance.new("Frame")
tutOverlay.Name = "OneTimeTutorial"
tutOverlay.Size = UDim2.new(1, 0, 1, 0)
tutOverlay.BackgroundColor3 = NAVY
tutOverlay.BackgroundTransparency = 0.55
tutOverlay.BorderSizePixel = 0
tutOverlay.ZIndex = 20
tutOverlay.Parent = gui

local tutBox = Instance.new("Frame")
tutBox.Name = "GuidePanel"
tutBox.AnchorPoint = Vector2.new(0.5, 0.5)
tutBox.Position = UDim2.new(0.5, 0, 0.5, 0)
tutBox.Size = UDim2.new(0, 432, 0, 312)
tutBox.BackgroundColor3 = WHITE
tutBox.BorderSizePixel = 0
tutBox.ZIndex = 21
tutBox.Parent = tutOverlay

local tutCorner = Instance.new("UICorner")
tutCorner.CornerRadius = UDim.new(0, 24)
tutCorner.Parent = tutBox

local tutTitle = Instance.new("TextLabel")
tutTitle.Position = UDim2.new(0, 24, 0, 24)
tutTitle.Size = UDim2.new(1, -48, 0, 28)
tutTitle.BackgroundTransparency = 1
tutTitle.TextColor3 = NAVY
tutTitle.Font = Enum.Font.GothamBold
tutTitle.TextSize = 20
tutTitle.TextXAlignment = Enum.TextXAlignment.Left
tutTitle.Text = "조작 안내"
tutTitle.ZIndex = 22
tutTitle.Parent = tutBox

local guideLines = {
	"이동 · 질주 : WASD 이동 / Shift 질주 / Q 대시",
	"눈오리 제작 : 왼쪽 수동 틀에서 E 꾹 누르기 또는 클릭",
	"얼음 강화   : 선반 위 눈오리 클릭 (최대 3단계)",
	"눈싸움 공격 : 우하단 공격 버튼 또는 화면 좌클릭",
	"눈 보급     : 눈이 떨어지면 본진 원 안에서 자동 충전",
}

for i, line in ipairs(guideLines) do
	local row = Instance.new("TextLabel")
	row.Position = UDim2.new(0, 24, 0, 68 + (i - 1) * 30)
	row.Size = UDim2.new(1, -48, 0, 24)
	row.BackgroundTransparency = 1
	row.TextColor3 = NAVY
	row.Font = Enum.Font.Gotham
	row.TextSize = 14
	row.TextXAlignment = Enum.TextXAlignment.Left
	row.Text = line
	row.ZIndex = 22
	row.Parent = tutBox
end

local startBtn = Instance.new("TextButton")
startBtn.Name = "DismissTutorialBtn"
startBtn.AnchorPoint = Vector2.new(0.5, 1)
startBtn.Position = UDim2.new(0.5, 0, 1, -24)
startBtn.Size = UDim2.new(1, -48, 0, 48)
startBtn.BackgroundColor3 = ACCENT
startBtn.TextColor3 = WHITE
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 16
startBtn.Text = "확인 · 시작하기"
startBtn.AutoButtonColor = false
startBtn.ZIndex = 22
startBtn.Parent = tutBox

local startCorner = Instance.new("UICorner")
startCorner.CornerRadius = UDim.new(0, 14)
startCorner.Parent = startBtn

startBtn.MouseButton1Click:Connect(function()
	tutorialOpen = false
	tutOverlay.Visible = false
end)

-- 3. Movement, Dash, Trajectory Preview & Snowball Throw
local dotsFolder = Instance.new("Folder")
dotsFolder.Name = "TrajectoryDots"
dotsFolder.Parent = Workspace

local dots: { BasePart } = {}
for i = 1, 16 do
	local d = Instance.new("Part")
	d.Name = "Dot_" .. i
	d.Shape = Enum.PartType.Ball
	d.Size = Vector3.one * (0.45 - i * 0.015)
	d.Color = WHITE
	d.Material = Enum.Material.Neon
	d.Anchored = true
	d.CanCollide = false
	d.Transparency = 1
	d.Parent = dotsFolder
	dots[i] = d
end

local function hideDots()
	for _, d in ipairs(dots) do d.Transparency = 1 end
end

local function getHumanoidAndRoot(): (Humanoid?, BasePart?)
	local char = player.Character
	if not char then return nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	return hum, (if hrp and hrp:IsA("BasePart") then hrp else nil)
end

local function applyBaseMovement(char: Model)
	local hum = char:WaitForChild("Humanoid", 5)
	if hum and hum:IsA("Humanoid") then
		hum.WalkSpeed = BASE_SPEED
		hum.JumpPower = 54
	end
end
if player.Character then applyBaseMovement(player.Character) end
player.CharacterAdded:Connect(applyBaseMovement)

local function performDash()
	if tutorialOpen then return end
	local now = os.clock()
	if now - lastDashAt < DASH_COOLDOWN then return end
	local hum, hrp = getHumanoidAndRoot()
	if not (hum and hrp) then return end

	lastDashAt = now
	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then dir = hrp.CFrame.LookVector end
	dir = Vector3.new(dir.X, 0, dir.Z).Unit

	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(50000, 0, 50000)
	bv.Velocity = dir * DASH_SPEED
	bv.Parent = hrp
	task.delay(DASH_DURATION, function()
		if bv.Parent then bv:Destroy() end
	end)
end

local function getAimDirection(origin: Vector3, useCameraCenter: boolean): Vector3
	local ray
	if useCameraCenter then
		local vp = camera.ViewportSize
		ray = camera:ViewportPointToRay(vp.X * 0.5, vp.Y * 0.45)
	else
		local mouseLoc = UserInputService:GetMouseLocation()
		ray = camera:ViewportPointToRay(mouseLoc.X, mouseLoc.Y)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, dotsFolder }
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 240, params)
	local target = if hit then hit.Position else (ray.Origin + ray.Direction * 120)
	return ((target - origin).Unit + Vector3.new(0, 0.12, 0)).Unit
end

local usingButtonAim = false

local function beginCharge(fromButton: boolean)
	if tutorialOpen then return end
	local ammo = player:GetAttribute("SnowAmmo") or 0
	if ammo <= 0 then
		showFeedback("눈 부족 · 본진에서 보급", true)
		return
	end
	usingButtonAim = fromButton
	isCharging = true
	chargeStart = os.clock()
end

local function releaseThrow()
	if not isCharging then return end
	isCharging = false
	hideDots()
	local _, hrp = getHumanoidAndRoot()
	if not hrp then return end
	local chargeRatio = math.clamp((os.clock() - chargeStart) / CHARGE_TIME, 0, 1)
	local origin = hrp.Position + Vector3.new(0, 1.8, 0)
	local dir = getAimDirection(origin, usingButtonAim)
	throwRemote:FireServer(dir, chargeRatio)
end

attackBtn.MouseButton1Down:Connect(function() beginCharge(true) end)
attackBtn.MouseButton1Up:Connect(releaseThrow)
dashBtn.MouseButton1Click:Connect(performDash)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp or tutorialOpen then return end
	if input.KeyCode == Enum.KeyCode.LeftShift then
		local hum = getHumanoidAndRoot()
		if hum then hum.WalkSpeed = SPRINT_SPEED end
		TweenService:Create(camera, TweenInfo.new(0.18), { FieldOfView = 78 }):Play()
	elseif input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.LeftControl then
		performDash()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		beginCharge(false)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		local hum = getHumanoidAndRoot()
		if hum then hum.WalkSpeed = BASE_SPEED end
		TweenService:Create(camera, TweenInfo.new(0.18), { FieldOfView = 70 }):Play()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and isCharging and not usingButtonAim then
		releaseThrow()
	end
end)

RunService.RenderStepped:Connect(function()
	if not isCharging then return end
	local _, hrp = getHumanoidAndRoot()
	if not hrp then hideDots(); return end

	local chargeRatio = math.clamp((os.clock() - chargeStart) / CHARGE_TIME, 0, 1)
	local speed = MIN_SPEED + chargeRatio * (MAX_SPEED - MIN_SPEED)
	local origin = hrp.Position + Vector3.new(0, 1.8, 0)
	local dir = getAimDirection(origin, usingButtonAim)
	local pos = origin + dir * 2.5
	local vel = dir * speed

	for i, dot in ipairs(dots) do
		local t = i * 0.065
		dot.Position = pos + vel * t + 0.5 * GRAVITY * (t * t)
		dot.Transparency = 0.15 + (i / #dots) * 0.65
	end
end)

hitRemote.OnClientEvent:Connect(function(_hitPos: Vector3, resultType: string, points: number)
	if resultType == "IceCrack" then
		showFeedback(string.format("CRACK! +%d", points), true)
	elseif resultType == "Knockdown" then
		showFeedback(string.format("HIT! +%d", points), false)
	end
end)
