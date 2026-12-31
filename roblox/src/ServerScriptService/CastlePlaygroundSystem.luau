-- Playable Castle Interior: Bouncy Snow Trampoline Pads across all 4 nation castles
local Workspace = game:GetService("Workspace")
local arena = Workspace:WaitForChild("SnowDuckArena")
local basesFolder = arena:WaitForChild("FactionBases")

local cooldowns: { [Model]: number } = {}

for _, base in ipairs(basesFolder:GetChildren()) do
	local interior = base:FindFirstChild("CastleInterior")
	local pad = interior and interior:FindFirstChild("BouncySnowPad")
	if pad and pad:IsA("BasePart") then
		local burst = pad:FindFirstChild("BounceBurst")
		pad.Touched:Connect(function(hit)
			local char = hit.Parent
			if not (char and char:IsA("Model")) then return end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not (hrp and hrp:IsA("BasePart") and hum) then return end

			local now = os.clock()
			if cooldowns[char] and (now - cooldowns[char]) < 0.65 then return end
			cooldowns[char] = now

			hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 72, hrp.AssemblyLinearVelocity.Z)
			if burst and burst:IsA("ParticleEmitter") then burst:Emit(24) end
		end)
	end
end
