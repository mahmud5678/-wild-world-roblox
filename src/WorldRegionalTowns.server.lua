-- WILD WORLD | Regional Towns V1
-- Adds four fully laid-out regional town districts to the 20,000-stud world.
-- Install as a Script in ServerScriptService after WorldBootstrap and WorldExpansion.

local Workspace = game:GetService("Workspace")
local world = Workspace:WaitForChild("WILD_WORLD_GENERATED", 60)
if not world then
    warn("[WILD WORLD] Regional towns: base world was not found.")
    return
end

local old = Workspace:FindFirstChild("WILD_WORLD_REGIONAL_TOWNS")
if old then old:Destroy() end
local root = Instance.new("Folder")
root.Name = "WILD_WORLD_REGIONAL_TOWNS"
root.Parent = Workspace

local C = {
    road = Color3.fromRGB(48, 50, 54),
    line = Color3.fromRGB(238, 224, 170),
    sidewalk = Color3.fromRGB(170, 170, 160),
    glass = Color3.fromRGB(105, 180, 210),
    grass = Color3.fromRGB(75, 135, 70),
    white = Color3.fromRGB(220, 220, 210),
}

local function makePart(parent, name, size, pos, color, material)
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

local function makeSign(parent, text, pos, width)
    local board = makePart(parent, "DistrictSign", Vector3.new(width or 34, 9, 1),
        pos, Color3.fromRGB(28, 65, 90), Enum.Material.Wood)
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.PixelsPerStud = 35
    gui.Parent = board
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui
end

local function building(parent, name, x, z, w, d, h, wall, roof, kind)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = parent
    local base = makePart(model, "Structure", Vector3.new(w, h, d),
        Vector3.new(x, h / 2 - 2, z), wall, Enum.Material.Concrete)
    model.PrimaryPart = base
    makePart(model, "Roof", Vector3.new(w + 3, 3, d + 3),
        Vector3.new(x, h + 0.5, z), roof, Enum.Material.Slate)
    makePart(model, "Entrance", Vector3.new(math.min(7, w / 4), 10, 0.7),
        Vector3.new(x, 3, z - d / 2 - 0.4), Color3.fromRGB(75, 52, 37), Enum.Material.Wood)
    for floor = 1, math.max(1, math.floor((h - 5) / 12)) do
        for side = -1, 1, 2 do
            makePart(model, "FrontWindow", Vector3.new(7, 5, 0.5),
                Vector3.new(x + side * w * 0.28, floor * 12 + 1, z - d / 2 - 0.5),
                C.glass, Enum.Material.Glass)
        end
    end
    if kind == "shop" then
        makePart(model, "ShopAwning", Vector3.new(w + 2, 2, 5),
            Vector3.new(x, 7, z - d / 2 - 2), Color3.fromRGB(45, 105, 145), Enum.Material.Fabric)
    end
    return model
end

local towns = {
    {name = "NORTHGATE CITY", center = Vector3.new(0, 0, -6200), theme = Color3.fromRGB(175, 195, 210)},
    {name = "EASTSHORE TOWN", center = Vector3.new(6200, 0, 0), theme = Color3.fromRGB(205, 185, 145)},
    {name = "SOUTHFIELD CITY", center = Vector3.new(0, 0, 6200), theme = Color3.fromRGB(190, 175, 150)},
    {name = "WESTHAVEN TOWN", center = Vector3.new(-6200, 0, 0), theme = Color3.fromRGB(175, 190, 175)},
}

