-- Snow Backpack Expansion (10 -> 30) & Golden Weapons (GoldenGatling / GoldenSniper) Shop System
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local shopRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("EquipmentShop") :: RemoteFunction

local BAG_TIERS = {
	[1] = { name = "기본 눈 주머니", cap = 10, snowCost = 0,    robuxCost = 0,   productId = 0 },
	[2] = { name = "큰 눈 주머니",   cap = 15, snowCost = 150,  robuxCost = 0,   productId = 0 },
	[3] = { name = "대용량 눈 배낭", cap = 20, snowCost = 350,  robuxCost = 0,   productId = 0 },
	[4] = { name = "서리 팩",       cap = 25, snowCost = 650,  robuxCost = 79,  productId = 0 },
	[5] = { name = "황금 눈 배낭",   cap = 30, snowCost = 1100, robuxCost = 149, productId = 0 },
}

local WEAPONS = {
	Snowball = {
		name = "기본 눈덩이",
		desc = "균형 잡힌 기본 투척 (연사 0.25초 · 사거리 120)",
		snowCost = 0,
		robuxCost = 0,
		productId = 0,
	},
	GoldenGatling = {
		name = "황금 눈 기관총",
		desc = "0.10초 초고속 황금 연사 · 근중거리 제압",
		snowCost = 600,
		robuxCost = 149,
		productId = 0,
	},
	GoldenSniper = {
		name = "황금 서리 저격총",
		desc = "장거리 155 직선 저격 · 얼음 2단계 동시 파괴",
		snowCost = 900,
		robuxCost = 199,
		productId = 0,
	},
}

local playerState: { [Player]: { bagLv: number, unlocked: { [string]: boolean }, equipped: string } } = {}

local function ensurePlayer(player: Player)
	if not playerState[player] then
		playerState[player] = {
			bagLv = 1,
			unlocked = { Snowball = true, GoldenGatling = false, GoldenSniper = false },
			equipped = "Snowball",
		}
	end
	if player:GetAttribute("Snowflakes") == nil then
		player:SetAttribute("Snowflakes", 450)
	end
	if player:GetAttribute("EquippedWeapon") == nil then
		player:SetAttribute("EquippedWeapon", "Snowball")
	end
	return playerState[player]
end

Players.PlayerAdded:Connect(ensurePlayer)
Players.PlayerRemoving:Connect(function(p) playerState[p] = nil end)
for _, p in ipairs(Players:GetPlayers()) do ensurePlayer(p) end

local function makeSnapshot(player: Player, msg: string?)
	local st = ensurePlayer(player)
	return {
		ok = true,
		message = msg,
		snowflakes = tonumber(player:GetAttribute("Snowflakes")) or 0,
		bagLv = st.bagLv,
		maxAmmo = BAG_TIERS[st.bagLv].cap,
		unlocked = table.clone(st.unlocked),
		equipped = st.equipped,
	}
end

