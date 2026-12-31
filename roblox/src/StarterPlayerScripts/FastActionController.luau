-- StarterPlayerScripts.FastActionController
-- Fast Roblox Arena Movement, Low Snow-Slide Motion, NORMAL/FAST Speed Preset, Keyboard F + Button Attack
-- Benchmark UI: Deep Navy (#1C2138) + White (#FFFFFF) + Accent (#5B7DB1), mobile safe zones.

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
local GOLD   = Color3.fromRGB(245, 197, 66)

local SPEED_PRESETS = {
	NORMAL = {
		walk = 22,
		sprint = 30,
		fovBase = 70,
		fovSprint = 78,
		slideSpeed = 64,
		slideDuration = 0.28,
		slideCooldown = 1.5,
	},
	FAST = {
		walk = 28,
		sprint = 38,
		fovBase = 74,
		fovSprint = 86,
		slideSpeed = 88,
		slideDuration = 0.34,
		slideCooldown = 1.0,
	},
}

local speedMode = "NORMAL"
local isSprinting = false
local isSliding = false
local isCharging = false
local chargeStart = 0
local lastSlideAt = -10
local tutorialOpen = true
local aimSource = "Mouse"

local GRAVITY = Vector3.new(0, -58, 0)
local MIN_SPEED = 78
local MAX_SPEED = 132
local CHARGE_TIME = 0.65

local function preset()
	return SPEED_PRESETS[speedMode]
end

local gui = Instance.new("ScreenGui")
gui.Name = "CombatActionHUD"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local function attachScaleFeedback(btn: GuiButton)
	local baseSize = btn.Size
	btn.MouseButton1Down:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(baseSize.X.Scale, baseSize.X.Offset * 0.92, baseSize.Y.Scale, baseSize.Y.Offset * 0.92),
		}):Play()
	end)
	local function restore()
		TweenService:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = baseSize }):Play()
	end
	btn.MouseButton1Up:Connect(restore)
	btn.MouseLeave:Connect(restore)
end

local hitLabel = Instance.new("TextLabel")
hitLabel.Name = "HitBanner"
hitLabel.AnchorPoint = Vector2.new(0.5, 0.5)
hitLabel.Position = UDim2.new(0.5, 0, 0.36, 0)
hitLabel.Size = UDim2.new(0, 340, 0, 52)
hitLabel.BackgroundTransparency = 1
hitLabel.TextColor3 = GOLD
hitLabel.TextStrokeColor3 = NAVY
hitLabel.TextStrokeTransparency = 0.02
hitLabel.Font = Enum.Font.GothamBold
hitLabel.TextSize = 30
hitLabel.TextTransparency = 1
hitLabel.Text = ""
hitLabel.Parent = gui

local function showFeedback(text: string, color: Color3)
	hitLabel.Text = text
	hitLabel.TextColor3 = color
	hitLabel.TextTransparency = 0
	hitLabel.Position = UDim2.new(0.5, 0, 0.39, 0)
	TweenService:Create(hitLabel, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.30, 0),
		TextTransparency = 1,
	}):Play()
end

-- 1. Speed Mode Toggle (NORMAL <-> FAST) + Phase-Aware Action Buttons
local speedBtn = Instance.new("TextButton")
speedBtn.Name = "SpeedModeBtn"
speedBtn.AnchorPoint = Vector2.new(0, 1)
speedBtn.Position = UDim2.new(0, 16, 1, -196)
speedBtn.Size = UDim2.new(0, 128, 0, 44)
speedBtn.BackgroundColor3 = NAVY
speedBtn.BackgroundTransparency = 0.16
speedBtn.TextColor3 = WHITE
speedBtn.Font = Enum.Font.GothamBold
speedBtn.TextSize = 13
speedBtn.Text = "속도: NORMAL"
speedBtn.AutoButtonColor = false
speedBtn.Parent = gui
local spC = Instance.new("UICorner"); spC.CornerRadius = UDim.new(0, 14); spC.Parent = speedBtn
local spS = Instance.new("UIStroke"); spS.Color = WHITE; spS.Transparency = 0.72; spS.Thickness = 1.5; spS.Parent = speedBtn
attachScaleFeedback(speedBtn)

