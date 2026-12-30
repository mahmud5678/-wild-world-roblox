-- WILD WORLD | Map Prototype V2
-- Install as a Script inside ServerScriptService in Roblox Studio.
-- This is a procedural blockout: detailed assets and playtesting still need Studio.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Terrain = Workspace.Terrain

local old = Workspace:FindFirstChild("WILD_WORLD_GENERATED")
if old then old:Destroy() end
local world = Instance.new("Folder")
world.Name = "WILD_WORLD_GENERATED"
world.Parent = Workspace

local function part(name, size, pos, color, material, parent)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position = name, size, pos
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent or world
    return p
end

local function ball(name, size, pos, color, material)
    local p = part(name, size, pos, color, material)
    p.Shape = Enum.PartType.Ball
    return p
end

-- Island ground and ocean
-- Tile the large footprint into Roblox-safe part sizes (max 2,000 studs per tile).
for x = -9000, 9000, 2000 do
    for z = -9000, 9000, 2000 do
        part("IslandGroundTile", Vector3.new(2000, 18, 2000), Vector3.new(x, -12, z),
            Color3.fromRGB(76, 139, 73), Enum.Material.Grass)
    end
end
for x = -10000, 10000, 2000 do
    for z = -10000, 10000, 2000 do
        part("OceanTile", Vector3.new(2000, 12, 2000), Vector3.new(x, -28, z),
            Color3.fromRGB(25, 112, 168), Enum.Material.Water)
    end
end

-- Scenic hills around the outer island
for i = 1, 14 do
    local angle = (i / 14) * math.pi * 2
    local x, z = math.cos(angle) * 300, math.sin(angle) * 300
    local radius = 48 + (i % 3) * 14
    ball("GreenHill", Vector3.new(radius * 2, 75 + (i % 4) * 12, radius * 2),
        Vector3.new(x, 18, z), Color3.fromRGB(67, 119, 65), Enum.Material.Grass)
end

-- Main road network
local road = Color3.fromRGB(48, 49, 52)
part("MainRoadNorthSouth", Vector3.new(28, 1, 640), Vector3.new(0, -2, 0), road, Enum.Material.Asphalt)
part("MainRoadEastWest", Vector3.new(640, 1, 28), Vector3.new(0, -2, 0), road, Enum.Material.Asphalt)
for z = -280, 280, 35 do
    part("RoadDash", Vector3.new(1, 0.2, 15), Vector3.new(0, -1.35, z),
        Color3.fromRGB(245, 235, 190), Enum.Material.Neon)
end
for x = -280, 280, 35 do
    part("RoadDash", Vector3.new(15, 0.2, 1), Vector3.new(x, -1.35, 0),
        Color3.fromRGB(245, 235, 190), Enum.Material.Neon)
end

-- Town buildings with simple window panels
for x = -3, 3 do
    for z = -2, 2 do
        if x ~= 0 and z ~= 0 then
            local h = 24 + ((x*x + z*z) % 4) * 10
            local bx, bz = x * 58, z * 58
            part("TownBuilding", Vector3.new(34, h, 34), Vector3.new(bx, h/2 - 2, bz),
                Color3.fromRGB(145 + (x % 2) * 18, 158, 174), Enum.Material.Concrete)
            for floor = 1, math.floor(h / 9) do
                for side = -1, 1, 2 do
                    part("Window", Vector3.new(0.4, 4, 6),
                        Vector3.new(bx + side * 17.25, floor * 9 - 1, bz),
                        Color3.fromRGB(105, 190, 220), Enum.Material.Glass)
                    part("Window", Vector3.new(6, 4, 0.4),
                        Vector3.new(bx, floor * 9 - 1, bz + side * 17.25),
                        Color3.fromRGB(105, 190, 220), Enum.Material.Glass)
                end
            end
        end
    end
end

-- Village homes and yards
for i = 1, 12 do
    local x = -215 - ((i - 1) % 3) * 48
    local z = -180 + math.floor((i - 1) / 3) * 95
    part("VillageHouse", Vector3.new(30, 20, 28), Vector3.new(x, 8, z),
        Color3.fromRGB(218, 190, 145), Enum.Material.WoodPlanks)
    part("VillageRoof", Vector3.new(34, 5, 32), Vector3.new(x, 20.5, z),
        Color3.fromRGB(120, 55, 45), Enum.Material.Slate)
    part("FrontDoor", Vector3.new(5, 10, 0.5), Vector3.new(x, 3, z - 14.3),
        Color3.fromRGB(90, 55, 35), Enum.Material.Wood)
end

