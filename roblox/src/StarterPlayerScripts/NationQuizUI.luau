-- StarterPlayerScripts.NationQuizUI
-- Stage 6: 3-Question Personality Quiz -> Assigns Duck / Bear / Cat / Penguin Nation

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local selectNationRemote = ReplicatedStorage:WaitForChild("SnowDuckRemotes"):WaitForChild("SelectNation")

local WHITE  = Color3.fromRGB(255, 255, 255)
local NAVY   = Color3.fromRGB(28, 33, 56)
local ACCENT = Color3.fromRGB(91, 125, 177)
local SOFT   = Color3.fromRGB(238, 244, 252)

local QUESTIONS = {
	{
		q = "1/3. 눈이 오는 아침, 가장 먼저 하고 싶은 일은?",
		opts = {
			{ text = "눈오리를 빠르게 잔뜩 찍어두기", nation = "Duck" },
			{ text = "무너지지 않는 튼튼한 성벽 쌓기", nation = "Bear" },
			{ text = "상대 성을 노려 정확히 한 방 쏘기", nation = "Cat" },
			{ text = "희귀한 틀과 반짝이는 얼음 모으기", nation = "Penguin" },
		},
	},
	{
		q = "2/3. 내가 좋아하는 겨울 성의 분위기는?",
		opts = {
			{ text = "노란 햇살과 연못이 있는 밝은 성", nation = "Duck" },
			{ text = "포근한 갈색 통나무 산장 성", nation = "Bear" },
			{ text = "아기자기한 보라색 지붕과 골목 성", nation = "Cat" },
			{ text = "하늘색 얼음과 오로라가 빛나는 성", nation = "Penguin" },
		},
	},
	{
		q = "3/3. 주말 눈싸움 전쟁에서 나의 역할은?",
		opts = {
			{ text = "빠른 제작 속도로 물량전 주도", nation = "Duck" },
			{ text = "높은 내구도로 끝까지 방어전", nation = "Bear" },
			{ text = "높은 명중률로 핵심 타격 기습전", nation = "Cat" },
			{ text = "천천히 녹는 얼음으로 장기전 우세", nation = "Penguin" },
		},
	},
}

local NATION_INFO = {
	Duck    = { name = "오리국 (노랑)",   trait = "제작 속도 +20% · 물량전 특화" },
	Bear    = { name = "곰국 (갈색)",     trait = "성 내구도 +30% · 방어전 특화" },
	Cat     = { name = "고양이국 (보라)", trait = "명중·회피 +15% · 기습전 특화" },
	Penguin = { name = "펭귄국 (하늘)",   trait = "희귀 확률 +10% · 얼음 녹는 속도 40% 감소" },
}

local gui = Instance.new("ScreenGui")
gui.Name = "NationQuizUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 25
gui.Parent = playerGui

local openBtn = Instance.new("TextButton")
openBtn.Position = UDim2.new(0, 24, 0, 288)
openBtn.Size = UDim2.new(0, 124, 0, 38)
openBtn.BackgroundColor3 = WHITE
openBtn.BackgroundTransparency = 0.08
openBtn.TextColor3 = NAVY
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 14
openBtn.Text = "나라 선택"
openBtn.AutoButtonColor = false
openBtn.Parent = gui
local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(0, 12); oc.Parent = openBtn
local os2 = Instance.new("UIStroke"); os2.Color = NAVY; os2.Transparency = 0.85; os2.Thickness = 1; os2.Parent = openBtn

local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = NAVY
overlay.BackgroundTransparency = 0.5
overlay.BorderSizePixel = 0
overlay.Visible = false
overlay.Parent = gui

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.Size = UDim2.new(0, 460, 0, 340)
panel.BackgroundColor3 = WHITE
panel.BorderSizePixel = 0
panel.Parent = overlay
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 24); pc.Parent = panel

