-- WILD WORLD | Mobile Controls V1
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- Roblox supplies its standard mobile movement joystick automatically.
-- This adds a touch-friendly sprint button.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "WildWorldMobileControls"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local sprint = Instance.new("TextButton")
sprint.Name = "SprintButton"
sprint.Size = UDim2.fromOffset(112, 52)
sprint.Position = UDim2.new(1, -132, 1, -190)
sprint.BackgroundColor3 = Color3.fromRGB(30, 95, 150)
sprint.TextColor3 = Color3.new(1, 1, 1)
sprint.TextScaled = true
sprint.Font = Enum.Font.GothamBold
sprint.Text = "SPRINT"
sprint.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = sprint

local running = false
local function setRunning(value)
    running = value
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = running and 24 or 16
    end
    sprint.Text = running and "RUNNING" or "SPRINT"
end

sprint.Activated:Connect(function()
    setRunning(not running)
end)

player.CharacterAdded:Connect(function(character)
    running = false
    sprint.Text = "SPRINT"
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.WalkSpeed = 16
end)