-- Forest with trunks and leafy crowns
for i = 1, 90 do
    local x = -285 + ((i * 47) % 570)
    local z = -300 + ((i * 83) % 125)
    local h = 13 + (i % 5) * 2
    part("TreeTrunk", Vector3.new(4, h, 4), Vector3.new(x, h/2 - 2, z),
        Color3.fromRGB(95, 65, 40), Enum.Material.Wood)
    ball("TreeCrown", Vector3.new(17, 20, 17), Vector3.new(x, h + 6, z),
        Color3.fromRGB(35, 112 + (i % 3) * 8, 54), Enum.Material.Grass)
end

-- Airport, runway and control tower
part("AirportRunway", Vector3.new(280, 1, 54), Vector3.new(225, -2, 115),
    Color3.fromRGB(43, 44, 47), Enum.Material.Asphalt)
part("AirportTerminal", Vector3.new(82, 20, 34), Vector3.new(220, 8, 180),
    Color3.fromRGB(190, 202, 210), Enum.Material.Concrete)
part("ControlTower", Vector3.new(14, 42, 14), Vector3.new(285, 19, 170),
    Color3.fromRGB(165, 180, 190), Enum.Material.Metal)
part("TowerGlass", Vector3.new(16, 8, 16), Vector3.new(285, 40, 170),
    Color3.fromRGB(90, 180, 220), Enum.Material.Glass)
for i = -5, 5 do
    part("RunwayCenterMark", Vector3.new(3, 0.2, 20), Vector3.new(225 + i * 22, -1.35, 115),
        Color3.fromRGB(245, 245, 235), Enum.Material.Neon)
end

-- Southern beach and harbor
part("Beach", Vector3.new(590, 3, 75), Vector3.new(0, -2, 310),
    Color3.fromRGB(225, 205, 145), Enum.Material.Sand)
part("HarborPier", Vector3.new(20, 3, 115), Vector3.new(130, -1, 355),
    Color3.fromRGB(110, 80, 55), Enum.Material.WoodPlanks)
for i = 1, 4 do
    part("PierPost", Vector3.new(3, 12, 3), Vector3.new(120 + i * 7, -5, 400),
        Color3.fromRGB(85, 60, 40), Enum.Material.Wood)
end

-- Street lamps along the main roads
for z = -250, 250, 100 do
    for _, side in ipairs({-1, 1}) do
        local x = side * 20
        part("LampPole", Vector3.new(1, 13, 1), Vector3.new(x, 4, z),
            Color3.fromRGB(65, 65, 70), Enum.Material.Metal)
        local lamp = part("Lamp", Vector3.new(4, 1, 4), Vector3.new(x, 11, z),
            Color3.fromRGB(255, 230, 150), Enum.Material.Neon)
        local light = Instance.new("PointLight")
        light.Brightness = 1.2
        light.Range = 18
        light.Parent = lamp
    end
end

 
-- Regional highway network: the playable land footprint is 20,000 x 20,000 studs.
-- Enable Workspace.StreamingEnabled in Studio so distant regions stream in as players travel.
local highwayColor = Color3.fromRGB(43, 45, 49)
for offset = -9000, 9000, 1800 do
    part("RegionalHighwayNorthSouth", Vector3.new(42, 1, 1800), Vector3.new(0, -1.7, offset + 900), highwayColor, Enum.Material.Asphalt)
    part("RegionalHighwayEastWest", Vector3.new(1800, 1, 42), Vector3.new(offset + 900, -1.7, 0), highwayColor, Enum.Material.Asphalt)
end
for offset = -9000, 9000, 300 do
    part("HighwayDashNS", Vector3.new(1, 0.2, 18), Vector3.new(0, -1.1, offset), Color3.fromRGB(245,235,190), Enum.Material.Neon)
    part("HighwayDashEW", Vector3.new(18, 0.2, 1), Vector3.new(offset, -1.1, 0), Color3.fromRGB(245,235,190), Enum.Material.Neon)
end

-- Player spawn
local spawn = Instance.new("SpawnLocation")
spawn.Name = "WorldSpawn"
spawn.Size = Vector3.new(12, 1, 12)
spawn.Position = Vector3.new(0, 1, 0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Parent = world

-- Lighting defaults and day/night cycle
Lighting.ClockTime = 9
Lighting.Brightness = 2
Lighting.EnvironmentDiffuseScale = 0.5
Lighting.EnvironmentSpecularScale = 0.5

task.spawn(function()
    while true do
        Lighting.ClockTime = (Lighting.ClockTime + 0.025) % 24
        task.wait(1)
    end
end)

print("WILD WORLD Map Prototype V2 generated.")
