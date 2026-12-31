-- Order 8: 5-Tier Castle Flag Upgrade System
-- Lv.1 Nation Flag -> Lv.2 Gold Trim -> Lv.3 Star Crest -> Lv.4 Glowing Aurora -> Lv.5 Royal Crown Flag
-- Includes: smooth low-overhead wind-wave animation, permanent Victory Ribbons (never lost on defeat),
--           personal emblem selector + Design Contest Winner emblem slot, 100% reachable via free Snowflakes.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")
local remotes = ReplicatedStorage:WaitForChild("SnowDuckRemotes")
local flagRemote = remotes:WaitForChild("FlagUpgrade") :: RemoteFunction
local juiceRemote = remotes:FindFirstChild("JuiceFeedback")

local NATION_COLORS = {
	Duck    = { color = Color3.fromRGB(245, 197, 66),  label = "DUCK" },
	Bear    = { color = Color3.fromRGB(169, 116, 79),  label = "BEAR" },
	Cat     = { color = Color3.fromRGB(155, 126, 217), label = "CAT" },
	Penguin = { color = Color3.fromRGB(111, 183, 233), label = "PENGUIN" },
}

local FLAG_TIERS = {
	[1] = { name = "Lv.1 나라 깃발",         size = Vector3.new(4.6, 2.5, 0.24), poleH = 8.0,  snowCost = 0,    robuxCost = 0,   productId = 0 },
	[2] = { name = "Lv.2 금테두리 깃발",     size = Vector3.new(5.6, 3.1, 0.26), poleH = 9.0,  snowCost = 180,  robuxCost = 39,  productId = 0 },
	[3] = { name = "Lv.3 별 장식 깃발",      size = Vector3.new(6.6, 3.6, 0.28), poleH = 10.2, snowCost = 420,  robuxCost = 79,  productId = 0 },
	[4] = { name = "Lv.4 빛나는 오로라 깃발", size = Vector3.new(7.8, 4.2, 0.30), poleH = 11.4, snowCost = 780,  robuxCost = 129, productId = 0 },
	[5] = { name = "Lv.5 왕관 깃발",         size = Vector3.new(9.0, 4.8, 0.34), poleH = 12.8, snowCost = 1200, robuxCost = 199, productId = 0 },
}

local EMBLEMS = {
	Nation    = { name = "기본 나라 문양",       text = "NATION",     isContest = false, imageId = "" },
	Snowflake = { name = "눈꽃 문양",           text = "FROST",      isContest = false, imageId = "" },
	Shield    = { name = "수호 방패 문양",       text = "GUARD",      isContest = false, imageId = "" },
	StarCrest = { name = "북극성 문양",         text = "POLARIS",    isContest = false, imageId = "" },
	Contest1  = { name = "디자인 콘테스트 우승작", text = "CONTEST #1", isContest = true,  imageId = "" },
}

local GOLD_MAIN  = Color3.fromRGB(245, 197, 66)
local GOLD_DEEP  = Color3.fromRGB(196, 144, 30)
local NAVY       = Color3.fromRGB(28, 33, 56)
local WHITE      = Color3.fromRGB(255, 255, 255)
local RIBBON_COLORS = {
	Color3.fromRGB(245, 197, 66),
	Color3.fromRGB(118, 222, 255),
	Color3.fromRGB(246, 162, 192),
	Color3.fromRGB(164, 232, 182),
}

local factionFlags: { [string]: { level: number, ribbons: number, emblem: string } } = {
	Duck    = { level = 1, ribbons = 0, emblem = "Nation" },
	Bear    = { level = 1, ribbons = 0, emblem = "Nation" },
	Cat     = { level = 1, ribbons = 0, emblem = "Nation" },
	Penguin = { level = 1, ribbons = 0, emblem = "Nation" },
}

local animatedFlags: { { model: Model, pivotCF: CFrame, level: number, auroraPart: BasePart?, phaseOffset: number } } = {}

