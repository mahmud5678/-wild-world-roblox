-- WILD WORLD | World Expansion V1
-- Place as a Script in ServerScriptService alongside WorldBootstrap.server.lua.
-- Adds recognizable town landmarks and rural locations to the procedural blockout.

local Workspace = game:GetService("Workspace")
local world = Workspace:WaitForChild("WILD_WORLD_GENERATED", 30)
if not world then
    warn("[WILD WORLD] WorldExpansion could not find WILD_WORLD_GENERATED.")
    return
end

local folder = Workspace:FindFirstChild("WILD_WORLD_EXPANSION")
if folder then folder:Destroy() end
folder = Instance.new("Folder")
folder.Name = "WILD_WORLD_EXPANSION"
folder.Parent = Workspace

local function part(name, size, position, color, material, parent)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent or folder
    return p
end

local function sign(label, position, color)
    local board = part(label .. "Sign", Vector3.new(22, 7, 1), position,
        color or Color3.fromRGB(35, 65, 90), Enum.Material.Wood)
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 45
    gui.Parent = board
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextColor3 = Color3.new(1, 1, 1)
    text.TextScaled = true
    text.Font = Enum.Font.GothamBold
    text.Parent = gui
end

local function building(name, position, size, wallColor, roofColor)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = folder
    local base = part("Building", size, position, wallColor, Enum.Material.Concrete, model)
    part("Roof", Vector3.new(size.X + 3, 3, size.Z + 3),
        position + Vector3.new(0, size.Y/2 + 1.5, 0), roofColor, Enum.Material.Slate, model)
    part("FrontDoor", Vector3.new(5, 9, 0.5),
        position + Vector3.new(0, -size.Y/2 + 4.5, -size.Z/2 - 0.3),
        Color3.fromRGB(80, 52, 34), Enum.Material.Wood, model)
    for _, x in ipairs({-1, 1}) do
        local window = part("Window", Vector3.new(5, 5, 0.5),
            position + Vector3.new(x * (size.X/4), 2, -size.Z/2 - 0.35),
            Color3.fromRGB(115, 195, 225), Enum.Material.Glass, model)
        window.Transparency = 0.15
    end
    model.PrimaryPart = base
    return model
end

-- Town civic district, placed away from the main crossroad.
building("WILD_WORLD_Hospital", Vector3.new(-120, 14, 105),
    Vector3.new(58, 28, 42), Color3.fromRGB(225, 228, 230), Color3.fromRGB(185, 55, 60))
sign("HOSPITAL", Vector3.new(-120, 34, 83), Color3.fromRGB(150, 40, 45))
part("HospitalRedCrossVertical", Vector3.new(3, 12, 1),
    Vector3.new(-120, 29, 82), Color3.fromRGB(210, 45, 50), Enum.Material.Neon)
part("HospitalRedCrossHorizontal", Vector3.new(12, 3, 1),
    Vector3.new(-120, 29, 82), Color3.fromRGB(210, 45, 50), Enum.Material.Neon)

building("WILD_WORLD_PoliceStation", Vector3.new(120, 11, -105),
    Vector3.new(48, 22, 38), Color3.fromRGB(175, 190, 205), Color3.fromRGB(35, 55, 85))
sign("POLICE", Vector3.new(120, 28, -125), Color3.fromRGB(25, 55, 100))

building("WILD_WORLD_School", Vector3.new(-120, 10, -105),
    Vector3.new(55, 20, 42), Color3.fromRGB(220, 195, 145), Color3.fromRGB(145, 65, 45))
sign("SCHOOL", Vector3.new(-120, 26, -128), Color3.fromRGB(120, 75, 35))

building("WILD_WORLD_Market", Vector3.new(120, 10, 105),
    Vector3.new(52, 20, 40), Color3.fromRGB(190, 205, 180), Color3.fromRGB(45, 115, 75))
sign("MARKET", Vector3.new(120, 26, 83), Color3.fromRGB(35, 105, 65))

-- Public park with paths, trees and benches.
part("CentralParkGrass", Vector3.new(100, 1, 78), Vector3.new(0, -1.1, 145),
    Color3.fromRGB(75, 145, 72), Enum.Material.Grass)
part("ParkPath", Vector3.new(12, 0.3, 78), Vector3.new(0, -0.45, 145),
    Color3.fromRGB(205, 190, 155), Enum.Material.Concrete)
for i = 1, 6 do
    local x = (i % 2 == 0) and -35 or 35
    local z = 112 + math.floor((i - 1) / 2) * 27
    part("ParkTreeTrunk", Vector3.new(2, 9, 2), Vector3.new(x, 3.5, z),
        Color3.fromRGB(100, 65, 40), Enum.Material.Wood)
    local crown = part("ParkTreeCrown", Vector3.new(13, 14, 13), Vector3.new(x, 11, z),
        Color3.fromRGB(40, 125, 60), Enum.Material.Grass)
    crown.Shape = Enum.PartType.Ball
end
for i = 1, 3 do
    local z = 120 + i * 20
    part("ParkBenchSeat", Vector3.new(10, 1, 3), Vector3.new(20, 2, z),
        Color3.fromRGB(115, 75, 45), Enum.Material.Wood)
    part("ParkBenchBack", Vector3.new(10, 4, 1), Vector3.new(20, 4, z + 1),
        Color3.fromRGB(115, 75, 45), Enum.Material.Wood)
end

-- Farm fields and a barn in the western countryside.
for row = 1, 5 do
    part("FarmField", Vector3.new(38, 0.5, 15), Vector3.new(-275, -2.5, 165 + row * 18),
        (row % 2 == 0) and Color3.fromRGB(125, 105, 55) or Color3.fromRGB(145, 120, 65),
        Enum.Material.Ground)
end
building("CountrysideBarn", Vector3.new(-275, 9, 270),
    Vector3.new(42, 18, 38), Color3.fromRGB(155, 65, 48), Color3.fromRGB(80, 40, 35))
sign("FARM", Vector3.new(-275, 22, 249), Color3.fromRGB(100, 65, 35))

-- Bridge across a scenic channel on the east side of the island.
part("RiverChannel", Vector3.new(70, 4, 180), Vector3.new(300, -5, -125),
    Color3.fromRGB(35, 125, 175), Enum.Material.Water)
part("RiverBridgeDeck", Vector3.new(92, 3, 22), Vector3.new(300, -1, -125),
    Color3.fromRGB(105, 105, 110), Enum.Material.Concrete)
for _, side in ipairs({-1, 1}) do
    part("BridgeRail", Vector3.new(92, 3, 1), Vector3.new(300, 1, -125 + side * 10),
        Color3.fromRGB(205, 210, 215), Enum.Material.Metal)
    for x = -40, 40, 20 do
        part("BridgePost", Vector3.new(2, 5, 2), Vector3.new(300 + x, 2, -125 + side * 10),
            Color3.fromRGB(180, 185, 190), Enum.Material.Metal)
    end
end

-- Marina pontoons and boat berths at the harbor.
for i = 1, 3 do
    local z = 360 + i * 17
    part("MarinaDock", Vector3.new(75, 2, 8), Vector3.new(205, -2, z),
        Color3.fromRGB(115, 85, 55), Enum.Material.WoodPlanks)
    for x = 170, 240, 35 do
        part("MarinaPost", Vector3.new(2, 8, 2), Vector3.new(x, -4, z),
            Color3.fromRGB(80, 60, 40), Enum.Material.Wood)
    end
end
sign("WILD WORLD MARINA", Vector3.new(205, 8, 345), Color3.fromRGB(25, 80, 110))

print("[WILD WORLD] World expansion landmarks generated.")
