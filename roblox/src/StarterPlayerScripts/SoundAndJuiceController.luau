-- Week 1 Game-Feel Controller (Muse Orders Stage 1 & 2)
-- Stage 1: 4 Licensed Roblox Engine SFX (CraftPop, IceSparkle/IceCrack, SnowImpact, VictoryFanfare)
--          with overlap/polyphony limiter + Mute toggle (44px+ Deep Navy button, zero emoji).
-- Stage 2: Micro Camera Shake (0.22 studs, 0.14s), Player Hitstop (0.05s), Craft Complete Zoom (0.85s).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local juiceRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("JuiceFeedback") :: RemoteEvent

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)
local ACCENT = Color3.fromRGB(91, 125, 177)

local sfxGroup = SoundService:FindFirstChild("SnowDuckSFXGroup") :: SoundGroup
if not sfxGroup then
	sfxGroup = Instance.new("SoundGroup")
	sfxGroup.Name = "SnowDuckSFXGroup"
	sfxGroup.Volume = 1
	sfxGroup.Parent = SoundService
end

local SOUND_DEFS = {
	CraftPop       = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.42, speed = 1.38, minGap = 0.10, maxActive = 2 },
	IceSparkle     = { id = "rbxasset://sounds/button.wav",              volume = 0.40, speed = 1.85, minGap = 0.10, maxActive = 2 },
	IceCrack       = { id = "rbxasset://sounds/glassbreak.wav",          volume = 0.38, speed = 1.28, minGap = 0.09, maxActive = 2 },
	SnowImpact     = { id = "rbxasset://sounds/splat.wav",               volume = 0.44, speed = 1.15, minGap = 0.08, maxActive = 2 },
	VictoryFanfare = { id = "rbxasset://sounds/victory.wav",             volume = 0.52, speed = 1.00, minGap = 1.50, maxActive = 1 },
}

local lastPlayedAt: { [string]: number } = {}
local activeCount: { [string]: number } = {}
local isMuted = false

local function playSFX(key: string)
	if isMuted then return end
	local def = SOUND_DEFS[key]
	if not def then return end

	local now = os.clock()
	if lastPlayedAt[key] and (now - lastPlayedAt[key]) < def.minGap then return end
	if (activeCount[key] or 0) >= def.maxActive then return end

	lastPlayedAt[key] = now
	activeCount[key] = (activeCount[key] or 0) + 1

	local s = Instance.new("Sound")
	s.SoundId = def.id
	s.Volume = def.volume
	s.PlaybackSpeed = def.speed + (math.random() - 0.5) * 0.06
	s.SoundGroup = sfxGroup
	s.Parent = SoundService
	s:Play()

	local cleaned = false
	local function cleanup()
		if cleaned then return end
		cleaned = true
		activeCount[key] = math.max(0, (activeCount[key] or 1) - 1)
		if s.Parent then s:Destroy() end
	end
	s.Ended:Connect(cleanup)
	task.delay(3.0, cleanup)
end

local gui = Instance.new("ScreenGui")
gui.Name = "AudioAndJuiceHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 19
gui.Parent = playerGui

local muteBtn = Instance.new("TextButton")
muteBtn.Name = "SoundToggleBtn"
muteBtn.AnchorPoint = Vector2.new(1, 0)
muteBtn.Position = UDim2.new(1, -16, 0, 124)
muteBtn.Size = UDim2.fromOffset(124, 44)
muteBtn.BackgroundColor3 = NAVY
muteBtn.BackgroundTransparency = 0.16
muteBtn.TextColor3 = WHITE
muteBtn.Font = Enum.Font.GothamBold
muteBtn.TextSize = 13
muteBtn.Text = "소리: ON"
muteBtn.AutoButtonColor = false
muteBtn.Parent = gui
local mbc = Instance.new("UICorner"); mbc.CornerRadius = UDim.new(0, 12); mbc.Parent = muteBtn
local mbs = Instance.new("UIStroke"); mbs.Color = ACCENT; mbs.Transparency = 0.45; mbs.Thickness = 1.2; mbs.Parent = muteBtn

