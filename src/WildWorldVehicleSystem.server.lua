-- WILD WORLD | Arcade Vehicle Fleet V1
-- Install as a Script in ServerScriptService.
-- Touch-friendly prototype fleet: Bike, Car, Bus and Delivery Van.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local Workspace=game:GetService("Workspace")

local remote=ReplicatedStorage:FindFirstChild("WildWorldVehicleEvent") or Instance.new("RemoteEvent")
remote.Name="WildWorldVehicleEvent"; remote.Parent=ReplicatedStorage
local folder=Workspace:FindFirstChild("WILD_WORLD_VEHICLES") or Instance.new("Folder")
folder.Name="WILD_WORLD_VEHICLES"; folder.Parent=Workspace
local active={}
local lastSpawn={}
local definitions={
 bike={label="City Bike",speed=28,turn=95,color=Color3.fromRGB(235,165,35),width=3,length=7},
 car={label="Street Car",speed=42,turn=72,color=Color3.fromRGB(35,135,220),width=7,length=13},
 bus={label="City Bus",speed=30,turn=48,color=Color3.fromRGB(235,190,45),width=8,length=22},
 van={label="Delivery Van",speed=36,turn=65,color=Color3.fromRGB(235,235,225),width=7,length=14},
}
local function part(parent,name,size,cf,color,material,shape)
 local p=Instance.new("Part"); p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true;p.CanCollide=false
 p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
 if shape then p.Shape=shape end;p.Parent=parent;return p
end
local function build(player,kind)
 local d=definitions[kind]; if not d then return end
 local old=active[player.UserId]; if old and old.model then old.model:Destroy() end
 local model=Instance.new("Model");model.Name=player.Name.."_"..d.label:gsub("%s","");model.Parent=folder
 local character=player.Character;local root=character and character:FindFirstChild("HumanoidRootPart")
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not root or not humanoid or humanoid.Health<=0 then return end
 local base=root.CFrame*CFrame.new(0,0,-14)
 local _,yaw,_=base:ToOrientation()
 base=CFrame.new(base.Position.X,4,base.Position.Z)*CFrame.Angles(0,yaw,0)
 local chassis=part(model,"Chassis",Vector3.new(d.width,1,d.length),base,d.color,Enum.Material.Metal)
 model.PrimaryPart=chassis
 if kind=="bike" then
  part(model,"Frame",Vector3.new(.45,.6,4),base*CFrame.new(0,1,0),Color3.fromRGB(35,35,35),Enum.Material.Metal)
  for _,z in ipairs({-2.5,2.5}) do part(model,"Wheel",Vector3.new(1.1,1.1,.35),base*CFrame.new(0,0,z),Color3.fromRGB(25,25,25),Enum.Material.Rubber,Enum.PartType.Cylinder) end
  part(model,"Handlebar",Vector3.new(2,.18,.18),base*CFrame.new(0,1.4,-2),Color3.fromRGB(35,35,35),Enum.Material.Metal)
 else
  part(model,"Body",Vector3.new(d.width*.94,2,d.length*.65),base*CFrame.new(0,1.4,1),d.color,Enum.Material.Metal)
  part(model,"Cabin",Vector3.new(d.width*.78,2,d.length*.34),base*CFrame.new(0,3,-d.length*.18),kind=="bus" and Color3.fromRGB(70,145,185) or Color3.fromRGB(80,155,190),Enum.Material.Glass)
  for _,x in ipairs({-d.width/2-.05,d.width/2+.05}) do
   for _,z in ipairs({-d.length*.32,d.length*.32}) do
    part(model,"Wheel",Vector3.new(1.5,2,2),base*CFrame.new(x,0,z),Color3.fromRGB(25,25,25),Enum.Material.Rubber,Enum.PartType.Cylinder)
   end
  end
 end
 local seat=Instance.new("VehicleSeat");seat.Name="DriverSeat";seat.Size=Vector3.new(2,1,2);seat.CFrame=base*CFrame.new(0,2,-d.length*.12)
 seat.Anchored=true;seat.CanCollide=false;seat.Transparency=1;seat.Parent=model
 active[player.UserId]={model=model,seat=seat,kind=kind,throttle=0,steer=0,lastInput=0,speed=0}
 local hum=character and character:FindFirstChildOfClass("Humanoid")
 if hum then task.defer(function() if seat.Parent and hum.Parent then seat:Sit(hum) end end) end
 remote:FireClient(player,"spawned",d.label)
end
remote.OnServerEvent:Connect(function(player,action,a,b)
 if action=="spawn" then
  if typeof(a)~="string" or not definitions[a] then return end
  local now=os.clock()
  if now-(lastSpawn[player.UserId] or 0)<2 then return end
  lastSpawn[player.UserId]=now
  build(player,a)
 elseif action=="input" then
  local v=active[player.UserId];if not v or typeof(a)~="number" or typeof(b)~="number" then return end
  local character=player.Character
  local humanoid=character and character:FindFirstChildOfClass("Humanoid")
  if not humanoid or v.seat.Occupant~=humanoid then
   v.throttle=0;v.steer=0
   return
  end
  if os.clock()-v.lastInput<.025 then return end
  v.lastInput=os.clock();v.throttle=math.clamp(a,-1,1);v.steer=math.clamp(b,-1,1)
 elseif action=="exit" then
  local v=active[player.UserId];if v and v.seat.Occupant then v.seat.Occupant.Sit=false end
  if v and v.model then v.model:Destroy() end;active[player.UserId]=nil
 end
end)
RunService.Heartbeat:Connect(function(dt)
 for userId,v in pairs(active) do
  if not v.model.Parent then active[userId]=nil
  else
   local occupant=v.seat.Occupant
   if not occupant then v.throttle=0;v.steer=0 end
   local d=definitions[v.kind]
   local desired=v.throttle*d.speed
   v.speed += (desired-v.speed)*math.min(1,dt*2.8)
   local pivot=v.model:GetPivot()
   local turn=-v.steer*math.rad(d.turn)*dt*math.clamp(math.abs(v.speed)/12,0,1)
   v.model:PivotTo(pivot*CFrame.Angles(0,turn,0)*CFrame.new(0,0,-v.speed*dt))
  end
 end
end)
local function clearVehicle(player)
 local v=active[player.UserId]
 if v then
  if v.seat and v.seat.Occupant then v.seat.Occupant.Sit=false end
  if v.model then v.model:Destroy() end
 end
 active[player.UserId]=nil
end
Players.PlayerRemoving:Connect(function(p) clearVehicle(p);lastSpawn[p.UserId]=nil end)
Players.PlayerAdded:Connect(function(p)
 p.CharacterRemoving:Connect(function() clearVehicle(p) end)
end)
for _,p in ipairs(Players:GetPlayers()) do
 p.CharacterRemoving:Connect(function() clearVehicle(p) end)
end
print("[WILD WORLD] Arcade fleet loaded: bike, car, bus, delivery van.")
