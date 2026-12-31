-- Studio Edit Script: Seal Castle Perimeter Walls + Add Symmetric Left & Right Team-Only Entrance Gates across all 4 Castles
local Workspace = game:GetService("Workspace")
local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")

local NATION_INFO = {
	Base_Duck    = { id = "Duck",    label = "오리국",   color = Color3.fromRGB(245, 197, 66) },
	Base_Bear    = { id = "Bear",    label = "곰국",     color = Color3.fromRGB(169, 116, 79) },
	Base_Cat     = { id = "Cat",     label = "고양이국", color = Color3.fromRGB(155, 126, 217) },
	Base_Penguin = { id = "Penguin", label = "펭귄국",   color = Color3.fromRGB(111, 183, 233) },
}

local function makePart(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

for _, base in ipairs(basesFolder:GetChildren()) do
	local info = NATION_INFO[base.Name]
	if not info then continue end
	local accent = info.color
	local baseFloor = base:FindFirstChild("BaseFloor")
	local interior = base:FindFirstChild("CastleInterior")
	if not (baseFloor and baseFloor:IsA("BasePart") and interior) then continue end

	local cf = baseFloor.CFrame

	for _, c in ipairs(interior:GetChildren()) do
		if c.Name == "CourtyardWall" or c.Name == "CourtyardWallTrim"
			or c.Name == "FrontSealWall" or c.Name == "FrontSealWallTrim"
			or c.Name == "PerimeterBarrier" or c.Name == "GatePillar"
			or c.Name == "GateArch" or c.Name == "GateArchTrim"
			or c.Name == "GateSignBoard"
			or string.sub(c.Name, 1, 15) == "TeamGateBarrier" then
			c:Destroy()
		end
	end

	-- Symmetric Left (-1) and Right (+1) CourtyardWalls with 10-stud Team-Only Gate at Z = -14..-4
	for _, side in ipairs({ -1, 1 }) do
		local sx = side * 36.5
		local sideTag = if side == -1 then "L" else "R"

		makePart({
			Name = "CourtyardWall",
			Size = Vector3.new(2.6, 14, 8.5),
			CFrame = cf * CFrame.new(sx, 6.93, -18.0),
			Color = Color3.fromRGB(238, 245, 252),
			Material = Enum.Material.Snow,
		}, interior)
		makePart({
			Name = "CourtyardWallTrim",
			Size = Vector3.new(3.2, 1.1, 9.0),
			CFrame = cf * CFrame.new(sx, 14.33, -18.0),
			Color = accent,
			Material = Enum.Material.SmoothPlastic,
		}, interior)

		makePart({
			Name = "CourtyardWall",
			Size = Vector3.new(2.6, 14, 36.5),
			CFrame = cf * CFrame.new(sx, 6.93, 14.0),
			Color = Color3.fromRGB(238, 245, 252),
			Material = Enum.Material.Snow,
		}, interior)
		makePart({
			Name = "CourtyardWallTrim",
			Size = Vector3.new(3.2, 1.1, 37.0),
			CFrame = cf * CFrame.new(sx, 14.33, 14.0),
			Color = accent,
			Material = Enum.Material.SmoothPlastic,
		}, interior)

		for _, pz in ipairs({ -14.0, -4.0 }) do
			makePart({
				Name = "GatePillar",
				Size = Vector3.new(3.6, 12.2, 1.8),
				CFrame = cf * CFrame.new(sx, 6.03, pz),
				Color = accent,
				Material = Enum.Material.SmoothPlastic,
			}, interior)
		end
		local arch = makePart({
			Name = "GateArch",
			Size = Vector3.new(3.6, 3.2, 12.2),
			CFrame = cf * CFrame.new(sx, 12.43, -9.0),
			Color = Color3.fromRGB(238, 245, 252),
			Material = Enum.Material.Snow,
		}, interior)
		makePart({
			Name = "GateArchTrim",
			Size = Vector3.new(4.0, 1.1, 12.8),
			CFrame = cf * CFrame.new(sx, 14.33, -9.0),
			Color = accent,
			Material = Enum.Material.SmoothPlastic,
		}, interior)

		-- Dual-sided Navy signboards on both inner and outer faces of each gate arch
		for _, sideDir in ipairs({ -1, 1 }) do
			local board = makePart({
				Name = "GateSignBoard",
				CanCollide = false,
				CanQuery = false,
				Size = Vector3.new(11.2, 2.6, 0.18),
				Color = Color3.fromRGB(28, 33, 56),
				Material = Enum.Material.SmoothPlastic,
				CFrame = arch.CFrame * CFrame.new(sideDir * 1.85, 0, 0)
					* CFrame.Angles(0, if sideDir == 1 then math.rad(90) else math.rad(-90), 0),
			}, interior)

			local sg = Instance.new("SurfaceGui")
			sg.Name = "SignGui"
			sg.Face = Enum.NormalId.Back
			sg.LightInfluence = 0
			sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 36
			sg.Parent = board

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			lbl.TextScaled = true
			lbl.Text = info.label .. " 전용 출입구"
			lbl.Parent = sg
		end

		local barrier = makePart({
			Name = "TeamGateBarrier_" .. sideTag,
			Size = Vector3.new(0.9, 10.6, 8.6),
			CFrame = cf * CFrame.new(sx, 5.23, -9.0),
			Color = accent,
			Material = Enum.Material.ForceField,
			Transparency = 0.35,
			CanCollide = true,
			CanQuery = false,
		}, interior)
		barrier:SetAttribute("FactionId", info.id)

		makePart({
			Name = "FrontSealWall",
			Size = Vector3.new(11.0, 14, 2.6),
			CFrame = cf * CFrame.new(side * 32.0, 6.93, -22.0),
			Color = Color3.fromRGB(238, 245, 252),
			Material = Enum.Material.Snow,
		}, interior)
		makePart({
			Name = "FrontSealWallTrim",
			Size = Vector3.new(11.4, 1.1, 3.2),
			CFrame = cf * CFrame.new(side * 32.0, 14.33, -22.0),
			Color = accent,
			Material = Enum.Material.SmoothPlastic,
		}, interior)
	end

	local function addBarrier(size: Vector3, localPos: Vector3)
		makePart({
			Name = "PerimeterBarrier",
			Size = size,
			CFrame = cf * CFrame.new(localPos),
			Transparency = 1,
			CanCollide = true,
			CanQuery = false,
			CanTouch = false,
		}, interior)
	end
	addBarrier(Vector3.new(2.6, 36, 56), Vector3.new(-36.5, 32, 5.0))
	addBarrier(Vector3.new(76, 36, 2.6), Vector3.new(0, 32, 32.0))
	addBarrier(Vector3.new(2.6, 36, 56), Vector3.new(36.5, 32, 5.0))
	addBarrier(Vector3.new(44, 48, 2.4), Vector3.new(0, 24, -22.0))
	addBarrier(Vector3.new(12, 36, 2.6), Vector3.new(-32.0, 32, -22.0))
	addBarrier(Vector3.new(12, 36, 2.6), Vector3.new(32.0, 32, -22.0))
end
