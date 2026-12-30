-- WILD WORLD | Town Life Details V1
-- Road furniture, pedestrian crossings, traffic lights, bus stops and plaza details.
-- Install as a Script in ServerScriptService after WorldRegionalTowns.server.lua.

local Workspace = game:GetService("Workspace")
local townsRoot = Workspace:WaitForChild("WILD_WORLD_REGIONAL_TOWNS", 90)
if not townsRoot then
    warn("[WILD WORLD] Town detail layer could not find regional towns.")
    return
end

local old = Workspace:FindFirstChild("WILD_WORLD_TOWN_DETAILS")
if old then old:Destroy() end
local root = Instance.new("Folder")
root.Name = "WILD_WORLD_TOWN_DETAILS"
root.Parent = Workspace

local function part(parent, name, size, pos, color, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = pos
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

local towns = {
    {name="Northgate", x=0, z=-6200},
    {name="Eastshore", x=6200, z=0},
    {name="Southfield", x=0, z=6200},
    {name="Westhaven", x=-6200, z=0},
}

local white = Color3.fromRGB(245, 242, 225)
local dark = Color3.fromRGB(45, 48, 52)

local function trafficLight(parent, x, z, yaw)
    local model = Instance.new("Model")
    model.Name = "TrafficSignal"
    model.Parent = parent
    local pole = part(model, "SignalPole", Vector3.new(1, 15, 1),
        Vector3.new(x, 6.5, z), Color3.fromRGB(65, 68, 72), Enum.Material.Metal)
    local head = part(model, "SignalHousing", Vector3.new(3, 8, 2),
        Vector3.new(x, 15, z), dark, Enum.Material.Metal)
    head.CFrame = CFrame.new(head.Position) * CFrame.Angles(0, math.rad(yaw), 0)
    for i, color in ipairs({
        Color3.fromRGB(220, 45, 40),
        Color3.fromRGB(235, 190, 45),
        Color3.fromRGB(45, 190, 80),
    }) do
        local lamp = part(model, "SignalLamp", Vector3.new(1.5, 1.5, 0.35),
            Vector3.new(x, 17 - (i - 1) * 2.2, z - 1.15), color, Enum.Material.Neon)
        lamp.Shape = Enum.PartType.Ball
    end
    local arm = part(model, "SignalArm", Vector3.new(7, 0.7, 0.7),
        Vector3.new(x + 3, 13, z), Color3.fromRGB(65, 68, 72), Enum.Material.Metal)
    return model
end

local function busStop(parent, x, z)
    local model = Instance.new("Model")
    model.Name = "BusStopShelter"
    model.Parent = parent
    part(model, "ShelterFloor", Vector3.new(22, 0.6, 10),
        Vector3.new(x, -0.3, z), Color3.fromRGB(145, 145, 140), Enum.Material.Concrete)
    part(model, "ShelterRoof", Vector3.new(22, 1, 10),
        Vector3.new(x, 10, z), Color3.fromRGB(35, 95, 135), Enum.Material.Metal)
    for _, dx in ipairs({-10, 10}) do
        part(model, "ShelterPost", Vector3.new(0.8, 10, 0.8),
            Vector3.new(x + dx, 5, z), Color3.fromRGB(70, 75, 80), Enum.Material.Metal)
    end
    part(model, "Bench", Vector3.new(12, 1, 3),
        Vector3.new(x, 2, z + 2), Color3.fromRGB(120, 80, 48), Enum.Material.Wood)
    local sign = part(model, "BusStopSign", Vector3.new(5, 7, 0.8),
        Vector3.new(x - 13, 5, z - 2), Color3.fromRGB(30, 110, 165), Enum.Material.Metal)
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.Parent = sign
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "BUS"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui
end

for _, town in ipairs(towns) do
    local folder = Instance.new("Folder")
    folder.Name = town.name .. "_StreetFurniture"
    folder.Parent = root
    local cx, cz = town.x, town.z

    -- Four signalised main intersections with pedestrian zebra crossings.
    for _, ix in ipairs({-300, 300}) do
        for _, iz in ipairs({-300, 300}) do
            local x, z = cx + ix, cz + iz
            for stripe = -5, 5 do
                if stripe % 2 == 0 then
                    part(folder, "ZebraCrossingNS", Vector3.new(2, 0.18, 16),
                        Vector3.new(x - 15, -1.05, z + stripe * 1.8), white, Enum.Material.Concrete)
                    part(folder, "ZebraCrossingEW", Vector3.new(16, 0.18, 2),
                        Vector3.new(x + stripe * 1.8, -1.05, z - 15), white, Enum.Material.Concrete)
                end
            end
            trafficLight(folder, x - 18, z - 18, 0)
            trafficLight(folder, x + 18, z + 18, 180)
        end
    end

    -- Street trees, litter bins and benches along the main pedestrian streets.
    for n = -4, 4 do
        for _, side in ipairs({-1, 1}) do
            local tx = cx + n * 180
            local tz = cz + side * 36
            part(folder, "StreetTreeTrunk", Vector3.new(2.5, 10, 2.5),
                Vector3.new(tx, 4, tz), Color3.fromRGB(100, 68, 42), Enum.Material.Wood)
            local crown = part(folder, "StreetTreeCrown", Vector3.new(12, 14, 12),
                Vector3.new(tx, 11, tz), Color3.fromRGB(45, 125, 62), Enum.Material.Grass)
            crown.Shape = Enum.PartType.Ball
            if n % 2 == 0 then
                part(folder, "PublicBench", Vector3.new(9, 1, 3),
                    Vector3.new(tx + 35, 1.5, tz), Color3.fromRGB(115, 78, 48), Enum.Material.Wood)
                part(folder, "StreetBin", Vector3.new(3, 5, 3),
                    Vector3.new(tx - 35, 1.5, tz), Color3.fromRGB(65, 105, 85), Enum.Material.Metal)
            end
        end
    end

    -- Bus shelters beside the town bus terminal and shopping centre.
    busStop(folder, cx + 55, cz + 1125)
    busStop(folder, cx + 1125, cz + 55)

    -- Parking bays beside the civic shopping area.
    local parkingX, parkingZ = cx + 1080, cz + 960
    part(folder, "ParkingLot", Vector3.new(150, 0.35, 70),
        Vector3.new(parkingX, -1.05, parkingZ), Color3.fromRGB(70, 72, 75), Enum.Material.Asphalt)
    for bay = -3, 3 do
        part(folder, "ParkingBayLine", Vector3.new(0.35, 0.2, 22),
            Vector3.new(parkingX + bay * 20, -0.78, parkingZ), white, Enum.Material.Concrete)
    end

    -- Decorative central plaza fountain.
    local fountain = part(folder, "PlazaFountainBase", Vector3.new(28, 2, 28),
        Vector3.new(cx, 0.5, cz), Color3.fromRGB(130, 145, 155), Enum.Material.Marble)
    fountain.Shape = Enum.PartType.Cylinder
    local water = part(folder, "FountainWater", Vector3.new(22, 0.8, 22),
        Vector3.new(cx, 1.8, cz), Color3.fromRGB(65, 165, 205), Enum.Material.Glass)
    water.Shape = Enum.PartType.Cylinder
    part(folder, "FountainPillar", Vector3.new(4, 7, 4),
        Vector3.new(cx, 5.5, cz), Color3.fromRGB(175, 185, 190), Enum.Material.Marble)

    print("[WILD WORLD] Street furniture and crossings completed for " .. town.name)
end

print("[WILD WORLD] Town-life detail layer generated.")
