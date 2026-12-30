-- WILD WORLD | Persistent House Ownership
-- Install as a Script in ServerScriptService.
-- Homes and Credits are fictional in-game systems.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Store = DataStoreService:GetDataStore("WildWorldCareer_V2")
local remote = ReplicatedStorage:FindFirstChild("WildWorldHomesEvent") or Instance.new("RemoteEvent")
remote.Name = "WildWorldHomesEvent"
remote.Parent = ReplicatedStorage

local folder = Workspace:FindFirstChild("WILD_WORLD_HOMES") or Instance.new("Folder")
folder.Name = "WILD_WORLD_HOMES"
folder.Parent = Workspace

local TYPES = {
    {id="small", name="Starter Home", price=5000, color=Color3.fromRGB(205,180,140), size=Vector3.new(24,12,22)},
    {id="family", name="Family House", price=15000, color=Color3.fromRGB(190,205,220), size=Vector3.new(32,15,28)},
    {id="villa", name="Luxury Villa", price=50000, color=Color3.fromRGB(225,215,185), size=Vector3.new(42,18,34)},
}
local profiles, assignedPlots, occupied = {}, {}, {}

local function bankOf(player)
    local stats = player:FindFirstChild("leaderstats")
    return stats and stats:FindFirstChild("Bank")
end

local function makePart(parent, name, size, cf, color, material)
    local p = Instance.new("Part")
    p.Name=name; p.Size=size; p.CFrame=cf; p.Anchored=true
    p.Color=color; p.Material=material or Enum.Material.SmoothPlastic
    p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=parent
    return p
end

