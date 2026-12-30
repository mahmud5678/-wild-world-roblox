-- WILD WORLD | Gameplay Systems V1
-- Place this Script in ServerScriptService. Requires the V2 map script.
-- Adds a simple vehicle spawner, a mission NPC, and a basic reward loop.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local DataStoreService = game:GetService("DataStoreService")
local CreditsStore = DataStoreService:GetDataStore("WildWorldPlayerData_V1")
local loaded = {}

local systems = Workspace:FindFirstChild("WILD_WORLD_GAMEPLAY")
if systems then systems:Destroy() end
systems = Instance.new("Folder")
systems.Name = "WILD_WORLD_GAMEPLAY"
systems.Parent = Workspace

local function makePart(parent, name, size, cf, color, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

-- Persistent leaderboard currency. Enable Studio Access to API Services when testing.
local function savePlayer(player)
    if not loaded[player.UserId] then return end
    local stats = player:FindFirstChild("leaderstats")
    local credits = stats and stats:FindFirstChild("Credits")
    if not credits then return end
    local key = "player_" .. player.UserId
    local value = math.max(0, math.floor(credits.Value))
    local ok, err = pcall(function()
        CreditsStore:UpdateAsync(key, function(oldData)
            local data = typeof(oldData) == "table" and oldData or {}
            data.Credits = value
            return data
        end)
    end)
    if not ok then warn("[WILD WORLD] Could not save " .. player.Name .. ": " .. tostring(err)) end
end

Players.PlayerAdded:Connect(function(player)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    local credits = Instance.new("IntValue")
    credits.Name = "Credits"
    credits.Value = 0
    credits.Parent = stats

    local ok, data = pcall(function()
        return CreditsStore:GetAsync("player_" .. player.UserId)
    end)
    if ok then
        if typeof(data) == "table" and tonumber(data.Credits) then
            credits.Value = math.clamp(math.floor(data.Credits), 0, 2000000000)
        end
        loaded[player.UserId] = true
    else
        warn("[WILD WORLD] Credits load failed for " .. player.Name .. ": " .. tostring(data))
        player:Kick("Your data could not load. Please rejoin so your progress stays safe.")
    end
end)

Players.PlayerRemoving:Connect(function(player)
    savePlayer(player)
    loaded[player.UserId] = nil
end)

task.spawn(function()
    while true do
        task.wait(60)
        for _, player in ipairs(Players:GetPlayers()) do
            task.spawn(savePlayer, player)
        end
    end
end)

game:BindToClose(function()
    local pending = 0
    for _, player in ipairs(Players:GetPlayers()) do
        pending += 1
        task.spawn(function()
            savePlayer(player)
            pending -= 1
        end)
    end
    local deadline = os.clock() + 25
    while pending > 0 and os.clock() < deadline do task.wait(0.1) end
end)

-- Mission giver near the central town
local npc = Instance.new("Model")
npc.Name = "TownGuide"
npc.Parent = systems
local base = CFrame.new(34, 0, 32)
local torso = makePart(npc, "Torso", Vector3.new(3, 4, 1.5), base * CFrame.new(0, 4, 0),
    Color3.fromRGB(40, 95, 160), Enum.Material.Fabric)
local head = makePart(npc, "Head", Vector3.new(2, 2, 2), base * CFrame.new(0, 7, 0),
    Color3.fromRGB(230, 190, 155), Enum.Material.SmoothPlastic)
local leftArm = makePart(npc, "LeftArm", Vector3.new(1, 3, 1), base * CFrame.new(-2, 4, 0),
    Color3.fromRGB(230, 190, 155))
local rightArm = makePart(npc, "RightArm", Vector3.new(1, 3, 1), base * CFrame.new(2, 4, 0),
    Color3.fromRGB(230, 190, 155))
local leftLeg = makePart(npc, "LeftLeg", Vector3.new(1, 3, 1), base * CFrame.new(-0.8, 1, 0),
    Color3.fromRGB(35, 45, 65))
local rightLeg = makePart(npc, "RightLeg", Vector3.new(1, 3, 1), base * CFrame.new(0.8, 1, 0),
    Color3.fromRGB(35, 45, 65))
local npcHumanoid = Instance.new("Humanoid")
npcHumanoid.DisplayName = "Town Guide"
npcHumanoid.Parent = npc
local promptPart = makePart(npc, "MissionPromptPart", Vector3.new(1, 1, 1),
    base * CFrame.new(0, 8.5, 0), Color3.new(1,1,1))
promptPart.Transparency = 1
promptPart.CanCollide = false
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Accept / Finish"
prompt.ObjectText = "Town Guide — Delivery Mission"
prompt.HoldDuration = 0.5
prompt.MaxActivationDistance = 12
prompt.Parent = promptPart

local active = {}
prompt.Triggered:Connect(function(player)
    local stats = player:FindFirstChild("leaderstats")
    local credits = stats and stats:FindFirstChild("Credits")
    if not credits then return end
    if active[player.UserId] then
        active[player.UserId] = nil
        credits.Value += 100
        prompt.ActionText = "Accept / Finish"
    else
        active[player.UserId] = true
        prompt.ActionText = "Talk to finish"
        task.delay(90, function()
            if active[player.UserId] then active[player.UserId] = nil end
        end)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    active[player.UserId] = nil
end)

-- Simple drivable display car. VehicleSeat reads keyboard/gamepad/touch vehicle input.
local garage = makePart(systems, "GarageMarker", Vector3.new(18, 1, 18), CFrame.new(95, -1, 35),
    Color3.fromRGB(70, 120, 75), Enum.Material.Grass)
local garagePrompt = Instance.new("ProximityPrompt")
garagePrompt.ActionText = "Spawn car"
garagePrompt.ObjectText = "Town Garage"
garagePrompt.HoldDuration = 0.5
garagePrompt.MaxActivationDistance = 12
garagePrompt.Parent = garage

local cars = {}
local function spawnCar(player)
    local previous = cars[player.UserId]
    if previous and previous.Parent then previous:Destroy() end

    local car = Instance.new("Model")
    car.Name = player.Name .. "_TownCar"
    car.Parent = systems
    local origin = CFrame.new(95, 4, 58)
    local chassis = makePart(car, "Chassis", Vector3.new(9, 1.2, 15), origin,
        Color3.fromRGB(30, 115, 190), Enum.Material.Metal)
    car.PrimaryPart = chassis
    local body = makePart(car, "Body", Vector3.new(8, 2.2, 8), origin * CFrame.new(0, 1.6, 1),
        Color3.fromRGB(35, 135, 210), Enum.Material.Metal)
    local roof = makePart(car, "Roof", Vector3.new(7, 1.4, 6), origin * CFrame.new(0, 3.3, 1),
        Color3.fromRGB(35, 135, 210), Enum.Material.Metal)
    local seat = Instance.new("VehicleSeat")
    seat.Name = "DriverSeat"
    seat.Size = Vector3.new(2, 1, 2)
    seat.CFrame = origin * CFrame.new(0, 2.6, -2)
    seat.Anchored = true
    seat.Parent = car
    for _, item in ipairs({body, roof, seat}) do
        item.CanCollide = false
    end
    for _, x in ipairs({-4.6, 4.6}) do
        for _, z in ipairs({-4.5, 4.5}) do
            local wheel = makePart(car, "Wheel", Vector3.new(1.4, 3, 3), origin * CFrame.new(x, -0.1, z),
                Color3.fromRGB(25, 25, 28), Enum.Material.Rubber)
            wheel.Shape = Enum.PartType.Cylinder
            wheel.CanCollide = false
        end
    end
    -- Keep the prototype car anchored and move it from VehicleSeat input.
    local speed = 0
    local connection
    connection = RunService.Heartbeat:Connect(function(dt)
        if not car.Parent then
            connection:Disconnect()
            return
        end
        if seat.Occupant then
            speed = math.clamp(seat.ThrottleFloat * 38, -20, 38)
            local turn = -seat.SteerFloat * math.rad(65) * dt
            local current = car:GetPivot()
            local nextPivot = current * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -speed * dt)
            car:PivotTo(nextPivot)
        else
            speed = 0
        end
    end)
    cars[player.UserId] = car
end

garagePrompt.Triggered:Connect(spawnCar)
Players.PlayerRemoving:Connect(function(player)
    local car = cars[player.UserId]
    if car then car:Destroy() end
    cars[player.UserId] = nil
end)

print("WILD WORLD gameplay systems loaded.")
