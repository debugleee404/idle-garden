-- Server-Authoritative Character HP (100 HP), Cozy Snow-Freeze KO (3s), Home-Base-Only Healing, and +20 Score on KO
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")
local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local hitRemote = remotes:WaitForChild("HitFeedback") :: RemoteEvent
local juiceRemote = remotes:FindFirstChild("JuiceFeedback")

local MAX_HP = 100
local FREEZE_KO_SECONDS = 3.0
local KO_SCORE_REWARD = 20
local KO_SNOW_REWARD = 15

local overheadHideNonce: { [Player]: number } = {}

local function ensureScoreStat(player: Player)
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = player
	end
	local koVal = ls:FindFirstChild("KO")
	if not koVal then
		koVal = Instance.new("IntValue")
		koVal.Name = "KO"
		koVal.Value = tonumber(player:GetAttribute("Kills")) or 0
		koVal.Parent = ls
	end
	return koVal :: IntValue
end

local function initPlayerHP(player: Player)
	player:SetAttribute("MaxHP", MAX_HP)
	player:SetAttribute("HP", MAX_HP)
	player:SetAttribute("IsFrozenKO", false)
	player:SetAttribute("HealRate", 0)
	if player:GetAttribute("Kills") == nil then
		player:SetAttribute("Kills", 0)
	end
	ensureScoreStat(player)
end

Players.PlayerAdded:Connect(function(player)
	initPlayerHP(player)
	player.CharacterAdded:Connect(function(char)
		local hum = char:WaitForChild("Humanoid", 5)
		if hum and hum:IsA("Humanoid") then
			hum.MaxHealth = MAX_HP
			hum.Health = MAX_HP
		end
		player:SetAttribute("HP", MAX_HP)
		player:SetAttribute("IsFrozenKO", false)
	end)
end)
Players.PlayerRemoving:Connect(function(p) overheadHideNonce[p] = nil end)
for _, p in ipairs(Players:GetPlayers()) do initPlayerHP(p) end

local function showOverheadHP(victim: Player, hp: number)
	local char = victim.Character
	local head = char and char:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then return end

	local bb = head:FindFirstChild("OverheadHPBar") :: BillboardGui
	if not bb then
		bb = Instance.new("BillboardGui")
		bb.Name = "OverheadHPBar"
		bb.Size = UDim2.fromOffset(88, 16)
		bb.StudsOffset = Vector3.new(0, 2.4, 0)
		bb.MaxDistance = 90
		bb.Parent = head

		local bg = Instance.new("Frame")
		bg.Name = "BG"
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(28, 33, 56)
		bg.BackgroundTransparency = 0.15
		bg.Parent = bb
		local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bg

		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Position = UDim2.fromOffset(2, 2)
		fill.Size = UDim2.new(1, -4, 1, -4)
		fill.BackgroundColor3 = Color3.fromRGB(46, 158, 91)
		fill.Parent = bg
		local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill
	end

	bb.Enabled = true
	local ratio = math.clamp(hp / MAX_HP, 0, 1)
	local fill = bb:FindFirstChild("BG") and bb.BG:FindFirstChild("Fill")
	if fill and fill:IsA("Frame") then
		fill.Size = UDim2.new(ratio, -4, 1, -4)
		fill.BackgroundColor3 = if ratio >= 0.7 then Color3.fromRGB(46, 158, 91)
			elseif ratio >= 0.3 then Color3.fromRGB(245, 197, 66)
			else Color3.fromRGB(224, 90, 71)
	end

	local nonce = (overheadHideNonce[victim] or 0) + 1
	overheadHideNonce[victim] = nonce
	task.delay(3.0, function()
		if overheadHideNonce[victim] == nonce and bb and bb.Parent then
			bb.Enabled = false
		end
	end)
end