local attackBtn = Instance.new("TextButton")
attackBtn.Name = "AttackButton"
attackBtn.AnchorPoint = Vector2.new(1, 1)
attackBtn.Position = UDim2.new(1, -24, 1, -108)
attackBtn.Size = UDim2.new(0, 76, 0, 76)
attackBtn.BackgroundColor3 = ACCENT
attackBtn.TextColor3 = WHITE
attackBtn.Font = Enum.Font.GothamBold
attackBtn.TextSize = 16
attackBtn.Text = "공격 F"
attackBtn.AutoButtonColor = false
attackBtn.Parent = gui
local atkC = Instance.new("UICorner"); atkC.CornerRadius = UDim.new(1, 0); atkC.Parent = attackBtn
local atkS = Instance.new("UIStroke"); atkS.Color = WHITE; atkS.Thickness = 2.5; atkS.Parent = attackBtn
attachScaleFeedback(attackBtn)

local slideBtn = Instance.new("TextButton")
slideBtn.Name = "SlideButton"
slideBtn.AnchorPoint = Vector2.new(1, 1)
slideBtn.Position = UDim2.new(1, -116, 1, -124)
slideBtn.Size = UDim2.new(0, 64, 0, 64)
slideBtn.BackgroundColor3 = NAVY
slideBtn.BackgroundTransparency = 0.14
slideBtn.TextColor3 = WHITE
slideBtn.Font = Enum.Font.GothamBold
slideBtn.TextSize = 13
slideBtn.Text = "슬라이드 Q"
slideBtn.AutoButtonColor = false
slideBtn.Parent = gui
local slC = Instance.new("UICorner"); slC.CornerRadius = UDim.new(1, 0); slC.Parent = slideBtn
local slS = Instance.new("UIStroke"); slS.Color = WHITE; slS.Transparency = 0.35; slS.Thickness = 2; slS.Parent = slideBtn
attachScaleFeedback(slideBtn)

local prepCraftBtn = Instance.new("TextButton")
prepCraftBtn.Name = "PrepCraftBtn"
prepCraftBtn.AnchorPoint = Vector2.new(1, 1)
prepCraftBtn.Position = UDim2.new(1, -24, 1, -108)
prepCraftBtn.Size = UDim2.new(0, 76, 0, 76)
prepCraftBtn.BackgroundColor3 = ACCENT
prepCraftBtn.TextColor3 = WHITE
prepCraftBtn.Font = Enum.Font.GothamBold
prepCraftBtn.TextSize = 15
prepCraftBtn.Text = "제작 E"
prepCraftBtn.AutoButtonColor = false
prepCraftBtn.Parent = gui
local pcC = Instance.new("UICorner"); pcC.CornerRadius = UDim.new(1, 0); pcC.Parent = prepCraftBtn
local pcS = Instance.new("UIStroke"); pcS.Color = WHITE; pcS.Thickness = 2.5; pcS.Parent = prepCraftBtn
attachScaleFeedback(prepCraftBtn)
prepCraftBtn.MouseButton1Click:Connect(function() showFeedback("왼쪽 수동 틀에서 E 꾹 누르기!", WHITE) end)

local prepIceBtn = Instance.new("TextButton")
prepIceBtn.Name = "PrepIceBtn"
prepIceBtn.AnchorPoint = Vector2.new(1, 1)
prepIceBtn.Position = UDim2.new(1, -116, 1, -124)
prepIceBtn.Size = UDim2.new(0, 60, 0, 60)
prepIceBtn.BackgroundColor3 = NAVY
prepIceBtn.BackgroundTransparency = 0.14
prepIceBtn.TextColor3 = WHITE
prepIceBtn.Font = Enum.Font.GothamBold
prepIceBtn.TextSize = 13
prepIceBtn.Text = "얼음"
prepIceBtn.AutoButtonColor = false
prepIceBtn.Parent = gui
local piC = Instance.new("UICorner"); piC.CornerRadius = UDim.new(1, 0); piC.Parent = prepIceBtn
local piS = Instance.new("UIStroke"); piS.Color = WHITE; piS.Transparency = 0.35; piS.Thickness = 2; piS.Parent = prepIceBtn
attachScaleFeedback(prepIceBtn)
prepIceBtn.MouseButton1Click:Connect(function() showFeedback("선반 위 눈오리를 클릭해 얼음 강화!", WHITE) end)