local function createHome(player, tier, plotIndex)
    local kind=TYPES[tier]
    if not kind then return end
    local model=Instance.new("Model")
    model.Name="Home_"..player.UserId
    model:SetAttribute("OwnerUserId",player.UserId)
    model:SetAttribute("HomeType",kind.id)
    model.Parent=folder
    local col=(plotIndex-1)%6
    local row=math.floor((plotIndex-1)/6)
    local base=Vector3.new(-900+col*150,1,850+row*155)
    local size=kind.size
    local center=CFrame.new(base+Vector3.new(0,size.Y/2+1,0))
    -- Build an enterable shell instead of a solid block: floor, four walls and roof.
    local wallThickness=1.5
    local wallHeight=size.Y
    local doorWidth=3.5
    local sideWidth=(size.X-doorWidth)/2
    local floor=makePart(model,"HouseFloor",Vector3.new(size.X,1,size.Z),center*CFrame.new(0,-size.Y/2+0.5,0),Color3.fromRGB(145,125,105),Enum.Material.WoodPlanks)
    model.PrimaryPart=floor
    makePart(model,"BackWall",Vector3.new(size.X,wallHeight,wallThickness),center*CFrame.new(0,0,size.Z/2-wallThickness/2),kind.color,Enum.Material.Brick)
    makePart(model,"LeftWall",Vector3.new(wallThickness,wallHeight,size.Z),center*CFrame.new(-size.X/2+wallThickness/2,0,0),kind.color,Enum.Material.Brick)
    makePart(model,"RightWall",Vector3.new(wallThickness,wallHeight,size.Z),center*CFrame.new(size.X/2-wallThickness/2,0,0),kind.color,Enum.Material.Brick)
    makePart(model,"FrontWallLeft",Vector3.new(sideWidth,wallHeight,wallThickness),center*CFrame.new(-(doorWidth+sideWidth)/2,0,-size.Z/2+wallThickness/2),kind.color,Enum.Material.Brick)
    makePart(model,"FrontWallRight",Vector3.new(sideWidth,wallHeight,wallThickness),center*CFrame.new((doorWidth+sideWidth)/2,0,-size.Z/2+wallThickness/2),kind.color,Enum.Material.Brick)
    makePart(model,"FrontWallAboveDoor",Vector3.new(doorWidth,math.max(1,wallHeight-7),wallThickness),
        center*CFrame.new(0,3.5,-size.Z/2+wallThickness/2),kind.color,Enum.Material.Brick)
    makePart(model,"Roof",Vector3.new(size.X+3,1.5,size.Z+3),center*CFrame.new(0,size.Y/2+0.8,0),Color3.fromRGB(75,55,48),Enum.Material.Slate)
    local door=makePart(model,"FrontDoor",Vector3.new(doorWidth-0.2,7,0.35),
        center*CFrame.new(0,-size.Y/2+3.5,-size.Z/2-0.12),Color3.fromRGB(90,55,35),Enum.Material.Wood)
    door.CanCollide=true
    local doorPrompt=Instance.new("ProximityPrompt")
    doorPrompt.ActionText="Open Door"
    doorPrompt.ObjectText=player.DisplayName.."'s Home"
    doorPrompt.HoldDuration=0
    doorPrompt.MaxActivationDistance=10
    doorPrompt.RequiresLineOfSight=false
    doorPrompt.Parent=door
    local doorOpen=false
    doorPrompt.Triggered:Connect(function(visitor)
        if visitor.UserId~=player.UserId then return end
        doorOpen=not doorOpen
        door.Transparency=doorOpen and 0.35 or 0
        door.CanCollide=not doorOpen
        doorPrompt.ActionText=doorOpen and "Close Door" or "Open Door"
    end)
    for _,x in ipairs({-size.X*0.28,size.X*0.28}) do
        makePart(model,"Window",Vector3.new(4,3,0.35),center*CFrame.new(x,1,-size.Z/2-0.3),Color3.fromRGB(105,190,220),Enum.Material.Glass).Transparency=0.25
    end
    makePart(model,"FrontStep",Vector3.new(7,0.6,3),center*CFrame.new(0,-size.Y/2-0.4,-size.Z/2-1.5),Color3.fromRGB(125,125,125),Enum.Material.Concrete)
    -- Simple visible interior furniture props.
    makePart(model,"LivingRoomSofa",Vector3.new(8,2,3),center*CFrame.new(-size.X/4,-size.Y/2+2,2),Color3.fromRGB(65,105,145),Enum.Material.Fabric)
    makePart(model,"Table",Vector3.new(4,1,3),center*CFrame.new(size.X/4,-size.Y/2+1.5,2),Color3.fromRGB(115,75,45),Enum.Material.Wood)
    makePart(model,"Bed",Vector3.new(7,1.2,9),center*CFrame.new(size.X/4,-size.Y/2+1.2,size.Z/4),Color3.fromRGB(225,225,235),Enum.Material.Fabric)
    makePart(model,"KitchenCounter",Vector3.new(7,2.4,2),center*CFrame.new(-size.X/4,-size.Y/2+1.7,size.Z/2-4),Color3.fromRGB(175,180,185),Enum.Material.Marble)
    makePart(model,"KitchenCabinet",Vector3.new(7,3,1.2),center*CFrame.new(-size.X/4,-size.Y/2+4.1,size.Z/2-4),Color3.fromRGB(120,85,55),Enum.Material.Wood)
    makePart(model,"BedsideTable",Vector3.new(2.5,2,2.5),center*CFrame.new(size.X/4+5,-size.Y/2+1.5,size.Z/4),Color3.fromRGB(115,75,45),Enum.Material.Wood)
    local ceilingLight=makePart(model,"CeilingLight",Vector3.new(5,0.25,5),center*CFrame.new(0,size.Y/2-0.3,0),Color3.fromRGB(255,244,205),Enum.Material.Neon)
    ceilingLight.CanCollide=false
    local pointLight=Instance.new("PointLight")
    pointLight.Name="InteriorLight"; pointLight.Brightness=1.4; pointLight.Range=22; pointLight.Color=Color3.fromRGB(255,238,205)
    pointLight.Parent=ceilingLight
    local sign=makePart(model,"OwnerSign",Vector3.new(10,3,0.5),center*CFrame.new(0,size.Y/2+2,-size.Z/2-2),Color3.fromRGB(25,55,75),Enum.Material.SmoothPlastic)
    local gui=Instance.new("SurfaceGui"); gui.Face=Enum.NormalId.Front; gui.Parent=sign
    local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1
    label.Text=player.DisplayName.."'s Home"; label.TextColor3=Color3.new(1,1,1); label.TextScaled=true
    label.Font=Enum.Font.GothamBold; label.Parent=gui
    return model, base+Vector3.new(0,4,0)
end

local function sendState(player, message)
    local profile=profiles[player.UserId]
    local bank=bankOf(player)
    if not profile then return end
    remote:FireClient(player,"state",profile.tier or 0,bank and bank.Value or 0,message or "")
end