local function triggerFreezeKO(victim: Player, attacker: Player?, attackerFaction: string)
	if victim:GetAttribute("IsFrozenKO") == true then return end
	victim:SetAttribute("IsFrozenKO", true)
	victim:SetAttribute("HP", 0)

	local atkBase = basesFolder:FindFirstChild("Base_" .. attackerFaction)
	if atkBase then
		atkBase:SetAttribute("Score", (atkBase:GetAttribute("Score") or 0) + KO_SCORE_REWARD)
	end
	if attacker then
		attacker:SetAttribute("Score", (attacker:GetAttribute("Score") or 0) + KO_SCORE_REWARD)
		attacker:SetAttribute("Snowflakes", (attacker:GetAttribute("Snowflakes") or 0) + KO_SNOW_REWARD)
		local newKills = (tonumber(attacker:GetAttribute("Kills")) or 0) + 1
		attacker:SetAttribute("Kills", newKills)
		ensureScoreStat(attacker).Value = newKills

		local char = victim.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		hitRemote:FireClient(attacker, if hrp and hrp:IsA("BasePart") then hrp.Position else Vector3.zero, "FreezeKO", KO_SCORE_REWARD)
	end

	local char = victim.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local savedWalk = hum and hum.WalkSpeed or 22
	local savedJump = hum and hum.JumpPower or 54

	local cube: Part? = nil
	if hrp and hrp:IsA("BasePart") and hum then
		hum.WalkSpeed = 0
		hum.JumpPower = 0
		hrp.Anchored = true

		cube = Instance.new("Part")
		cube.Name = "FreezeKOCube"
		cube.Size = Vector3.new(5.2, 6.4, 5.2)
		cube.CFrame = hrp.CFrame
		cube.Anchored = true
		cube.CanCollide = false
		cube.CanQuery = false
		cube.Color = Color3.fromRGB(132, 220, 255)
		cube.Material = Enum.Material.Glass
		cube.Transparency = 0.34
		cube.Reflectance = 0.35
		cube.Parent = Workspace

		TweenService:Create(cube, TweenInfo.new(FREEZE_KO_SECONDS, Enum.EasingStyle.Linear), {
			CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(360), 0),
		}):Play()
	end

	task.delay(FREEZE_KO_SECONDS, function()
		if cube and cube.Parent then cube:Destroy() end
		if not victim.Parent then return end

		victim:SetAttribute("HP", MAX_HP)
		victim:SetAttribute("IsFrozenKO", false)
		local curAmmo = tonumber(victim:GetAttribute("SnowAmmo")) or 10
		victim:SetAttribute("SnowAmmo", math.max(3, math.floor(curAmmo * 0.5)))

		local curChar = victim.Character
		local curHRP = curChar and curChar:FindFirstChild("HumanoidRootPart")
		local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
		if curHRP and curHRP:IsA("BasePart") then
			curHRP.Anchored = false
			local fId = tostring(victim:GetAttribute("FactionId") or "Duck")
			local base = basesFolder:FindFirstChild("Base_" .. fId)
			local sp = base and base:FindFirstChild("Spawn_" .. fId)
			if sp and sp:IsA("BasePart") and curChar then
				curChar:PivotTo(sp.CFrame + Vector3.new(0, 3.5, 0))
			end
		end
		if curHum then
			curHum.Health = MAX_HP
			curHum.WalkSpeed = savedWalk
			curHum.JumpPower = savedJump
		end
	end)
end

local applyDmgFn = Instance.new("BindableFunction")
applyDmgFn.Name = "ApplyDamage"
applyDmgFn.OnInvoke = function(attacker: Player?, attackerFaction: string, victim: Player, amount: number): string
	if not (victim and victim:IsA("Player")) then return "Invalid" end
	if victim:GetAttribute("IsFrozenKO") == true then return "AlreadyFrozen" end
	local victimFaction = tostring(victim:GetAttribute("FactionId") or "")
	if attackerFaction ~= "" and attackerFaction == victimFaction then return "FriendlyIgnored" end

	local curHP = tonumber(victim:GetAttribute("HP")) or MAX_HP
	local newHP = math.max(0, curHP - math.max(1, math.floor(amount)))
	victim:SetAttribute("HP", newHP)

	local char = victim.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.Health = math.max(1, newHP) end

	showOverheadHP(victim, newHP)
	if juiceRemote and juiceRemote:IsA("RemoteEvent") then
		juiceRemote:FireClient(victim, "PlayerHit")
	end

	if newHP <= 0 then
		triggerFreezeKO(victim, attacker, attackerFaction)
		return "FreezeKO"
	end
	return "PlayerHit"
end
applyDmgFn.Parent = script

-- HOME-BASE-ONLY Healing Loop (Own Castle Courtyard +15/s, Own Castle Bench +25/s; NO field/underground regen!)
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, player in ipairs(Players:GetPlayers()) do
			if player:GetAttribute("IsFrozenKO") == true then
				player:SetAttribute("HealRate", 0)
				continue
			end
			local curHP = tonumber(player:GetAttribute("HP")) or MAX_HP
			if curHP >= MAX_HP then
				player:SetAttribute("HealRate", 0)
				continue
			end

			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not (hrp and hrp:IsA("BasePart") and hum) then continue end

			local fId = tostring(player:GetAttribute("FactionId") or "")
			local base = basesFolder:FindFirstChild("Base_" .. fId)
			local floor = base and base:FindFirstChild("BaseFloor")
			local healPerSec = 0

			if floor and floor:IsA("BasePart") then
				local rel = floor.CFrame:PointToObjectSpace(hrp.Position)
				local insideOwnHomeBase = (math.abs(rel.X) <= 36.5 and rel.Z >= -22.5 and rel.Z <= 32.5 and rel.Y >= -2 and rel.Y <= 24)
				if insideOwnHomeBase then
					if hum.SeatPart and hum.SeatPart.Name == "CozyBench" then
						healPerSec = 25
					else
						healPerSec = 15
					end
				end
			end

			player:SetAttribute("HealRate", healPerSec)
			if healPerSec > 0 then
				local nextHP = math.min(MAX_HP, curHP + healPerSec * 0.5)
				player:SetAttribute("HP", nextHP)
				hum.Health = math.max(1, nextHP)
			end
		end
	end
end)