local phaseBtn = Instance.new("TextButton")
phaseBtn.Name = "PhaseToggleButton"
phaseBtn.AnchorPoint = Vector2.new(0, 1)
phaseBtn.Position = UDim2.new(0, 16, 1, -140)
phaseBtn.Size = UDim2.new(0, 128, 0, 44)
phaseBtn.BackgroundColor3 = ACCENT
phaseBtn.TextColor3 = WHITE
phaseBtn.Font = Enum.Font.GothamBold
phaseBtn.TextSize = 14
phaseBtn.Text = "전쟁 시작"
phaseBtn.AutoButtonColor = false
phaseBtn.Parent = gui
local phC = Instance.new("UICorner"); phC.CornerRadius = UDim.new(0, 14); phC.Parent = phaseBtn
local phS = Instance.new("UIStroke"); phS.Color = WHITE; phS.Transparency = 0.65; phS.Thickness = 1.5; phS.Parent = phaseBtn
attachScaleFeedback(phaseBtn)

local function syncPhaseUI()
	local isWar = (phaseVal.Value == "War")
	attackBtn.Visible = isWar
	slideBtn.Visible = isWar
	prepCraftBtn.Visible = not isWar
	prepIceBtn.Visible = not isWar
	if isWar then
		phaseBtn.Text = "준비로 전환"
		phaseBtn.BackgroundColor3 = NAVY
		phaseBtn.BackgroundTransparency = 0.16
	else
		phaseBtn.Text = "전쟁 시작"
		phaseBtn.BackgroundColor3 = ACCENT
		phaseBtn.BackgroundTransparency = 0
	end
end
phaseVal.Changed:Connect(syncPhaseUI)
syncPhaseUI()
phaseBtn.MouseButton1Click:Connect(function() togglePhaseRemote:FireServer() end)

-- 2. One-Time Tutorial Overlay
local tutOverlay = Instance.new("Frame")
tutOverlay.Name = "OneTimeTutorial"
tutOverlay.Size = UDim2.new(1, 0, 1, 0)
tutOverlay.BackgroundColor3 = NAVY
tutOverlay.BackgroundTransparency = 0.45
tutOverlay.BorderSizePixel = 0
tutOverlay.ZIndex = 20
tutOverlay.Parent = gui

local tutBox = Instance.new("Frame")
tutBox.AnchorPoint = Vector2.new(0.5, 0.5)
tutBox.Position = UDim2.new(0.5, 0, 0.5, 0)
tutBox.Size = UDim2.new(0, 444, 0, 326)
tutBox.BackgroundColor3 = NAVY
tutBox.BackgroundTransparency = 0.06
tutBox.BorderSizePixel = 0
tutBox.ZIndex = 21
tutBox.Parent = tutOverlay
local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 24); tbc.Parent = tutBox
local tbs = Instance.new("UIStroke"); tbs.Color = WHITE; tbs.Transparency = 0.72; tbs.Thickness = 1.5; tbs.Parent = tutBox

local tutTitle = Instance.new("TextLabel")
tutTitle.Position = UDim2.new(0, 24, 0, 24)
tutTitle.Size = UDim2.new(1, -48, 0, 28)
tutTitle.BackgroundTransparency = 1
tutTitle.TextColor3 = WHITE
tutTitle.Font = Enum.Font.GothamBold
tutTitle.TextSize = 20
tutTitle.TextXAlignment = Enum.TextXAlignment.Left
tutTitle.Text = "조작 안내"
tutTitle.ZIndex = 22
tutTitle.Parent = tutBox

local guideLines = {
	"이동 · 질주 : WASD / Shift 질주 / Q 빠른 눈 슬라이딩",
	"속도 모드   : 좌측 하단 속도 버튼으로 NORMAL / FAST 전환",
	"눈오리 제작 : 왼쪽 수동 틀에서 E 꾹 누르기 또는 클릭",
	"얼음 강화   : 선반 위 눈오리 클릭 (최대 3단계)",
	"눈싸움 공격 : 키보드 F / 좌클릭 / 우하단 공격 버튼",
}
for i, line in ipairs(guideLines) do
	local row = Instance.new("TextLabel")
	row.Position = UDim2.new(0, 24, 0, 68 + (i - 1) * 30)
	row.Size = UDim2.new(1, -48, 0, 24)
	row.BackgroundTransparency = 1
	row.TextColor3 = WHITE
	row.Font = Enum.Font.Gotham
	row.TextSize = 14
	row.TextXAlignment = Enum.TextXAlignment.Left
	row.Text = line
	row.ZIndex = 22
	row.Parent = tutBox
