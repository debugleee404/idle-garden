-- Kid-Appeal Sound & Game-Feel Controller (Muse KID-APPEAL.md Priority 1 & 2 + Week 1 Juice)
-- 100% Roblox Official Built-In Engine Sounds (rbxasset://sounds/*), soft child-friendly volume caps, strict overlap limiter.

local Loc = require(game:GetService("ReplicatedStorage"):WaitForChild("SnowDuckModules"):WaitForChild("Localization"))
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local juiceRemote = remotes:WaitForChild("JuiceFeedback") :: RemoteEvent
local hitRemote = remotes:FindFirstChild("HitFeedback")
local reloadRemote = remotes:FindFirstChild("ReloadSnow")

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
	CraftPop       = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.38, speed = 1.38, minGap = 0.10, maxActive = 2 },
	IceSparkle     = { id = "rbxasset://sounds/button.wav",              volume = 0.36, speed = 1.85, minGap = 0.10, maxActive = 2 },
	IceCrack       = { id = "rbxasset://sounds/glassbreak.wav",          volume = 0.34, speed = 1.28, minGap = 0.09, maxActive = 2 },
	SnowImpact     = { id = "rbxasset://sounds/splat.wav",               volume = 0.40, speed = 1.15, minGap = 0.08, maxActive = 2 },
	VictoryFanfare = { id = "rbxasset://sounds/victory.wav",             volume = 0.46, speed = 1.00, minGap = 1.50, maxActive = 1 },
	Voice_Duck     = { id = "rbxasset://sounds/rubberband.wav",          volume = 0.26, speed = 1.65, minGap = 0.25, maxActive = 1 },
	Voice_Cat      = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.22, speed = 2.05, minGap = 0.25, maxActive = 1 },
	Voice_Bear     = { id = "rbxasset://sounds/bass.wav",                volume = 0.24, speed = 0.85, minGap = 0.25, maxActive = 1 },
	Voice_Penguin  = { id = "rbxasset://sounds/button.wav",              volume = 0.24, speed = 2.35, minGap = 0.25, maxActive = 1 },
	ButtonPop      = { id = "rbxasset://sounds/switch.wav",              volume = 0.20, speed = 1.45, minGap = 0.07, maxActive = 2 },
	PurchaseChime  = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.34, speed = 1.50, minGap = 0.15, maxActive = 2 },
	SnowStep       = { id = "rbxasset://sounds/action_footsteps_plastic.mp3", volume = 0.15, speed = 1.35, minGap = 0.20, maxActive = 2 },
	ThrowWhoosh    = { id = "rbxasset://sounds/swoosh.wav",              volume = 0.26, speed = 1.38, minGap = 0.09, maxActive = 2 },
	SlideWhoosh    = { id = "rbxasset://sounds/swoosh.wav",              volume = 0.30, speed = 0.82, minGap = 0.35, maxActive = 1 },
	ReloadClick    = { id = "rbxasset://sounds/switch3.wav",             volume = 0.28, speed = 1.25, minGap = 0.15, maxActive = 1 },
	ComboNote      = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.30, speed = 1.00, minGap = 0.08, maxActive = 2 },
}

local COMBO_SCALE = { 1.00, 1.122, 1.260, 1.335, 1.498, 1.682, 1.888, 2.000 }
local comboCount = 0
local lastComboAt = 0

local lastPlayedAt: { [string]: number } = {}
local activeCount: { [string]: number } = {}
local isMuted = false

local function playSFX(key: string, speedOverride: number?)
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
	s.PlaybackSpeed = speedOverride or (def.speed + (math.random() - 0.5) * 0.05)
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
	task.delay(2.8, cleanup)
end

local function playNationVoice()
	local fId = tostring(player:GetAttribute("FactionId") or "Duck")
	local vKey = "Voice_" .. fId
	if SOUND_DEFS[vKey] then playSFX(vKey) else playSFX("Voice_Duck") end
end

local function playPurchaseChime()
	playSFX("PurchaseChime", 1.42)
	task.delay(0.11, function() playSFX("PurchaseChime", 1.80) end)
end