local function save(player)
    local profile=profiles[player.UserId]
    if not profile then return end
    local ok,err=pcall(function()
        Store:UpdateAsync("career_"..player.UserId,function(old)
            old=typeof(old)=="table" and old or {}
            old.homeTier=profile.tier or 0
            return old
        end)
    end)
    if not ok then warn("[WILD WORLD] Home save failed: "..tostring(err)) end
end

local function loadPlayer(player)
    local deadline=os.clock()+30
    while player.Parent and not player:GetAttribute("WildWorldCareerReady") and os.clock()<deadline do task.wait(0.25) end
    if not player.Parent then return end
    local ok,data=pcall(function() return Store:GetAsync("career_"..player.UserId) end)
    if not ok then warn("[WILD WORLD] Home data load failed for "..player.Name); return end
    local tier=typeof(data)=="table" and math.clamp(math.floor(tonumber(data.homeTier) or 0),0,3) or 0
    profiles[player.UserId]={tier=tier}
    local plot
    for i=1,24 do if not occupied[i] then plot=i; break end end
    if not plot then
        remote:FireClient(player,"state",tier,(bankOf(player) and bankOf(player).Value or 0),"All home plots are busy in this server. Your ownership is saved.")
        return
    end
    occupied[plot]=player.UserId; assignedPlots[player.UserId]=plot
    if tier>0 then
        local model,pos=createHome(player,tier,plot)
        profiles[player.UserId].model=model; profiles[player.UserId].spawn=pos
    end
    sendState(player,"Welcome to WILD WORLD Homes.")
end

Players.PlayerAdded:Connect(loadPlayer)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(loadPlayer,p) end
Players.PlayerRemoving:Connect(function(player)
    save(player)
    local profile=profiles[player.UserId]
    if profile and profile.model then profile.model:Destroy() end
    local plot=assignedPlots[player.UserId]
    if plot then occupied[plot]=nil end
    profiles[player.UserId]=nil; assignedPlots[player.UserId]=nil
end)
task.spawn(function()
    while true do task.wait(60); for _,p in ipairs(Players:GetPlayers()) do task.spawn(save,p) end end
end)
game:BindToClose(function() for _,p in ipairs(Players:GetPlayers()) do save(p) end end)

remote.OnServerEvent:Connect(function(player, action, requestedTier)
    local profile=profiles[player.UserId]
    if not profile then return end
    if action=="get" then sendState(player); return end
    if action=="teleport" then
        if not profile.spawn then sendState(player,"Buy a home first."); return end
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if root then root.CFrame=CFrame.new(profile.spawn+Vector3.new(0,3,0)) end
        sendState(player,"Welcome home!")
        return
    end
    if action~="buy" then return end
    local tier=tonumber(requestedTier)
    if not tier or tier%1~=0 or tier<1 or tier>3 then return end
    local current=profile.tier or 0
    if tier~=current+1 then sendState(player,"Buy the next home upgrade in order."); return end
    local bank=bankOf(player)
    if not bank then sendState(player,"Bank is still loading. Try again."); return end
    local cost=TYPES[tier].price-(current>0 and TYPES[current].price or 0)
    if bank.Value<cost then sendState(player,"Not enough Credits. You need "..cost.." Credits for this upgrade."); return end
    local plot=assignedPlots[player.UserId]
    if not plot then sendState(player,"No free home plot in this server."); return end
    -- Atomically charge the bank and record home ownership in the SAME DataStore key.
    -- This prevents a saved house with an uncharged bank balance after a server crash.
    local ok,updated=pcall(function()
        return Store:UpdateAsync("career_"..player.UserId,function(old)
            old=typeof(old)=="table" and old or {}
            local savedTier=math.clamp(math.floor(tonumber(old.homeTier) or 0),0,3)
            local savedBank=math.max(0,math.floor(tonumber(old.bank) or 0))
            if savedTier~=current or savedBank<cost then return nil end
            old.bank=savedBank-cost
            old.homeTier=tier
            return old
        end)
    end)
    if not ok or typeof(updated)~="table" or updated.homeTier~=tier then
        sendState(player,"Purchase could not be saved. No Credits were charged. Please try again.")
        return
    end
    bank.Value=math.max(0,math.floor(tonumber(updated.bank) or 0))
    if profile.model then profile.model:Destroy() end
    local model,pos=createHome(player,tier,plot)
    profile.tier=tier; profile.model=model; profile.spawn=pos
    sendState(player,"Purchased "..TYPES[tier].name.."! Bank and home saved together.")
end)

print("[WILD WORLD] Persistent home ownership system loaded.")