local function makePart(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do (p :: any)[k] = v end
	p.Parent = parent
	return p
end

local function rebuildFactionFlags(fId: string)
	local base = basesFolder:FindFirstChild("Base_" .. fId)
	local floor = base and base:FindFirstChild("BaseFloor")
	if not (base and floor and floor:IsA("BasePart")) then return end

	for _, c in ipairs(base:GetChildren()) do
		if c.Name == "FlagPole" or c.Name == "FactionFlag" or c.Name == "UpgradedFlags" then
			c:Destroy()
		end
	end
	for i = #animatedFlags, 1, -1 do
		if not (animatedFlags[i].model and animatedFlags[i].model.Parent) then
			table.remove(animatedFlags, i)
		end
	end

	local st = factionFlags[fId]
	local tier = FLAG_TIERS[st.level] or FLAG_TIERS[1]
	local nat = NATION_COLORS[fId] or NATION_COLORS.Duck
	local emb = EMBLEMS[st.emblem] or EMBLEMS.Nation
	local embText = if st.emblem == "Nation" then nat.label else emb.text

	local folder = Instance.new("Folder")
	folder.Name = "UpgradedFlags"
	folder.Parent = base

	local cf = floor.CFrame
	for idx, side in ipairs({ -1, 1 }) do
		local towerTopCF = cf * CFrame.new(side * 27.0, 41.8, -22.0)

		makePart({
			Name = "FlagPole",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(tier.poleH, 0.48, 0.48),
			CFrame = towerTopCF * CFrame.new(0, tier.poleH * 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
			Color = if st.level >= 2 then GOLD_DEEP else Color3.fromRGB(142, 102, 70),
			Material = if st.level >= 2 then Enum.Material.Metal else Enum.Material.WoodPlanks,
		}, folder)

		local topY = tier.poleH + 0.4
		if st.level >= 5 then
			makePart({ Name = "CrownBand", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.85, 2.3, 2.3), CFrame = towerTopCF * CFrame.new(0, topY + 0.4, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = GOLD_MAIN, Material = Enum.Material.Metal }, folder)
			for p = 1, 5 do
				local a = (p - 1) * (math.pi * 2 / 5)
				makePart({ Name = "CrownSpike_" .. p, Size = Vector3.new(0.42, 1.05, 0.42), CFrame = towerTopCF * CFrame.new(math.cos(a) * 0.92, topY + 1.15, math.sin(a) * 0.92), Color = GOLD_MAIN, Material = Enum.Material.Metal }, folder)
				makePart({ Name = "CrownGem_" .. p, Shape = Enum.PartType.Ball, Size = Vector3.new(0.38, 0.38, 0.38), CFrame = towerTopCF * CFrame.new(math.cos(a) * 0.92, topY + 1.75, math.sin(a) * 0.92), Color = Color3.fromRGB(118, 224, 255), Material = Enum.Material.Neon }, folder)
			end
		else
			makePart({ Name = "PoleFinial", Shape = Enum.PartType.Ball, Size = Vector3.new(1.0, 1.0, 1.0), CFrame = towerTopCF * CFrame.new(0, topY, 0), Color = if st.level >= 2 then GOLD_MAIN else nat.color, Material = if st.level >= 2 then Enum.Material.Metal else Enum.Material.SmoothPlastic }, folder)
		end

		local pivotCF = towerTopCF * CFrame.new(0, tier.poleH - tier.size.Y * 0.52, 0)
		local bannerModel = Instance.new("Model")
		bannerModel.Name = "FlagBanner_" .. idx
		bannerModel.Parent = folder

		local pivotPart = makePart({ Name = "FlagPivot", Size = Vector3.new(0.2, 0.2, 0.2), CFrame = pivotCF, Transparency = 1 }, bannerModel)
		bannerModel.PrimaryPart = pivotPart

		local clothCF = pivotCF * CFrame.new(tier.size.X * 0.5 + 0.2, 0, 0)
		local cloth = makePart({ Name = "FlagCloth", Size = tier.size, CFrame = clothCF, Color = nat.color, Material = if st.level >= 4 then Enum.Material.Neon else Enum.Material.Fabric }, bannerModel)

		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.LightInfluence = 0; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 36; sg.Parent = cloth
			local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold; lbl.TextColor3 = WHITE; lbl.TextStrokeColor3 = NAVY; lbl.TextStrokeTransparency = 0.15; lbl.TextScaled = true; lbl.Text = embText; lbl.Parent = sg
		end

		if st.level >= 2 then
			for _, ty in ipairs({ -tier.size.Y * 0.5, tier.size.Y * 0.5 }) do
				makePart({ Name = "GoldTrimH", Size = Vector3.new(tier.size.X + 0.3, 0.28, tier.size.Z + 0.14), CFrame = clothCF * CFrame.new(0, ty, 0), Color = GOLD_MAIN, Material = Enum.Material.Metal }, bannerModel)
			end
			makePart({ Name = "GoldTrimEnd", Size = Vector3.new(0.3, tier.size.Y + 0.3, tier.size.Z + 0.14), CFrame = clothCF * CFrame.new(tier.size.X * 0.5, 0, 0), Color = GOLD_MAIN, Material = Enum.Material.Metal }, bannerModel)
		end

		if st.level >= 3 then
			makePart({ Name = "StarCrestH", Size = Vector3.new(1.5, 0.34, tier.size.Z + 0.22), CFrame = clothCF * CFrame.new(tier.size.X * 0.32, 0, 0), Color = GOLD_MAIN, Material = Enum.Material.Neon }, bannerModel)
			makePart({ Name = "StarCrestV", Size = Vector3.new(0.34, 1.5, tier.size.Z + 0.22), CFrame = clothCF * CFrame.new(tier.size.X * 0.32, 0, 0), Color = GOLD_MAIN, Material = Enum.Material.Neon }, bannerModel)
		end

		local auroraPart: BasePart? = nil
		if st.level >= 4 then
			auroraPart = makePart({ Name = "AuroraGlowStrip", Size = Vector3.new(tier.size.X * 0.92, 0.55, tier.size.Z + 0.18), CFrame = clothCF * CFrame.new(0, -tier.size.Y * 0.28, 0), Color = Color3.fromRGB(124, 232, 255), Material = Enum.Material.Neon }, bannerModel)
			local spark = Instance.new("ParticleEmitter"); spark.Rate = if st.level >= 5 then 10 else 6; spark.Lifetime = NumberRange.new(0.8, 1.3); spark.Speed = NumberRange.new(1.5, 3.5); spark.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) }); spark.Color = ColorSequence.new(if st.level >= 5 then GOLD_MAIN else Color3.fromRGB(140, 236, 255)); spark.Parent = cloth
		end

		local visibleRibbons = math.min(st.ribbons, 12)
		for r = 1, visibleRibbons do
			local rx = 0.6 + (r - 1) * 0.55
			makePart({ Name = "VictoryRibbon_" .. r, Size = Vector3.new(0.30, 1.85 + (r % 2) * 0.45, 0.14), CFrame = pivotCF * CFrame.new(rx, -tier.size.Y * 0.5 - 1.05, 0), Color = RIBBON_COLORS[((r - 1) % #RIBBON_COLORS) + 1], Material = Enum.Material.SmoothPlastic }, bannerModel)
		end

		table.insert(animatedFlags, { model = bannerModel, pivotCF = pivotCF, level = st.level, auroraPart = auroraPart, phaseOffset = idx * 1.4 + (string.byte(fId, 1) or 0) * 0.3 })
	end
end

for fId in pairs(factionFlags) do rebuildFactionFlags(fId) end

local t0 = os.clock()
RunService.Heartbeat:Connect(function()
	local t = os.clock() - t0
	for _, item in ipairs(animatedFlags) do
		if item.model and item.model.Parent then
			local yaw = math.sin(t * 2.2 + item.phaseOffset) * math.rad(11)
			local roll = math.cos(t * 3.1 + item.phaseOffset) * math.rad(2.5)
			item.model:PivotTo(item.pivotCF * CFrame.Angles(0, yaw, roll))
			if item.auroraPart and item.auroraPart.Parent then
				local h = (0.48 + 0.16 * math.sin(t * 1.2 + item.phaseOffset)) % 1
				item.auroraPart.Color = Color3.fromHSV(h, 0.55, 1)
			end
		end
	end
end)

local addRibbonFn = Instance.new("BindableFunction")
addRibbonFn.Name = "AddVictoryRibbon"
addRibbonFn.OnInvoke = function(fId: string)
	if not factionFlags[fId] then return 0 end
	factionFlags[fId].ribbons += 1
	rebuildFactionFlags(fId)
	return factionFlags[fId].ribbons
end
addRibbonFn.Parent = script

flagRemote.OnServerInvoke = function(player: Player, action: string, param: string?)
	local fId = tostring(player:GetAttribute("FactionId") or "Duck")
	local st = factionFlags[fId]
	if not st then return { ok = false, message = "진영 정보를 찾을 수 없습니다." } end
	local snow = tonumber(player:GetAttribute("Snowflakes")) or 0

	local function snap(msg: string?)
		return { ok = true, message = msg, factionId = fId, snowflakes = tonumber(player:GetAttribute("Snowflakes")) or 0, level = st.level, ribbons = st.ribbons, emblem = st.emblem }
	end

	if action == "GetState" then return snap()
	elseif action == "UpgradeSnow" then
		if st.level >= 5 then return snap("이미 최고 단계(Lv.5 왕관 깃발)입니다.") end
		local nxt = FLAG_TIERS[st.level + 1]
		if snow < nxt.snowCost then return { ok = false, message = string.format("눈송이가 부족합니다 (%d / %d 필요)", snow, nxt.snowCost), snowflakes = snow, level = st.level, ribbons = st.ribbons, emblem = st.emblem } end
		player:SetAttribute("Snowflakes", snow - nxt.snowCost)
		st.level += 1
		rebuildFactionFlags(fId)
		if juiceRemote and juiceRemote:IsA("RemoteEvent") then juiceRemote:FireClient(player, "CraftPop") end
		return snap(nxt.name .. " 업그레이드 완료!")
	elseif action == "UpgradeRobux" then
		if st.level >= 5 then return snap("이미 최고 단계(Lv.5 왕관 깃발)입니다.") end
		local nxt = FLAG_TIERS[st.level + 1]
		if nxt.productId > 0 then
			pcall(function() MarketplaceService:PromptProductPurchase(player, nxt.productId) end)
			return snap("Robux 시간 단축 결제 창을 열었습니다.")
		end
		st.level += 1
		rebuildFactionFlags(fId)
		if juiceRemote and juiceRemote:IsA("RemoteEvent") then juiceRemote:FireClient(player, "CraftPop") end
		return snap(string.format("[테스트 단축 %d R$] %s 완료!", nxt.robuxCost, nxt.name))
	elseif action == "SetEmblem" then
		local eId = tostring(param or "Nation")
		if not EMBLEMS[eId] then return snap("알 수 없는 문양입니다.") end
		st.emblem = eId
		rebuildFactionFlags(fId)
		return snap(EMBLEMS[eId].name .. " 적용 완료!")
	end
	return snap()
end
