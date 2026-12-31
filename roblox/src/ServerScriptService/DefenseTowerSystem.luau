-- Castle Defense Tower System (Basic Slow / Medium Mid-Speed / Advanced Fast-Fire)
-- Supports free Snowflake progression + Robux DevProduct fast-track upgrade.

local Debris = game:GetService("Debris")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")
local arenaState = ReplicatedStorage:WaitForChild("ArenaState")
local phaseVal = arenaState:WaitForChild("Phase") :: StringValue
local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local upgradeRemote = remotes:WaitForChild("UpgradeTower") :: RemoteFunction

-- Replace with real Roblox Developer Product IDs after publishing the game
local DEV_PRODUCT_IDS = {
	[1] = 0, -- Basic Tower instant unlock (29 R$)
	[2] = 0, -- Medium Tower instant upgrade (79 R$)
	[3] = 0, -- Advanced Tower instant upgrade (199 R$)
}

local TIER_CONFIG = {
	[1] = {
		name = "기본 눈 타워",
		speedLabel = "저속 공격 (2.2초)",
		cooldown = 2.2,
		range = 75,
		snowCost = 100,
		robuxCost = 29,
		bodyColor = Color3.fromRGB(238, 245, 252),
		barrelColor = Color3.fromRGB(130, 175, 224),
		projColor = Color3.fromRGB(245, 250, 255),
		slowAmt = 3,
	},
	[2] = {
		name = "중간 얼음 타워",
		speedLabel = "중간 속도 (1.2초)",
		cooldown = 1.2,
		range = 90,
		snowCost = 300,
		robuxCost = 79,
		bodyColor = Color3.fromRGB(178, 224, 252),
		barrelColor = Color3.fromRGB(72, 168, 232),
		projColor = Color3.fromRGB(132, 224, 255),
		slowAmt = 4,
	},
	[3] = {
		name = "고급 황금 타워",
		speedLabel = "고속 연사 (0.55초)",
		cooldown = 0.55,
		range = 105,
		snowCost = 800,
		robuxCost = 199,
		bodyColor = Color3.fromRGB(252, 228, 148),
		barrelColor = Color3.fromRGB(224, 168, 36),
		projColor = Color3.fromRGB(255, 222, 92),
		slowAmt = 5,
	},
}

local SLOT_OFFSETS = {
	Left  = Vector3.new(-32.0, 15.0, -22.0),
	Right = Vector3.new(32.0, 15.0, -22.0),
}

local factionTowers: { [string]: { Left: number, Right: number } } = {
	Duck    = { Left = 1, Right = 0 },
	Bear    = { Left = 1, Right = 0 },
	Cat     = { Left = 1, Right = 0 },
	Penguin = { Left = 1, Right = 0 },
}

local turretModels: { [string]: { [string]: { model: Model, barrel: BasePart, mountPos: Vector3, lastShot: number } } } = {}