muteBtn.MouseButton1Click:Connect(function()
	isMuted = not isMuted
	sfxGroup.Volume = if isMuted then 0 else 1
	muteBtn.Text = if isMuted then "소리: OFF" else "소리: ON"
	muteBtn.BackgroundColor3 = if isMuted then Color3.fromRGB(72, 78, 98) else NAVY
end)

local hitFlash = Instance.new("Frame")
hitFlash.Name = "HitstopFlash"
hitFlash.Size = UDim2.fromScale(1, 1)
hitFlash.BackgroundColor3 = Color3.fromRGB(190, 232, 255)
hitFlash.BackgroundTransparency = 1
hitFlash.ZIndex = 1
hitFlash.Parent = gui

-- Micro Camera Shake (0.22 studs, 0.35 deg roll, 0.14s)
local shakeEndAt = 0
local shakeDuration = 0.14
local shakeAmp = 0.22

local function triggerCameraShake(intensity: number?, duration: number?)
	shakeAmp = intensity or 0.22
	shakeDuration = duration or 0.14
	shakeEndAt = os.clock() + shakeDuration
end

RunService:BindToRenderStep("SnowDuckMicroShake", Enum.RenderPriority.Camera.Value + 2, function()
	local now = os.clock()
	if now >= shakeEndAt then return end
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local alpha = math.clamp((shakeEndAt - now) / shakeDuration, 0, 1)
	local power = alpha * alpha * shakeAmp
	local ox = (math.random() - 0.5) * 2 * power
	local oy = (math.random() - 0.5) * 2 * power
	local rotZ = math.rad((math.random() - 0.5) * 0.7 * alpha)
	cam.CFrame = cam.CFrame * CFrame.new(ox, oy, 0) * CFrame.Angles(0, 0, rotZ)
end)

-- Player Hitstop (0.05s)
local lastHitstopAt = 0
local function triggerPlayerHitstop()
	local now = os.clock()
	if (now - lastHitstopAt) < 0.35 then return end
	lastHitstopAt = now

	local cam = Workspace.CurrentCamera
	local origFov = cam and cam.FieldOfView or 70

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	local pausedTracks: { { track: AnimationTrack, speed: number } } = {}
	if animator then
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			table.insert(pausedTracks, { track = track, speed = track.Speed })
			track:AdjustSpeed(0.05)
		end
	end

	if cam then cam.FieldOfView = origFov + 3.5 end
	hitFlash.BackgroundTransparency = 0.82
	triggerCameraShake(0.28, 0.14)

	task.delay(0.05, function()
		for _, item in ipairs(pausedTracks) do
			if item.track then pcall(function() item.track:AdjustSpeed(item.speed) end) end
		end
		if cam then
			TweenService:Create(cam, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = origFov }):Play()
		end
		TweenService:Create(hitFlash, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
	end)
end

-- Craft Complete Short Zoom (0.35s in + 0.20s hold + 0.30s out = 0.85s < 1.0s)
local zoomBusy = false
local function triggerCraftZoom()
	if zoomBusy then return end
	local cam = Workspace.CurrentCamera
	if not cam then return end
	zoomBusy = true

	local baseFov = cam.FieldOfView
	local targetFov = math.max(52, baseFov - 14)
	TweenService:Create(cam, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = targetFov }):Play()

	task.delay(0.55, function()
		if cam then
			TweenService:Create(cam, TweenInfo.new(0.30, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = baseFov }):Play()
		end
		task.delay(0.32, function() zoomBusy = false end)
	end)
end

juiceRemote.OnClientEvent:Connect(function(eventType: string)
	if eventType == "CraftPop" then
		playSFX("CraftPop")
		triggerCraftZoom()
	elseif eventType == "IceSparkle" then
		playSFX("IceSparkle")
	elseif eventType == "IceCrack" then
		playSFX("IceCrack")
		triggerCameraShake(0.20, 0.12)
	elseif eventType == "SnowImpact" then
		playSFX("SnowImpact")
		triggerCameraShake(0.22, 0.14)
	elseif eventType == "PlayerHit" then
		playSFX("SnowImpact")
		triggerPlayerHitstop()
	elseif eventType == "VictoryFanfare" then
		playSFX("VictoryFanfare")
	end
end)
