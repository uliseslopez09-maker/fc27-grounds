--[[
	Legacy grounds — client entry.
	Keyboard shortcuts for kick (E) and reset ball (R).
	ProximityPrompt also works without this script.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Constants = require(ReplicatedStorage.Shared.Constants)

local player = Players.LocalPlayer

local remotesFolder = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes")
local kickRemote = remotesFolder:WaitForChild(Remotes.Names.KickBall) :: RemoteEvent
local resetRemote = remotesFolder:WaitForChild(Remotes.Names.ResetBall) :: RemoteEvent

local function getBall(): BasePart?
	local grounds = Workspace:FindFirstChild("Grounds")
	if not grounds then
		return nil
	end
	local ball = grounds:FindFirstChild("Ball")
	if ball and ball:IsA("BasePart") then
		return ball
	end
	return nil
end

local function nearBall(): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local ball = getBall()
	if not root or not root:IsA("BasePart") or not ball then
		return false
	end
	return (root.Position - ball.Position).Magnitude <= Constants.Ball.PromptDistance + 2
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end

	if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonX then
		if nearBall() then
			kickRemote:FireServer()
		end
	elseif input.KeyCode == Enum.KeyCode.R then
		resetRemote:FireServer()
	end
end)

-- Lightweight on-screen hint (no ScreenGui clutter beyond one label)
local playerGui = player:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "GroundsHint"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local label = Instance.new("TextLabel")
label.Name = "Hint"
label.AnchorPoint = Vector2.new(0.5, 1)
label.Position = UDim2.new(0.5, 0, 1, -24)
label.Size = UDim2.new(0, 420, 0, 28)
label.BackgroundTransparency = 1
label.Font = Enum.Font.GothamMedium
label.TextSize = 16
label.TextColor3 = Color3.fromRGB(240, 245, 240)
label.TextStrokeTransparency = 0.4
label.Text = "Legacy grounds  ·  E kick  ·  R reset ball  ·  WASD move"
label.Parent = gui

print("[Legacy grounds] Client ready")