local function buildTurretModel(base: Instance, factionId: string, slotKey: string, tier: number)
	local floor = base:FindFirstChild("BaseFloor")
	local interior = base:FindFirstChild("CastleInterior")
	if not (floor and floor:IsA("BasePart") and interior) then return end

	local modelName = "DefenseTurret_" .. slotKey
	local old = interior:FindFirstChild(modelName)
	if old then old:Destroy() end

	turretModels[factionId] = turretModels[factionId] or {}
	if tier <= 0 then
		turretModels[factionId][slotKey] = nil
		return
	end

	local cfg = TIER_CONFIG[tier]
	local mountCF = floor.CFrame * CFrame.new(SLOT_OFFSETS[slotKey])

	local model = Instance.new("Model")
	model.Name = modelName
	model:SetAttribute("Tier", tier)
	model:SetAttribute("FactionId", factionId)
	model.Parent = interior

	local ped = Instance.new("Part")
	ped.Name = "Pedestal"
	ped.Anchored = true
	ped.Shape = Enum.PartType.Cylinder
	ped.Size = Vector3.new(1.4, 5.4, 5.4)
	ped.CFrame = mountCF * CFrame.new(0, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90))
	ped.Color = cfg.bodyColor
	ped.Material = if tier == 2 then Enum.Material.Ice else Enum.Material.SmoothPlastic
	ped.Parent = model

	local head = Instance.new("Part")
	head.Name = "TurretHead"
	head.Anchored = true
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(3.8, 3.8, 3.8)
	head.CFrame = mountCF * CFrame.new(0, 2.8, 0)
	head.Color = cfg.bodyColor
	head.Material = if tier == 3 then Enum.Material.Metal else Enum.Material.SmoothPlastic
	head.Parent = model

	local barrel = Instance.new("Part")
	barrel.Name = "TurretBarrel"
	barrel.Anchored = true
	barrel.CanCollide = false
	barrel.Size = Vector3.new(1.1, 1.1, if tier == 3 then 4.8 else 3.8)
	barrel.CFrame = mountCF * CFrame.new(0, 3.0, -2.0)
	barrel.Color = cfg.barrelColor
	barrel.Material = if tier >= 2 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	barrel.Parent = model

	if tier == 3 then
		local halo = Instance.new("Part")
		halo.Name = "GoldCrown"
		halo.Anchored = true
		halo.CanCollide = false
		halo.Shape = Enum.PartType.Cylinder
		halo.Size = Vector3.new(0.4, 4.6, 4.6)
		halo.CFrame = mountCF * CFrame.new(0, 4.9, 0) * CFrame.Angles(0, 0, math.rad(90))
		halo.Color = Color3.fromRGB(255, 214, 72)
		halo.Material = Enum.Material.Neon
		halo.Parent = model
	end

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(132, 28)
	bb.StudsOffset = Vector3.new(0, 3.4, 0)
	bb.MaxDistance = 85
	bb.Parent = head
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(28, 33, 56)
	lbl.BackgroundTransparency = 0.16
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.Text = string.format("Lv.%d %s", tier, cfg.name)
	lbl.Parent = bb
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = lbl

	turretModels[factionId][slotKey] = {
		model = model,
		barrel = barrel,
		mountPos = (mountCF * CFrame.new(0, 3.0, 0)).Position,
		lastShot = 0,
	}
end

for fId, slots in pairs(factionTowers) do
	local base = basesFolder:FindFirstChild("Base_" .. fId)
	if base then
		buildTurretModel(base, fId, "Left", slots.Left)
		buildTurretModel(base, fId, "Right", slots.Right)
	end
end

local function ensureSnowflakes(player: Player)
	if player:GetAttribute("Snowflakes") == nil then
		player:SetAttribute("Snowflakes", 450)
	end
end
Players.PlayerAdded:Connect(ensureSnowflakes)
for _, p in ipairs(Players:GetPlayers()) do ensureSnowflakes(p) end

local function fireTurretShot(turret: any, tier: number, targetPlayer: Player, targetHRP: BasePart)
	local cfg = TIER_CONFIG[tier]
	local origin = turret.mountPos
	local targetPos = targetHRP.Position
	local aimCF = CFrame.lookAt(origin, targetPos)
	turret.barrel.CFrame = aimCF * CFrame.new(0, 0, -2.0)

	local proj = Instance.new("Part")
	proj.Name = "TowerSnowball"
	proj.Shape = Enum.PartType.Ball
	proj.Size = Vector3.new(1.3, 1.3, 1.3)
	proj.Anchored = true
	proj.CanCollide = false
	proj.CanQuery = false
	proj.Material = if tier >= 2 then Enum.Material.Neon else Enum.Material.Snow
	proj.Color = cfg.projColor
	proj.CFrame = CFrame.new(origin + aimCF.LookVector * 2.5)
	proj.Parent = Workspace

	local dist = (targetPos - origin).Magnitude
	local flightTime = math.clamp(dist / 135, 0.12, 0.75)
	TweenService:Create(proj, TweenInfo.new(flightTime, Enum.EasingStyle.Linear), {
		CFrame = CFrame.new(targetPos),
	}):Play()
	Debris:AddItem(proj, flightTime + 0.08)

	task.delay(flightTime, function()
		if not (targetHRP and targetHRP.Parent) then return end
		if (targetHRP.Position - targetPos).Magnitude > 9 then return end
		local hum = targetHRP.Parent:FindFirstChildOfClass("Humanoid")
		if hum then
			local origSpeed = hum.WalkSpeed
			hum.WalkSpeed = math.max(12, origSpeed - cfg.slowAmt)
			task.delay(1.1, function()
				if hum and hum.Parent then
					hum.WalkSpeed = math.max(22, hum.WalkSpeed + cfg.slowAmt)
				end
			end)
		end
	end)
