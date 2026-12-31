-- Win-Based Leaderboard HUD (Daily / Weekly / Monthly / Yearly)
-- Follows docs/ROBLOX-UI-BENCHMARK.md & docs/UI-GUIDELINE.md: Deep Navy #1C2138, White #FFFFFF, Accent #5B7DB1, zero emoji.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local getLeaderboardRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("GetLeaderboard") :: RemoteFunction

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)
local ACCENT = Color3.fromRGB(91, 125, 177)
local SOFT   = Color3.fromRGB(238, 244, 252)
local MUTED  = Color3.fromRGB(108, 118, 144)

local GOLD   = Color3.fromRGB(212, 160, 36)
local SILVER = Color3.fromRGB(134, 148, 172)
local BRONZE = Color3.fromRGB(184, 122, 75)

local NATION_LABELS = {
	Duck = "오리국",
	Bear = "곰국",
	Cat = "고양이국",
	Penguin = "펭귄국",
}

local PERIODS = {
	{ id = "Daily",   label = "일간" },
	{ id = "Weekly",  label = "주간" },
	{ id = "Monthly", label = "월간" },
	{ id = "Yearly",  label = "연간" },
}

local gui = Instance.new("ScreenGui")
gui.Name = "LeaderboardHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 16
gui.Parent = playerGui

-- Left-Side Pill Button (cleanly below RetentionPanelsHUD UtilityPills)
local openBtn = Instance.new("TextButton")
openBtn.Name = "LeaderboardPill"
openBtn.AnchorPoint = Vector2.new(1, 0)
openBtn.Position = UDim2.new(1, -16, 0, 176)
openBtn.Size = UDim2.new(0, 124, 0, 44)
openBtn.BackgroundColor3 = NAVY
openBtn.BackgroundTransparency = 0.16
openBtn.TextColor3 = WHITE
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 14
openBtn.Text = "승리 랭킹"
openBtn.AutoButtonColor = false
openBtn.Parent = gui
local obCorner = Instance.new("UICorner"); obCorner.CornerRadius = UDim.new(0, 12); obCorner.Parent = openBtn
local obStroke = Instance.new("UIStroke"); obStroke.Color = ACCENT; obStroke.Transparency = 0.35; obStroke.Thickness = 1.5; obStroke.Parent = openBtn

local function bounceButton(btn: GuiObject)
	TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = btn.Size - UDim2.fromOffset(4, 2),
	}):Play()
	task.delay(0.08, function()
		TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = btn.Size + UDim2.fromOffset(4, 2),
		}):Play()
	end)
end

-- Modal Backdrop
local overlay = Instance.new("Frame")
overlay.Name = "LeaderboardOverlay"
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = NAVY
overlay.BackgroundTransparency = 0.45
overlay.Visible = false
overlay.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "LeaderboardPanel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(520, 480)
panel.BackgroundColor3 = WHITE
panel.Parent = overlay
local pCorner = Instance.new("UICorner"); pCorner.CornerRadius = UDim.new(0, 16); pCorner.Parent = panel
local pStroke = Instance.new("UIStroke"); pStroke.Color = NAVY; pStroke.Transparency = 0.85; pStroke.Thickness = 1.5; pStroke.Parent = panel

-- Header
local titleLbl = Instance.new("TextLabel")
titleLbl.Position = UDim2.fromOffset(24, 20)
titleLbl.Size = UDim2.fromOffset(320, 28)
titleLbl.BackgroundTransparency = 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 20
titleLbl.TextColor3 = NAVY
titleLbl.Text = "승리 리더보드"
titleLbl.Parent = panel

local subLbl = Instance.new("TextLabel")
subLbl.Position = UDim2.fromOffset(24, 48)
subLbl.Size = UDim2.fromOffset(360, 20)
subLbl.BackgroundTransparency = 1
subLbl.TextXAlignment = Enum.TextXAlignment.Left
subLbl.Font = Enum.Font.Gotham
subLbl.TextSize = 13
subLbl.TextColor3 = MUTED
subLbl.Text = "불러오는 중..."
subLbl.Parent = panel

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -18, 0, 18)
closeBtn.Size = UDim2.fromOffset(44, 44)
closeBtn.BackgroundColor3 = SOFT
closeBtn.TextColor3 = NAVY
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Text = "X"
closeBtn.AutoButtonColor = false
closeBtn.Parent = panel
local cbCorner = Instance.new("UICorner"); cbCorner.CornerRadius = UDim.new(0, 12); cbCorner.Parent = closeBtn