local function playComboNote()
	local now = os.clock()
	if (now - lastComboAt) > 4.0 then comboCount = 1 else comboCount = math.min(#COMBO_SCALE, comboCount + 1) end
	lastComboAt = now
	playSFX("ComboNote", COMBO_SCALE[comboCount])
end

local hookedButtons: { [Instance]: boolean } = {}
local function hookButton(inst: Instance)
	if inst:IsA("GuiButton") and not hookedButtons[inst] then
		hookedButtons[inst] = true
		inst.MouseButton1Down:Connect(function() playSFX("ButtonPop") end)
	end
end
for _, d in ipairs(playerGui:GetDescendants()) do hookButton(d) end
playerGui.DescendantAdded:Connect(hookButton)

player:GetAttributeChangedSignal("FactionId"):Connect(function() playNationVoice() end)

task.spawn(function()
	while true do
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.MoveDirection.Magnitude > 0.15 and hum.FloorMaterial ~= Enum.Material.Air and hum.WalkSpeed > 2 then
			local isFast = hum.WalkSpeed >= 28
			playSFX("SnowStep", if isFast then 1.55 else 1.28)
			task.wait(if isFast then 0.25 else 0.37)
		else
			task.wait(0.15)
		end
	end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if UserInputService:GetFocusedTextBox() ~= nil then return end
	if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.C then
		playSFX("SlideWhoosh")
	elseif not gp and input.KeyCode == Enum.KeyCode.F then
		playSFX("ThrowWhoosh")
	end
end)

if reloadRemote and reloadRemote:IsA("RemoteEvent") then
	reloadRemote.OnClientEvent:Connect(function(state: string)
		if state == "StartFast" or state == "StartField" then playSFX("ReloadClick")
		elseif state == "DoneFast" or state == "DoneField" then playPurchaseChime() end
	end)
end

if hitRemote and hitRemote:IsA("RemoteEvent") then
	hitRemote.OnClientEvent:Connect(function(_pos: Vector3, resultType: string)
		if resultType == "IceCrack" or resultType == "Knockdown" or resultType == "FreezeKO" or resultType == "TowerDestroyed" or resultType == "TowerHit" then
			playComboNote()
		end
	end)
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
muteBtn.Text = Loc.T("sound_on")
muteBtn.AutoButtonColor = false
muteBtn.Parent = gui
local mbc = Instance.new("UICorner"); mbc.CornerRadius = UDim.new(0, 12); mbc.Parent = muteBtn
local mbs = Instance.new("UIStroke"); mbs.Color = ACCENT; mbs.Transparency = 0.45; mbs.Thickness = 1.2; mbs.Parent = muteBtn

muteBtn.MouseButton1Click:Connect(function()
	isMuted = not isMuted
	sfxGroup.Volume = if isMuted then 0 else 1
	muteBtn.Text = if isMuted then Loc.T("sound_off") else Loc.T("sound_on")
	muteBtn.BackgroundColor3 = if isMuted then Color3.fromRGB(72, 78, 98) else NAVY
end)

local hitFlash = Instance.new("Frame")
hitFlash.Name = "HitstopFlash"
hitFlash.Size = UDim2.fromScale(1, 1)
hitFlash.BackgroundColor3 = Color3.fromRGB(190, 232, 255)
hitFlash.BackgroundTransparency = 1
hitFlash.ZIndex = 1
hitFlash.Parent = gui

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

local lastHitstopAt = 0
local function triggerPlayerHitstop()
	local now = os.clock()
	if (now - lastHitstopAt) < 0.35 then return end
	lastHitstopAt = now

	local cam = Workspace.CurrentCamera
	local origFov = cam and cam.FieldOfView or 70
	if cam then cam.FieldOfView = origFov + 3.5 end
	hitFlash.BackgroundTransparency = 0.82
	triggerCameraShake(0.26, 0.14)

	task.delay(0.05, function()
		if cam then
			TweenService:Create(cam, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = origFov }):Play()
		end
		TweenService:Create(hitFlash, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
	end)
end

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
		task.delay(0.08, playNationVoice)
		triggerCraftZoom()
	elseif eventType == "IceSparkle" then
		playSFX("IceSparkle")
		playNationVoice()
	elseif eventType == "IceCrack" then
		playSFX("IceCrack")
		triggerCameraShake(0.20, 0.12)
	elseif eventType == "SnowImpact" then
		playSFX("SnowImpact")
		triggerCameraShake(0.22, 0.14)
	elseif eventType == "PlayerHit" then
		playSFX("SnowImpact")
		playNationVoice()
		triggerPlayerHitstop()
	elseif eventType == "VictoryFanfare" then
		playSFX("VictoryFanfare")
		task.delay(0.3, playNationVoice)
	elseif eventType == "Purchase" then
		playPurchaseChime()
	end
end)