end

local startBtn = Instance.new("TextButton")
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
local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 14); sbc.Parent = startBtn
startBtn.MouseButton1Click:Connect(function() tutorialOpen = false; tutOverlay.Visible = false end)

-- 3. Movement, Low Snow-Slide Motion, Trajectory & Throw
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

local function syncSpeedStats()
	local p = preset()
	local hum = getHumanoidAndRoot()
	if hum and not isSliding then
		hum.WalkSpeed = if isSprinting then p.sprint else p.walk
		hum.JumpPower = 54
	end
	if not isSliding then
		TweenService:Create(camera, TweenInfo.new(0.18), {
			FieldOfView = if isSprinting then p.fovSprint else p.fovBase,
		}):Play()
	end
end

speedBtn.MouseButton1Click:Connect(function()
	speedMode = if speedMode == "NORMAL" then "FAST" else "NORMAL"
	player:SetAttribute("SpeedMode", speedMode)
	if speedMode == "FAST" then
		speedBtn.Text = "속도: FAST"
		speedBtn.BackgroundColor3 = GOLD
		speedBtn.TextColor3 = NAVY
		showFeedback("FAST 모드! 고속 질주 & 슬라이딩", GOLD)
	else
		speedBtn.Text = "속도: NORMAL"
		speedBtn.BackgroundColor3 = NAVY
		speedBtn.TextColor3 = WHITE
		showFeedback("NORMAL 모드 (기본 속도)", WHITE)
	end
	syncSpeedStats()
end)

local function applyBaseMovement(char: Model)
	local hum = char:WaitForChild("Humanoid", 5)
	if hum and hum:IsA("Humanoid") then
		hum.WalkSpeed = preset().walk
		hum.JumpPower = 54
	end
end
if player.Character then applyBaseMovement(player.Character) end
player.CharacterAdded:Connect(applyBaseMovement)

local function performSlide()
	if tutorialOpen or isSliding then return end
	local p = preset()
	local now = os.clock()
	if now - lastSlideAt < p.slideCooldown then return end
	local hum, hrp = getHumanoidAndRoot()
	if not (hum and hrp) then return end

	isSliding = true
	lastSlideAt = now

	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then dir = hrp.CFrame.LookVector end
	dir = Vector3.new(dir.X, 0, dir.Z).Unit

	hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + dir)

	local char = player.Character
	local lowerTorso = char and char:FindFirstChild("LowerTorso")
	local rootMotor: Motor6D? = (lowerTorso and lowerTorso:FindFirstChild("Root")) or (hrp:FindFirstChild("RootJoint")) :: any
	local origC0 = if rootMotor then rootMotor.C0 else nil
	if rootMotor and origC0 then
		TweenService:Create(rootMotor, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			C0 = origC0 * CFrame.new(0, -1.35, 0) * CFrame.Angles(math.rad(52), 0, 0),
		}):Play()
	end

	TweenService:Create(hum, TweenInfo.new(0.1), { CameraOffset = Vector3.new(0, -1.5, 0) }):Play()
	TweenService:Create(camera, TweenInfo.new(0.1), { FieldOfView = p.fovSprint + 8 }):Play()

	local spray = hrp:FindFirstChild("SlideSnowSpray")
	if not (spray and spray:IsA("ParticleEmitter")) then
		spray = Instance.new("ParticleEmitter")
		spray.Name = "SlideSnowSpray"
		spray.Color = ColorSequence.new(WHITE)
		spray.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0) })
		spray.Lifetime = NumberRange.new(0.25, 0.5)
		spray.Speed = NumberRange.new(5, 11)
		spray.SpreadAngle = Vector2.new(45, 45)
		spray.Rate = 65
		spray.Parent = hrp
	end
	spray.Enabled = true

	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(60000, 0, 60000)
	bv.Velocity = dir * p.slideSpeed
	bv.Parent = hrp

	task.delay(p.slideDuration * 0.55, function()
		if bv.Parent then
			TweenService:Create(bv, TweenInfo.new(p.slideDuration * 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Velocity = dir * (p.walk * 1.1),
			}):Play()
		end
	end)

	task.delay(p.slideDuration, function()
		if bv.Parent then bv:Destroy() end
		if spray and spray.Parent then spray.Enabled = false end
		if rootMotor and origC0 and rootMotor.Parent then
			TweenService:Create(rootMotor, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				C0 = origC0,
			}):Play()
		end
		if hum and hum.Parent then
			TweenService:Create(hum, TweenInfo.new(0.14), { CameraOffset = Vector3.zero }):Play()
		end
		isSliding = false
		syncSpeedStats()
	end)