local title = Instance.new("TextLabel")
title.Position = UDim2.new(0, 24, 0, 24)
title.Size = UDim2.new(1, -96, 0, 28)
title.BackgroundTransparency = 1
title.TextColor3 = NAVY
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -24, 0, 20)
closeBtn.Size = UDim2.new(0, 60, 0, 32)
closeBtn.BackgroundColor3 = SOFT
closeBtn.TextColor3 = NAVY
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Text = "닫기"
closeBtn.Parent = panel
local cbc = Instance.new("UICorner"); cbc.CornerRadius = UDim.new(0, 10); cbc.Parent = closeBtn
closeBtn.MouseButton1Click:Connect(function() overlay.Visible = false end)

local body = Instance.new("Frame")
body.Position = UDim2.new(0, 24, 0, 68)
body.Size = UDim2.new(1, -48, 1, -92)
body.BackgroundTransparency = 1
body.Parent = panel

local step = 1
local scores = { Duck = 0, Bear = 0, Cat = 0, Penguin = 0 }

local function renderStep()
	body:ClearAllChildren()
	if step <= #QUESTIONS then
		local item = QUESTIONS[step]
		title.Text = item.q
		for i, opt in ipairs(item.opts) do
			local b = Instance.new("TextButton")
			b.Position = UDim2.new(0, 0, 0, (i - 1) * 56)
			b.Size = UDim2.new(1, 0, 0, 46)
			b.BackgroundColor3 = SOFT
			b.TextColor3 = NAVY
			b.Font = Enum.Font.GothamBold
			b.TextSize = 14
			b.Text = opt.text
			b.AutoButtonColor = false
			b.Parent = body
			local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 12); bc.Parent = b
			b.MouseButton1Click:Connect(function()
				scores[opt.nation] += 1
				step += 1
				renderStep()
			end)
		end
	else
		local best = "Duck"
		for _, id in ipairs({ "Duck", "Bear", "Cat", "Penguin" }) do
			if scores[id] > scores[best] then best = id end
		end
		local info = NATION_INFO[best]
		title.Text = "추천 나라: " .. info.name

		local desc = Instance.new("TextLabel")
		desc.Position = UDim2.new(0, 0, 0, 12)
		desc.Size = UDim2.new(1, 0, 0, 44)
		desc.BackgroundTransparency = 1
		desc.TextColor3 = NAVY
		desc.Font = Enum.Font.Gotham
		desc.TextSize = 15
		desc.TextWrapped = true
		desc.TextXAlignment = Enum.TextXAlignment.Left
		desc.Text = "특성: " .. info.trait
		desc.Parent = body

		local joinBtn = Instance.new("TextButton")
		joinBtn.Position = UDim2.new(0, 0, 0, 84)
		joinBtn.Size = UDim2.new(1, 0, 0, 48)
		joinBtn.BackgroundColor3 = ACCENT
		joinBtn.TextColor3 = WHITE
		joinBtn.Font = Enum.Font.GothamBold
		joinBtn.TextSize = 16
		joinBtn.Text = info.name .. "으로 입국하기"
		joinBtn.Parent = body
		local jc = Instance.new("UICorner"); jc.CornerRadius = UDim.new(0, 14); jc.Parent = joinBtn
		joinBtn.MouseButton1Click:Connect(function()
			selectNationRemote:FireServer(best)
			overlay.Visible = false
		end)

		local retryBtn = Instance.new("TextButton")
		retryBtn.Position = UDim2.new(0, 0, 0, 148)
		retryBtn.Size = UDim2.new(1, 0, 0, 42)
		retryBtn.BackgroundColor3 = SOFT
		retryBtn.TextColor3 = NAVY
		retryBtn.Font = Enum.Font.GothamBold
		retryBtn.TextSize = 14
		retryBtn.Text = "다시 질문하기"
		retryBtn.Parent = body
		local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 12); rc.Parent = retryBtn
		retryBtn.MouseButton1Click:Connect(function()
			step = 1
			scores = { Duck = 0, Bear = 0, Cat = 0, Penguin = 0 }
			renderStep()
		end)
	end
end

openBtn.MouseButton1Click:Connect(function()
	step = 1
	scores = { Duck = 0, Bear = 0, Cat = 0, Penguin = 0 }
	renderStep()
	overlay.Visible = true
end)