shopRemote.OnServerInvoke = function(player: Player, action: string, param: string?)
	local st = ensurePlayer(player)
	local snow = tonumber(player:GetAttribute("Snowflakes")) or 0

	if action == "GetState" then
		return makeSnapshot(player)
	elseif action == "UpgradeBagSnow" then
		if st.bagLv >= 5 then
			return { ok = false, message = "이미 최대 배낭(30발)입니다.", snowflakes = snow, bagLv = st.bagLv, maxAmmo = 30, unlocked = st.unlocked, equipped = st.equipped }
		end
		local nxt = BAG_TIERS[st.bagLv + 1]
		if snow < nxt.snowCost then
			return { ok = false, message = string.format("눈송이가 부족합니다 (%d / %d 필요)", snow, nxt.snowCost), snowflakes = snow, bagLv = st.bagLv, maxAmmo = BAG_TIERS[st.bagLv].cap, unlocked = st.unlocked, equipped = st.equipped }
		end
		player:SetAttribute("Snowflakes", snow - nxt.snowCost)
		st.bagLv += 1
		player:SetAttribute("MaxSnowAmmo", nxt.cap)
		player:SetAttribute("SnowAmmo", nxt.cap)
		return makeSnapshot(player, string.format("%s 업그레이드 완료! (최대 %d발)", nxt.name, nxt.cap))
	elseif action == "UpgradeBagRobux" then
		if st.bagLv >= 5 then
			return { ok = false, message = "이미 최대 배낭(30발)입니다.", snowflakes = snow, bagLv = st.bagLv, maxAmmo = 30, unlocked = st.unlocked, equipped = st.equipped }
		end
		local nxt = BAG_TIERS[st.bagLv + 1]
		if nxt.robuxCost <= 0 then
			return { ok = false, message = "이 단계는 눈송이로 무료 업그레이드 가능합니다.", snowflakes = snow, bagLv = st.bagLv, maxAmmo = BAG_TIERS[st.bagLv].cap, unlocked = st.unlocked, equipped = st.equipped }
		end
		if nxt.productId > 0 then
			pcall(function() MarketplaceService:PromptProductPurchase(player, nxt.productId) end)
			return makeSnapshot(player, "Robux 결제 창을 열었습니다.")
		end
		st.bagLv += 1
		player:SetAttribute("MaxSnowAmmo", nxt.cap)
		player:SetAttribute("SnowAmmo", nxt.cap)
		return makeSnapshot(player, string.format("[테스트 결제 %d R$] %s (%d발) 적용!", nxt.robuxCost, nxt.name, nxt.cap))
	elseif action == "UnlockWeaponSnow" then
		local wId = tostring(param or "")
		local cfg = WEAPONS[wId]
		if not cfg then return { ok = false, message = "알 수 없는 무기입니다." } end
		if st.unlocked[wId] then
			st.equipped = wId
			player:SetAttribute("EquippedWeapon", wId)
			return makeSnapshot(player, cfg.name .. " 장착 완료!")
		end
		if snow < cfg.snowCost then
			return { ok = false, message = string.format("눈송이가 부족합니다 (%d / %d 필요)", snow, cfg.snowCost), snowflakes = snow, bagLv = st.bagLv, maxAmmo = BAG_TIERS[st.bagLv].cap, unlocked = st.unlocked, equipped = st.equipped }
		end
		player:SetAttribute("Snowflakes", snow - cfg.snowCost)
		st.unlocked[wId] = true
		st.equipped = wId
		player:SetAttribute("EquippedWeapon", wId)
		return makeSnapshot(player, cfg.name .. " 해금 및 장착 완료!")
	elseif action == "UnlockWeaponRobux" then
		local wId = tostring(param or "")
		local cfg = WEAPONS[wId]
		if not cfg then return { ok = false, message = "알 수 없는 무기입니다." } end
		if cfg.productId > 0 then
			pcall(function() MarketplaceService:PromptProductPurchase(player, cfg.productId) end)
			return makeSnapshot(player, "Robux 결제 창을 열었습니다.")
		end
		st.unlocked[wId] = true
		st.equipped = wId
		player:SetAttribute("EquippedWeapon", wId)
		return makeSnapshot(player, string.format("[테스트 결제 %d R$] %s 해금 및 장착!", cfg.robuxCost, cfg.name))
	elseif action == "EquipWeapon" then
		local wId = tostring(param or "")
		local cfg = WEAPONS[wId]
		if not (cfg and st.unlocked[wId]) then
			return { ok = false, message = "먼저 무기를 해금해 주세요.", snowflakes = snow, bagLv = st.bagLv, maxAmmo = BAG_TIERS[st.bagLv].cap, unlocked = st.unlocked, equipped = st.equipped }
		end
		st.equipped = wId
		player:SetAttribute("EquippedWeapon", wId)
		return makeSnapshot(player, cfg.name .. " 장착 완료!")
	end

	return { ok = false, message = "지원하지 않는 요청입니다." }
end
