-- WILD WORLD | Local Weather Visuals V1
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- Reads the server-owned Workspace.WildWorldWeather attribute.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local originalFogStart = Lighting.FogStart
local originalFogEnd = Lighting.FogEnd
local originalBrightness = Lighting.Brightness
local rainParts = {}
local rainActive = false
local random = Random.new()

local function makeDrop()
    local drop = Instance.new("Part")
    drop.Name = "LocalRainDrop"
    drop.Size = Vector3.new(0.07, 2.2, 0.07)
    drop.Material = Enum.Material.Neon
    drop.Color = Color3.fromRGB(175, 205, 225)
    drop.Transparency = 0.22
    drop.Anchored = true
    drop.CanCollide = false
    drop.CanTouch = false
    drop.CanQuery = false
    drop.CastShadow = false
    drop.Parent = Workspace.CurrentCamera or Workspace
    return drop
end

local function randomOffset()
    return Vector3.new(random:NextNumber(-65, 65), random:NextNumber(18, 75), random:NextNumber(-65, 65))
end

local function startRain()
    if rainActive then return end
    rainActive = true
    Lighting.FogStart = 90
    Lighting.FogEnd = 650
    Lighting.Brightness = math.min(originalBrightness, 1.8)
    for i = 1, 48 do
        local part = makeDrop()
        table.insert(rainParts, part)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then part.Position = root.Position + randomOffset() end
    end
end

local function stopRain()
    if not rainActive then return end
    rainActive = false
    for _, part in ipairs(rainParts) do
        if part then part:Destroy() end
    end
    table.clear(rainParts)
    Lighting.FogStart = originalFogStart
    Lighting.FogEnd = originalFogEnd
    Lighting.Brightness = originalBrightness
end

local function applyWeather()
    if Workspace:GetAttribute("WildWorldWeather") == "Rain" then
        startRain()
    else
        stopRain()
    end
end

Workspace:GetAttributeChangedSignal("WildWorldWeather"):Connect(applyWeather)
player.CharacterAdded:Connect(function()
    if rainActive then
        task.wait(0.5)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            for _, part in ipairs(rainParts) do
                if part and part.Parent then part.Position = root.Position + randomOffset() end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function(dt)
    if not rainActive then return end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for _, part in ipairs(rainParts) do
        if part and part.Parent then
            local nextPosition = part.Position + Vector3.new(-7 * dt, -92 * dt, 1.5 * dt)
            if nextPosition.Y < root.Position.Y - 8 then
                nextPosition = root.Position + randomOffset()
            end
            part.CFrame = CFrame.new(nextPosition) * CFrame.Angles(math.rad(8), 0, math.rad(-4))
        end
    end
end)

applyWeather()
print("[WILD WORLD] Local rain visuals loaded.")
