-- StarterPlayerScripts.FastActionController
-- Stage 4 / Stage C: Fast Roblox Arena Movement & Snowball Shooter Controller
-- Move: WalkSpeed 22 | LeftShift: Sprint 30 (FOV 70->78) | Q/Ctrl: Forward Dash (1.6s CD)
-- Left-Click (Tap / Hold): Dotted parabolic trajectory preview -> Release to throw snowball
-- Floating HIT! / CRACK! feedback & low-ammo Home Base refill reminder.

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

local BASE_SPEED = 22
local SPRINT_SPEED = 30
local DASH_SPEED = 66
local DASH_DURATION = 0.18
local DASH_COOLDOWN = 1.6

local GRAVITY = Vector3.new(0, -58, 0)
local MIN_SPEED = 78
local MAX_SPEED = 138
local CHARGE_TIME = 0.65

local isSprinting = false
local isCharging = false
local chargeStart = 0
local lastDashAt = -10

local gui = Instance.new("ScreenGui")
gui.Name = "CombatFeedbackHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local hitLabel = Instance.new("TextLabel")
hitLabel.Name = "HitBanner"
hitLabel.AnchorPoint = Vector2.new(0.5, 0.5)
hitLabel.Position = UDim2.new(0.5, 0, 0.36, 0)
hitLabel.Size = UDim2.new(0, 260, 0, 44)
hitLabel.BackgroundTransparency = 1
hitLabel.TextColor3 = Color3.fromRGB(28, 33, 56)
hitLabel.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
hitLabel.TextStrokeTransparency = 0.1
hitLabel.Font = Enum.Font.GothamBold
hitLabel.TextSize = 26
hitLabel.TextTransparency = 1
hitLabel.Text = ""
hitLabel.Parent = gui

local dotsFolder = Instance.new("Folder")
dotsFolder.Name = "TrajectoryDots"
dotsFolder.Parent = Workspace

local dots: { BasePart } = {}
for i = 1, 16 do
	local d = Instance.new("Part")
	d.Name = "Dot_" .. i
	d.Shape = Enum.PartType.Ball
	d.Size = Vector3.one * (0.45 - i * 0.015)
	d.Color = Color3.fromRGB(255, 255, 255)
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

local function showFeedback(text: string, accent: boolean)
	hitLabel.Text = text
	hitLabel.TextColor3 = if accent then Color3.fromRGB(91, 125, 177) else Color3.fromRGB(28, 33, 56)
	hitLabel.TextTransparency = 0
	hitLabel.Position = UDim2.new(0.5, 0, 0.38, 0)
	TweenService:Create(hitLabel, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.31, 0),
		TextTransparency = 1,
	}):Play()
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
	local now = os.clock()
	if now - lastDashAt < DASH_COOLDOWN then return end
	local hum, hrp = getHumanoidAndRoot()
	if not (hum and hrp) then return end

	lastDashAt = now
	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then
		dir = hrp.CFrame.LookVector
	end
	dir = Vector3.new(dir.X, 0, dir.Z).Unit

	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(50000, 0, 50000)
	bv.Velocity = dir * DASH_SPEED
	bv.Parent = hrp
	task.delay(DASH_DURATION, function()
		if bv.Parent then bv:Destroy() end
	end)
end

local function getAimDirection(origin: Vector3): Vector3
	local mouseLoc = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(mouseLoc.X, mouseLoc.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, dotsFolder }
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 240, params)
	local target = if hit then hit.Position else (ray.Origin + ray.Direction * 120)
	local dir = (target - origin)
	return (dir.Unit + Vector3.new(0, 0.12, 0)).Unit
end

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.LeftShift then
		isSprinting = true
		local hum = getHumanoidAndRoot()
		if hum then hum.WalkSpeed = SPRINT_SPEED end
		TweenService:Create(camera, TweenInfo.new(0.18), { FieldOfView = 78 }):Play()
	elseif input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.LeftControl then
		performDash()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		local ammo = player:GetAttribute("SnowAmmo") or 0
		if ammo <= 0 then
			showFeedback("눈 부족 · 본진에서 보급", true)
			return
		end
		isCharging = true
		chargeStart = os.clock()
	end
end)

UserInputService.InputEnded:Connect(function(input, gp)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		isSprinting = false
		local hum = getHumanoidAndRoot()
		if hum then hum.WalkSpeed = BASE_SPEED end
		TweenService:Create(camera, TweenInfo.new(0.18), { FieldOfView = 70 }):Play()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and isCharging then
		isCharging = false
		hideDots()
		local _, hrp = getHumanoidAndRoot()
		if not hrp then return end
		local chargeRatio = math.clamp((os.clock() - chargeStart) / CHARGE_TIME, 0, 1)
		local origin = hrp.Position + Vector3.new(0, 1.8, 0)
		local dir = getAimDirection(origin)
		throwRemote:FireServer(dir, chargeRatio)
	end
end)

RunService.RenderStepped:Connect(function()
	if not isCharging then return end
	local _, hrp = getHumanoidAndRoot()
	if not hrp then hideDots(); return end

	local chargeRatio = math.clamp((os.clock() - chargeStart) / CHARGE_TIME, 0, 1)
	local speed = MIN_SPEED + chargeRatio * (MAX_SPEED - MIN_SPEED)
	local origin = hrp.Position + Vector3.new(0, 1.8, 0)
	local dir = getAimDirection(origin)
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
