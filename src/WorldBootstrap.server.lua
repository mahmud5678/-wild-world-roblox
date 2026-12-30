-- WILD WORLD starter map
-- Put this Script in ServerScriptService in Roblox Studio.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local old = Workspace:FindFirstChild("WILD_WORLD_GENERATED")
if old then old:Destroy() end

local world = Instance.new("Folder")
world.Name = "WILD_WORLD_GENERATED"
world.Parent = Workspace

local function part(name, size, pos, color, material)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position = name, size, pos
    p.Anchored, p.Color = true, color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Parent = world
    return p
end

part("Island", Vector3.new(700,12,700), Vector3.new(0,-8,0), Color3.fromRGB(75,145,75), Enum.Material.Grass)
part("Ocean", Vector3.new(1800,8,1800), Vector3.new(0,-19,0), Color3.fromRGB(25,115,175), Enum.Material.Water)
part("MainRoadNS", Vector3.new(26,1,620), Vector3.new(0,0,0), Color3.fromRGB(55,55,55), Enum.Material.Asphalt)
part("MainRoadEW", Vector3.new(620,1,26), Vector3.new(0,0,0), Color3.fromRGB(55,55,55), Enum.Material.Asphalt)

-- Town
for x=-3,3 do
 for z=-2,2 do
  if x~=0 and z~=0 then
   local h=18+((x*x+z*z)%4)*9
   part("TownBuilding",Vector3.new(34,h,34),Vector3.new(x*58,h/2,z*58),Color3.fromRGB(155,165,180),Enum.Material.Concrete)
  end
 end
end

-- Village
for i=1,12 do
 local x=-210-((i-1)%3)*48
 local z=-180+math.floor((i-1)/3)*95
 part("VillageHouse",Vector3.new(30,20,28),Vector3.new(x,10,z),Color3.fromRGB(218,190,145),Enum.Material.WoodPlanks)
 part("Roof",Vector3.new(34,5,32),Vector3.new(x,22,z),Color3.fromRGB(120,55,45),Enum.Material.Slate)
end

-- Northern forest
for i=1,65 do
 local x=-285+((i*47)%570)
 local z=-285+((i*83)%120)
 local h=12+(i%5)*2
 part("TreeTrunk",Vector3.new(4,h,4),Vector3.new(x,h/2,z),Color3.fromRGB(95,65,40),Enum.Material.Wood)
 local crown=part("TreeCrown",Vector3.new(15,18,15),Vector3.new(x,h+7,z),Color3.fromRGB(35,115,55),Enum.Material.Grass)
 crown.Shape=Enum.PartType.Ball
end

-- Airport
part("AirportRunway",Vector3.new(260,1,48),Vector3.new(225,0,105),Color3.fromRGB(45,45,48),Enum.Material.Asphalt)
part("AirportTerminal",Vector3.new(75,18,32),Vector3.new(220,9,165),Color3.fromRGB(190,200,210),Enum.Material.Concrete)
for i=-5,5 do
 part("RunwayMarking",Vector3.new(3,0.2,20),Vector3.new(225+i*20,0.7,105),Color3.fromRGB(245,245,235),Enum.Material.Neon)
end

-- Beach and harbor
part("Beach",Vector3.new(560,2,65),Vector3.new(0,-1,300),Color3.fromRGB(225,205,145),Enum.Material.Sand)
part("HarborPier",Vector3.new(18,3,105),Vector3.new(125,0,345),Color3.fromRGB(110,80,55),Enum.Material.WoodPlanks)

local spawn=Instance.new("SpawnLocation")
spawn.Name="WorldSpawn"
spawn.Size=Vector3.new(12,1,12)
spawn.Position=Vector3.new(0,2,0)
spawn.Anchored=true
spawn.Neutral=true
spawn.Parent=world

task.spawn(function()
 while true do
  Lighting.ClockTime=(Lighting.ClockTime+0.03)%24
  task.wait(1)
 end
end)

print("WILD WORLD starter map generated.")
