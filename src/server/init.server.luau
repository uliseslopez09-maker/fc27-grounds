--[[
	Legacy grounds — server entry.
	Builds the pitch shell and handles ball kicks / reset.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PitchBuilder = require(script.PitchBuilder)

-- Clear any leftover Studio default baseplate that isn't our invisible one
for _, child in Workspace:GetChildren() do
	if child:IsA("BasePart") and child.Name == "Baseplate" and child.Transparency < 1 then
		child:Destroy()
	end
end

local grounds = Instance.new("Folder")
grounds.Name = "Grounds"
grounds.Parent = Workspace

PitchBuilder.build(grounds)
local ball = PitchBuilder.createBall(grounds)
PitchBuilder.createSpawn(grounds)

local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "Remotes"
remotesFolder.Parent = ReplicatedStorage.Shared

local kickRemote = Instance.new("RemoteEvent")
kickRemote.Name = Remotes.Names.KickBall
kickRemote.Parent = remotesFolder

local resetRemote = Instance.new("RemoteEvent")
resetRemote.Name = Remotes.Names.ResetBall
resetRemote.Parent = remotesFolder

local function resetBall()
	ball.AssemblyLinearVelocity = Vector3.zero
	ball.AssemblyAngularVelocity = Vector3.zero
	ball.CFrame = CFrame.new(0, Constants.Ball.SpawnY, 0)
end

local function kickBall(player: Player)
	local character = player.Character
	if not character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end

	local distance = (root.Position - ball.Position).Magnitude
	if distance > Constants.Ball.PromptDistance + 2 then
		return
	end

	-- Prefer facing direction; fall back to vector toward ball if looking away oddly
	local look = root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.05 then
		flat = Vector3.new(ball.Position.X - root.Position.X, 0, ball.Position.Z - root.Position.Z)
	end
	if flat.Magnitude < 0.05 then
		flat = Vector3.new(0, 0, -1)
	end
	flat = flat.Unit

	local impulse = flat * Constants.Ball.KickSpeed + Vector3.new(0, Constants.Ball.KickUpSpeed, 0)
	ball:ApplyImpulse(impulse * ball.AssemblyMass)
end

local kickPrompt = ball:FindFirstChild("KickPrompt")
if kickPrompt and kickPrompt:IsA("ProximityPrompt") then
	kickPrompt.Triggered:Connect(function(player)
		kickBall(player)
	end)
end

kickRemote.OnServerEvent:Connect(function(player)
	kickBall(player)
end)

resetRemote.OnServerEvent:Connect(function(_player)
	resetBall()
end)

-- If the ball falls through the world, snap it back
ball.Touched:Connect(function() end) -- ensure contacts wake physics
task.spawn(function()
	while ball.Parent do
		if ball.Position.Y < -50 then
			resetBall()
		end
		task.wait(1)
	end
end)

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		-- Mild walk speed bump so the pitch feels less huge
		local humanoid = player.Character and player.Character:WaitForChild("Humanoid", 5)
		if humanoid and humanoid:IsA("Humanoid") then
			humanoid.WalkSpeed = 20
		end
	end)
end)

print("[Legacy grounds] Pitch ready — walk up to the ball and press E / proximity Kick")
