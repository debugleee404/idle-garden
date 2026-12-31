-- Floor Weapon Display Stands (Spinning 3D Models + Floor Pad/Prompt Buy + 3D Handheld Weapon Attachment)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GoldenWeaponFactory = require(ReplicatedStorage:WaitForChild("SnowDuckModules"):WaitForChild("GoldenWeaponFactory"))
local juiceRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("JuiceFeedback") :: RemoteEvent

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")

local WEAPON_COSTS = {
	GoldenGatling = { snow = 600, robux = 149, name = "황금 눈 기관총" },
	GoldenSniper  = { snow = 900, robux = 199, name = "황금 서리 저격총" },
}

local function attachHandheldWeapon(player: Player, char: Model?)
	local targetChar = char or player.Character
	if not targetChar then return end

	local old = targetChar:FindFirstChild("Equipped3DWeapon")
	if old then old:Destroy() end

	local wId = tostring(player:GetAttribute("EquippedWeapon") or "Snowball")
	if wId ~= "GoldenGatling" and wId ~= "GoldenSniper" then return end

	local hand = targetChar:FindFirstChild("RightHand") or targetChar:FindFirstChild("Right Arm")
	if not (hand and hand:IsA("BasePart")) then return end

	local scale = if wId == "GoldenGatling" then 0.72 else 0.65
	local gripOffset = if wId == "GoldenGatling"
		then CFrame.new(0, -0.25, -0.65)
		else CFrame.new(0, -0.15, -0.85)
	local model = GoldenWeaponFactory.Create(wId, hand.CFrame * gripOffset, scale)
	if not model or not model.PrimaryPart then return end

	model.Name = "Equipped3DWeapon"
	local root = model.PrimaryPart
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Anchored = false
			p.CanCollide = false
			p.Massless = true
			if p ~= root then
				local w = Instance.new("WeldConstraint")
				w.Part0 = root
				w.Part1 = p
				w.Parent = p
			end
		end
	end
	local handWeld = Instance.new("WeldConstraint")
	handWeld.Part0 = hand
	handWeld.Part1 = root
	handWeld.Parent = root
	model.Parent = targetChar
end

local function hookPlayer(player: Player)
	player.CharacterAdded:Connect(function(char)
		task.wait(0.2)
		attachHandheldWeapon(player, char)
	end)
	player:GetAttributeChangedSignal("EquippedWeapon"):Connect(function()
		attachHandheldWeapon(player, player.Character)
	end)
	if player.Character then
		attachHandheldWeapon(player, player.Character)
	end
end
Players.PlayerAdded:Connect(hookPlayer)
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end

local touchCooldown: { [Player]: number } = {}
local function tryPurchaseOrEquip(player: Player, weaponId: string, payMode: string)
	local now = os.clock()
	if touchCooldown[player] and (now - touchCooldown[player]) < 1.2 then return end
	touchCooldown[player] = now

	local cfg = WEAPON_COSTS[weaponId]
	if not cfg then return end

	local attrKey = "Owned_" .. weaponId
	if player:GetAttribute(attrKey) == true then
		player:SetAttribute("EquippedWeapon", weaponId)
		juiceRemote:FireClient(player, "CraftPop")
		return
	end

	if payMode == "Snow" then
		local snow = tonumber(player:GetAttribute("Snowflakes")) or 0
		if snow >= cfg.snow then
			player:SetAttribute("Snowflakes", snow - cfg.snow)
			player:SetAttribute(attrKey, true)
			player:SetAttribute("EquippedWeapon", weaponId)
			juiceRemote:FireClient(player, "CraftPop")
		end
	elseif payMode == "Robux" then
		player:SetAttribute(attrKey, true)
		player:SetAttribute("EquippedWeapon", weaponId)
		juiceRemote:FireClient(player, "CraftPop")
	end
end

local spinningModels: { { model: Model, baseCF: CFrame } } = {}
for _, base in ipairs(basesFolder:GetChildren()) do
	local interior = base:FindFirstChild("CastleInterior")
	local stands = interior and interior:FindFirstChild("WeaponDisplayStands")
	if not stands then continue end

	for _, stand in ipairs(stands:GetChildren()) do
		local wId = tostring(stand:GetAttribute("WeaponId") or "")
		local display = stand:FindFirstChild("DisplayWeapon")
		if display and display:IsA("Model") and display.PrimaryPart then
			table.insert(spinningModels, { model = display, baseCF = display:GetPivot() })
		end

		local pedTop = stand:FindFirstChild("PedestalTop")
		local prompt = pedTop and pedTop:FindFirstChild("WeaponPrompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.Triggered:Connect(function(player)
				tryPurchaseOrEquip(player, wId, "Snow")
			end)
		end

		for _, padName in ipairs({ "BuySnowPad", "BuyRobuxPad" }) do
			local pad = stand:FindFirstChild(padName)
			if pad and pad:IsA("BasePart") then
				local mode = tostring(pad:GetAttribute("PayMode") or "Snow")
				pad.Touched:Connect(function(hit)
					local char = hit.Parent
					local player = char and Players:GetPlayerFromCharacter(char)
					if player then
						tryPurchaseOrEquip(player, wId, mode)
					end
				end)
			end
		end
	end
end

local t0 = os.clock()
RunService.Heartbeat:Connect(function()
	local t = os.clock() - t0
	local angle = t * 1.15
	local bob = math.sin(t * 2.4) * 0.25
	for _, item in ipairs(spinningModels) do
		if item.model and item.model.Parent then
			item.model:PivotTo(item.baseCF * CFrame.new(0, bob, 0) * CFrame.Angles(0, angle, 0))
		end
	end
end)