end

local function getAimDirection(origin: Vector3, useCenter: boolean): Vector3
	local ray
	if useCenter then
		local vp = camera.ViewportSize
		ray = camera:ViewportPointToRay(vp.X * 0.5, vp.Y * 0.45)
	else
		local mouseLoc = UserInputService:GetMouseLocation()
		ray = camera:ViewportPointToRay(mouseLoc.X, mouseLoc.Y)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, dotsFolder }
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 150, params)
	local target = if hit then hit.Position else (ray.Origin + ray.Direction * 110)
	return ((target - origin).Unit + Vector3.new(0, 0.12, 0)).Unit
end

local function beginCharge(source: string)
	if tutorialOpen then return end
	local ammo = player:GetAttribute("SnowAmmo") or 0
	if ammo <= 0 then
		showFeedback("눈 부족 · 본진에서 보급", WHITE)
		return
	end
	aimSource = source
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
	local dir = getAimDirection(origin, aimSource == "Center")
	throwRemote:FireServer(dir, chargeRatio)
end

attackBtn.MouseButton1Down:Connect(function() beginCharge("Center") end)
attackBtn.MouseButton1Up:Connect(releaseThrow)
slideBtn.MouseButton1Click:Connect(performSlide)

-- Reliable Sprint: never swallowed by ShiftLock/UI gp, supports LeftShift & RightShift, and auto-recovers WalkSpeed!
UserInputService.InputBegan:Connect(function(input, gp)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		if UserInputService:GetFocusedTextBox() == nil then
			isSprinting = true
			syncSpeedStats()
		end
		return
	end
	if gp or tutorialOpen then return end
	if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.LeftControl then
		performSlide()
	elseif input.KeyCode == Enum.KeyCode.F then
		beginCharge("Center")
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		beginCharge("Mouse")
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		isSprinting = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
		syncSpeedStats()
	elseif input.KeyCode == Enum.KeyCode.F and isCharging and aimSource == "Center" then
		releaseThrow()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and isCharging and aimSource == "Mouse" then
		releaseThrow()
	end
end)

-- Heartbeat safeguard: keeps Sprint key state & WalkSpeed in sync even after ShiftLock, respawn, or server speed boosts
RunService.Heartbeat:Connect(function()
	if isSliding then return end
	local shiftHeld = (UserInputService:GetFocusedTextBox() == nil)
		and (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift))
	if shiftHeld ~= isSprinting then
		isSprinting = shiftHeld
		syncSpeedStats()
	elseif isSprinting then
		local hum = getHumanoidAndRoot()
		local targetWalk = preset().sprint
		if hum and hum.WalkSpeed < targetWalk then
			hum.WalkSpeed = targetWalk
		end
	end
end)

RunService.RenderStepped:Connect(function()
	if not isCharging then return end
	local _, hrp = getHumanoidAndRoot()
	if not hrp then hideDots(); return end

	local chargeRatio = math.clamp((os.clock() - chargeStart) / CHARGE_TIME, 0, 1)
	local speed = MIN_SPEED + chargeRatio * (MAX_SPEED - MIN_SPEED)
	local origin = hrp.Position + Vector3.new(0, 1.8, 0)
	local dir = getAimDirection(origin, aimSource == "Center")
	local pos = origin + dir * 2.5
	local vel = dir * speed

	for i, dot in ipairs(dots) do
		local t = i * 0.06
		dot.Position = pos + vel * t + 0.5 * GRAVITY * (t * t)
		dot.Transparency = 0.15 + (i / #dots) * 0.65
	end
end)

hitRemote.OnClientEvent:Connect(function(_hitPos: Vector3, resultType: string, points: number)
	local baseFov = camera.FieldOfView
	camera.FieldOfView = baseFov + 3.5
	TweenService:Create(camera, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = baseFov }):Play()
	if resultType == "IceCrack" then
		showFeedback(string.format("CRACK! +%d점", points), Color3.fromRGB(145, 224, 255))
	elseif resultType == "Knockdown" then
		showFeedback(string.format("HIT! +%d점", points), GOLD)
	end
end)