-- 4 Period Tabs (일간 / 주간 / 월간 / 연간)
local tabBar = Instance.new("Frame")
tabBar.Position = UDim2.fromOffset(24, 80)
tabBar.Size = UDim2.new(1, -48, 0, 44)
tabBar.BackgroundColor3 = SOFT
tabBar.Parent = panel
local tbCorner = Instance.new("UICorner"); tbCorner.CornerRadius = UDim.new(0, 12); tbCorner.Parent = tabBar

local tabButtons: { [string]: TextButton } = {}
local currentPeriod = "Daily"

for idx, pInfo in ipairs(PERIODS) do
	local tb = Instance.new("TextButton")
	tb.Name = "Tab_" .. pInfo.id
	tb.Position = UDim2.new((idx - 1) * 0.25, 4, 0, 4)
	tb.Size = UDim2.new(0.25, -8, 1, -8)
	tb.BackgroundColor3 = SOFT
	tb.TextColor3 = NAVY
	tb.Font = Enum.Font.GothamBold
	tb.TextSize = 14
	tb.Text = pInfo.label
	tb.AutoButtonColor = false
	tb.Parent = tabBar
	local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 9); tc.Parent = tb
	tabButtons[pInfo.id] = tb
end

-- Table Column Header
local colHeader = Instance.new("Frame")
colHeader.Position = UDim2.fromOffset(24, 134)
colHeader.Size = UDim2.new(1, -48, 0, 26)
colHeader.BackgroundTransparency = 1
colHeader.Parent = panel