end

task.spawn(function()
	while true do
		task.wait(0.2)
		if phaseVal.Value ~= "War" then continue end
		local now = os.clock()

		for fId, slots in pairs(factionTowers) do
			for _, slotKey in ipairs({ "Left", "Right" }) do
				local tier = slots[slotKey]
				local turret = turretModels[fId] and turretModels[fId][slotKey]
				if tier <= 0 or not turret then continue end

				local cfg = TIER_CONFIG[tier]
				if (now - turret.lastShot) < cfg.cooldown then continue end

				local nearestPlayer: Player? = nil
				local nearestHRP: BasePart? = nil
				local bestDist = cfg.range
				for _, player in ipairs(Players:GetPlayers()) do
					if tostring(player:GetAttribute("FactionId")) == fId then continue end
					local char = player.Character
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					if hrp and hrp:IsA("BasePart") then
						local d = (hrp.Position - turret.mountPos).Magnitude
						if d <= bestDist then
							bestDist = d
							nearestPlayer = player
							nearestHRP = hrp
						end
					end
				end

				if nearestPlayer and nearestHRP then
					turret.lastShot = now
					fireTurretShot(turret, tier, nearestPlayer, nearestHRP)
				end
			end
		end
	end
end)

upgradeRemote.OnServerInvoke = function(player: Player, action: string, slotKey: string?)
	ensureSnowflakes(player)
	local fId = tostring(player:GetAttribute("FactionId") or "Duck")
	local slots = factionTowers[fId]
	if not slots then
		return { ok = false, message = "진영 정보를 찾을 수 없습니다." }
	end

	if action == "GetState" then
		return {
			ok = true,
			factionId = fId,
			snowflakes = tonumber(player:GetAttribute("Snowflakes")) or 0,
			slots = { Left = slots.Left, Right = slots.Right },
			tiers = TIER_CONFIG,
		}
	end

	if slotKey ~= "Left" and slotKey ~= "Right" then
		return { ok = false, message = "잘못된 타워 슬롯입니다." }
	end

	local curTier = slots[slotKey]
	if curTier >= 3 then
		return { ok = false, message = "이미 최고 단계(Lv.3 고급 타워)입니다." }
	end

	local nextTier = curTier + 1
	local nextCfg = TIER_CONFIG[nextTier]
	local base = basesFolder:FindFirstChild("Base_" .. fId)

	if action == "UpgradeSnow" then
		local snow = tonumber(player:GetAttribute("Snowflakes")) or 0
		if snow < nextCfg.snowCost then
			return {
				ok = false,
				message = string.format("눈송이가 부족합니다 (%d / %d 필요)", snow, nextCfg.snowCost),
				snowflakes = snow,
				slots = { Left = slots.Left, Right = slots.Right },
			}
		end
		player:SetAttribute("Snowflakes", snow - nextCfg.snowCost)
		slots[slotKey] = nextTier
		if base then buildTurretModel(base, fId, slotKey, nextTier) end
		return {
			ok = true,
			message = string.format("%s 업그레이드 완료! (%s)", nextCfg.name, nextCfg.speedLabel),
			snowflakes = snow - nextCfg.snowCost,
			slots = { Left = slots.Left, Right = slots.Right },
		}
	elseif action == "UpgradeRobux" then
		local productId = DEV_PRODUCT_IDS[nextTier] or 0
		if productId > 0 then
			pcall(function()
				MarketplaceService:PromptProductPurchase(player, productId)
			end)
			return {
				ok = true,
				pendingPurchase = true,
				message = "Robux 결제 창을 열었습니다.",
				snowflakes = tonumber(player:GetAttribute("Snowflakes")) or 0,
				slots = { Left = slots.Left, Right = slots.Right },
			}
		else
			slots[slotKey] = nextTier
			if base then buildTurretModel(base, fId, slotKey, nextTier) end
			return {
				ok = true,
				message = string.format("[테스트 결제 %d R$] %s 적용 완료!", nextCfg.robuxCost, nextCfg.name),
				snowflakes = tonumber(player:GetAttribute("Snowflakes")) or 0,
				slots = { Left = slots.Left, Right = slots.Right },
			}
		end
	end

	return { ok = false, message = "지원하지 않는 요청입니다." }
end