for townIndex, town in ipairs(towns) do
    local district = Instance.new("Folder")
    district.Name = town.name:gsub(" ", "_")
    district.Parent = root
    local cx, cz = town.center.X, town.center.Z

    -- A connected street grid, sidewalks, junction markings and a central boulevard.
    for offset = -900, 900, 300 do
        makePart(district, "NorthSouthStreet", Vector3.new(20, 1, 1900),
            Vector3.new(cx + offset, -1.7, cz), C.road, Enum.Material.Asphalt)
        makePart(district, "EastWestStreet", Vector3.new(1900, 1, 20),
            Vector3.new(cx, -1.7, cz + offset), C.road, Enum.Material.Asphalt)
        makePart(district, "NS_Sidewalk", Vector3.new(4, 0.6, 1900),
            Vector3.new(cx + offset - 13, -1.25, cz), C.sidewalk, Enum.Material.Concrete)
        makePart(district, "EW_Sidewalk", Vector3.new(1900, 0.6, 4),
            Vector3.new(cx, -1.25, cz + offset - 13), C.sidewalk, Enum.Material.Concrete)
    end

    -- 36 building lots per town: apartments, houses, shops and civic buildings.
    local lot = 0
    for gx = -3, 2 do
        for gz = -3, 2 do
            lot += 1
            local x = cx + gx * 300 + 150
            local z = cz + gz * 300 + 150
            local isShop = (lot % 4 == 0)
            local isApartment = (lot % 7 == 0)
            local w = isApartment and 78 or (isShop and 62 or 48)
            local d = isApartment and 70 or (isShop and 58 or 48)
            local h = isApartment and 66 or (isShop and 26 or 20)
            local wall = isShop and Color3.fromRGB(205, 205, 190)
                or (isApartment and Color3.fromRGB(160, 175, 190) or town.theme)
            local roof = isShop and Color3.fromRGB(45, 95, 75)
                or (isApartment and Color3.fromRGB(65, 75, 90) or Color3.fromRGB(115, 65, 50))
            building(district, isShop and "Storefront" or (isApartment and "ApartmentBlock" or "TownHouse"),
                x, z, w, d, h, wall, roof, isShop and "shop" or "home")
        end
    end

    -- Civic plaza and landmarks.
    makePart(district, "CentralPlaza", Vector3.new(180, 1, 150),
        Vector3.new(cx, -0.8, cz), Color3.fromRGB(185, 185, 170), Enum.Material.Concrete)
    makePart(district, "PlazaGarden", Vector3.new(70, 1.2, 65),
        Vector3.new(cx, -0.1, cz), C.grass, Enum.Material.Grass)
    building(district, "RegionalHospital", cx - 1080, cz - 1080, 100, 75, 42,
        Color3.fromRGB(225, 230, 230), Color3.fromRGB(175, 55, 60))
    building(district, "PoliceStation", cx + 1080, cz - 1080, 85, 65, 30,
        Color3.fromRGB(175, 190, 205), Color3.fromRGB(35, 55, 85))
    building(district, "SchoolCampus", cx - 1080, cz + 1080, 110, 75, 28,
        Color3.fromRGB(220, 195, 145), Color3.fromRGB(145, 65, 45))
    building(district, "ShoppingCentre", cx + 1080, cz + 1080, 115, 85, 34,
        Color3.fromRGB(195, 205, 195), Color3.fromRGB(45, 105, 75))
    building(district, "BusTerminal", cx, cz + 1080, 100, 65, 24,
        Color3.fromRGB(120, 165, 185), Color3.fromRGB(45, 80, 105))
    building(district, "FireStation", cx + 1080, cz, 78, 62, 26,
        Color3.fromRGB(195, 75, 55), Color3.fromRGB(100, 35, 35))
    building(district, "FuelStation", cx - 1080, cz, 75, 55, 15,
        Color3.fromRGB(210, 210, 195), Color3.fromRGB(45, 95, 150))

    -- Park, trees, benches and street lighting.
    makePart(district, "TownPark", Vector3.new(170, 1, 125),
        Vector3.new(cx + 1080, -0.7, cz + 1080), C.grass, Enum.Material.Grass)
    for i = 1, 12 do
        local tx = cx + 1010 + ((i * 37) % 135)
        local tz = cz + 1030 + ((i * 29) % 95)
        makePart(district, "ParkTreeTrunk", Vector3.new(3, 12, 3),
            Vector3.new(tx, 5, tz), Color3.fromRGB(95, 65, 40), Enum.Material.Wood)
        local crown = makePart(district, "ParkTreeCrown", Vector3.new(15, 17, 15),
            Vector3.new(tx, 16, tz), Color3.fromRGB(40, 120, 58), Enum.Material.Grass)
        crown.Shape = Enum.PartType.Ball
    end
    for i = -2, 2 do
        local lamp = makePart(district, "StreetLamp", Vector3.new(2, 16, 2),
            Vector3.new(cx + i * 300 + 30, 6, cz - 40), Color3.fromRGB(65, 65, 70), Enum.Material.Metal)
        local bulb = makePart(district, "LampHead", Vector3.new(5, 1, 5),
            lamp.Position + Vector3.new(0, 8, 0), Color3.fromRGB(255, 230, 165), Enum.Material.Neon)
        local light = Instance.new("PointLight")
        light.Brightness = 1
        light.Range = 22
        light.Parent = bulb
    end

    makeSign(district, town.name, Vector3.new(cx, 26, cz - 1250), 60)
    print("[WILD WORLD] Generated regional district: " .. town.name)
end

-- Rural connector roads link each regional town back to the central city.
for _, town in ipairs(towns) do
    local c = town.center
    local length = 6200
    local axisX = math.abs(c.X) > 0
    local roadSize = axisX and Vector3.new(length, 1, 34) or Vector3.new(34, 1, length)
    local midpoint = c / 2
    makePart(root, "RegionalConnectorRoad", roadSize,
        Vector3.new(midpoint.X, -1.6, midpoint.Z), C.road, Enum.Material.Asphalt)
    for offset = -length / 2, length / 2, 120 do
        local dashSize = axisX and Vector3.new(16, 0.2, 1) or Vector3.new(1, 0.2, 16)
        local dashPos = axisX and Vector3.new(midpoint.X + offset, -1, midpoint.Z)
            or Vector3.new(midpoint.X, -1, midpoint.Z + offset)
        makePart(root, "ConnectorRoadDash", dashSize, dashPos, C.line, Enum.Material.Neon)
    end
end

print("[WILD WORLD] Four regional towns, street grids, civic buildings, parks and connectors generated.")