local function makeColLabel(text: string, xScale: number, wScale: number, align: Enum.TextXAlignment)
	local l = Instance.new("TextLabel")
	l.Position = UDim2.fromScale(xScale, 0)
	l.Size = UDim2.fromScale(wScale, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextSize = 12
	l.TextColor3 = MUTED
	l.TextXAlignment = align
	l.Text = text
	l.Parent = colHeader
end
makeColLabel("순위", 0.02, 0.14, Enum.TextXAlignment.Left)
makeColLabel("플레이어", 0.18, 0.44, Enum.TextXAlignment.Left)
makeColLabel("나라", 0.62, 0.20, Enum.TextXAlignment.Center)
makeColLabel("승리", 0.82, 0.16, Enum.TextXAlignment.Right)

-- Scrollable Rank List
local listFrame = Instance.new("ScrollingFrame")
listFrame.Name = "RankList"
listFrame.Position = UDim2.fromOffset(24, 164)
listFrame.Size = UDim2.new(1, -48, 0, 234)
listFrame.BackgroundTransparency = 1
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 5
listFrame.ScrollBarImageColor3 = ACCENT
listFrame.CanvasSize = UDim2.fromOffset(0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.Parent = panel

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = listFrame

-- Footer: My Rank & Sync Status
local footer = Instance.new("Frame")
footer.Position = UDim2.new(0, 24, 1, -68)
footer.Size = UDim2.new(1, -48, 0, 48)
footer.BackgroundColor3 = NAVY
footer.Parent = panel
local fCorner = Instance.new("UICorner"); fCorner.CornerRadius = UDim.new(0, 12); fCorner.Parent = footer

local myRankLbl = Instance.new("TextLabel")
myRankLbl.Position = UDim2.fromOffset(16, 6)
myRankLbl.Size = UDim2.new(1, -32, 0, 20)
myRankLbl.BackgroundTransparency = 1
myRankLbl.TextXAlignment = Enum.TextXAlignment.Left
myRankLbl.Font = Enum.Font.GothamBold
myRankLbl.TextSize = 14
myRankLbl.TextColor3 = WHITE
myRankLbl.Text = "내 기록: 집계 중..."
myRankLbl.Parent = footer

local statusLbl = Instance.new("TextLabel")
statusLbl.Position = UDim2.fromOffset(16, 26)
statusLbl.Size = UDim2.new(1, -32, 0, 16)
statusLbl.BackgroundTransparency = 1
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextColor3 = Color3.fromRGB(190, 206, 232)
statusLbl.Text = ""
statusLbl.Parent = footer

local function styleTabs(activeId: string)
	for id, btn in pairs(tabButtons) do
		local isActive = (id == activeId)
		btn.BackgroundColor3 = if isActive then ACCENT else SOFT
		btn.TextColor3 = if isActive then WHITE else NAVY
	end
end

local function clearRows()
	for _, child in ipairs(listFrame:GetChildren()) do
		if child:IsA("Frame") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
end

local function renderPeriod(periodId: string)
	currentPeriod = periodId
	styleTabs(periodId)
	subLbl.Text = "랭킹 불러오는 중..."
	clearRows()

	local ok, data = pcall(function()
		return getLeaderboardRemote:InvokeServer(periodId)
	end)
	if not ok or type(data) ~= "table" then
		subLbl.Text = "랭킹을 불러오지 못했습니다"
		return
	end

	subLbl.Text = tostring(data.bucketLabel or "") .. " 승리 기준 TOP 10"
	local entries = data.entries or {}
	if #entries == 0 then
		local empty = Instance.new("TextLabel")
		empty.Size = UDim2.new(1, 0, 0, 60)
		empty.BackgroundTransparency = 1
		empty.Font = Enum.Font.Gotham
		empty.TextSize = 14
		empty.TextColor3 = MUTED
		empty.Text = "아직 기록된 승리 랭커가 없습니다."
		empty.Parent = listFrame
	else
		for idx, item in ipairs(entries) do
			local isMe = (item.userId == player.UserId)
			local row = Instance.new("Frame")
			row.Name = "Row_" .. idx
			row.LayoutOrder = idx
			row.Size = UDim2.new(1, -6, 0, 42)
			row.BackgroundColor3 = if isMe then Color3.fromRGB(224, 236, 252) else SOFT
			row.Parent = listFrame
			local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 10); rc.Parent = row

			local badge = Instance.new("TextLabel")
			badge.AnchorPoint = Vector2.new(0, 0.5)
			badge.Position = UDim2.new(0.02, 0, 0.5, 0)
			badge.Size = UDim2.fromOffset(30, 26)
			badge.Font = Enum.Font.GothamBold
			badge.TextSize = 13
			badge.Text = tostring(item.rank)
			if item.rank == 1 then
				badge.BackgroundColor3 = GOLD
				badge.TextColor3 = WHITE
			elseif item.rank == 2 then
				badge.BackgroundColor3 = SILVER
				badge.TextColor3 = WHITE
			elseif item.rank == 3 then
				badge.BackgroundColor3 = BRONZE
				badge.TextColor3 = WHITE
			else
				badge.BackgroundColor3 = WHITE
				badge.TextColor3 = NAVY
			end
			badge.Parent = row
			local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = badge

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Position = UDim2.fromScale(0.18, 0)
			nameLbl.Size = UDim2.fromScale(0.44, 1)
			nameLbl.BackgroundTransparency = 1
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.Font = if isMe or item.rank <= 3 then Enum.Font.GothamBold else Enum.Font.Gotham
			nameLbl.TextSize = 14
			nameLbl.TextColor3 = NAVY
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.Text = tostring(item.name) .. (if isMe then " (나)" else "")
			nameLbl.Parent = row

			local natLbl = Instance.new("TextLabel")
			natLbl.Position = UDim2.fromScale(0.62, 0)
			natLbl.Size = UDim2.fromScale(0.20, 1)
			natLbl.BackgroundTransparency = 1
			natLbl.TextXAlignment = Enum.TextXAlignment.Center
			natLbl.Font = Enum.Font.Gotham
			natLbl.TextSize = 12
			natLbl.TextColor3 = MUTED
			natLbl.Text = NATION_LABELS[tostring(item.nation)] or "-"
			natLbl.Parent = row

			local winLbl = Instance.new("TextLabel")
			winLbl.Position = UDim2.fromScale(0.82, 0)
			winLbl.Size = UDim2.fromScale(0.15, 1)
			winLbl.BackgroundTransparency = 1
			winLbl.TextXAlignment = Enum.TextXAlignment.Right
			winLbl.Font = Enum.Font.GothamBold
			winLbl.TextSize = 14
			winLbl.TextColor3 = ACCENT
			winLbl.Text = tostring(item.wins) .. "승"
			winLbl.Parent = row
		end
	end

	local rankText = if data.myRank then (tostring(data.myRank) .. "위") else "순위권 외"
	myRankLbl.Text = string.format("내 %s 기록: %s · %d승", tostring(data.periodLabel or ""), rankText, tonumber(data.myWins) or 0)
	statusLbl.Text = if data.isLocalPreview
		then "로컬 테스트 미리보기 · Roblox 게시 후 실시간 글로벌 랭킹 연동"
		else "글로벌 OrderedDataStore 실시간 연동 (KST 기준 자동 초기화)"
end

for _, pInfo in ipairs(PERIODS) do
	tabButtons[pInfo.id].MouseButton1Click:Connect(function()
		renderPeriod(pInfo.id)
	end)
end

openBtn.MouseButton1Click:Connect(function()
	bounceButton(openBtn)
	overlay.Visible = not overlay.Visible
	if overlay.Visible then
		renderPeriod(currentPeriod)
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	overlay.Visible = false
end)
