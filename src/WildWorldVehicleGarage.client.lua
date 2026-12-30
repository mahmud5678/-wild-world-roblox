-- WILD WORLD | Mobile Vehicle Garage V1
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local remote=ReplicatedStorage:WaitForChild("WildWorldVehicleEvent",30)
if not remote then warn("Vehicle remote missing");return end
local gui=Instance.new("ScreenGui");gui.Name="WildWorldVehicleGarage";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local function make(class,props,parent) local o=Instance.new(class);for k,v in pairs(props) do o[k]=v end;o.Parent=parent;return o end
local open=make("TextButton",{Name="GarageButton",Text="🚗 GARAGE",TextSize=14,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(35,75,115),Size=UDim2.fromOffset(118,44),Position=UDim2.new(1,-130,0.68,0)},gui)
make("UICorner",{CornerRadius=UDim.new(0,10)},open)
local panel=make("Frame",{Size=UDim2.fromOffset(235,230),Position=UDim2.new(1,-245,0.5,0),AnchorPoint=Vector2.new(0,0.5),BackgroundColor3=Color3.fromRGB(18,28,42),Visible=false},gui)
make("UICorner",{CornerRadius=UDim.new(0,14)},panel)
make("TextLabel",{Size=UDim2.new(1,-45,0,32),Position=UDim2.fromOffset(10,5),BackgroundTransparency=1,Text="VEHICLE GARAGE",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},panel)
local close=make("TextButton",{Size=UDim2.fromOffset(30,28),Position=UDim2.new(1,-36,0,6),Text="×",TextSize=22,BackgroundColor3=Color3.fromRGB(140,55,55),TextColor3=Color3.new(1,1,1)},panel)
local status=make("TextLabel",{Size=UDim2.new(1,-16,0,24),Position=UDim2.fromOffset(8,38),BackgroundTransparency=1,Text="Choose a vehicle to spawn.",TextColor3=Color3.fromRGB(210,225,240),TextSize=11,Font=Enum.Font.Gotham,TextWrapped=true},panel)
for i,item in ipairs({{"bike","🏍  CITY BIKE"},{"car","🚗  STREET CAR"},{"bus","🚌  CITY BUS"},{"van","🚐  DELIVERY VAN"}}) do
 local b=make("TextButton",{Size=UDim2.new(1,-16,0,32),Position=UDim2.fromOffset(8,64+(i-1)*36),Text=item[2],TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(42,78,105),Font=Enum.Font.GothamBold,TextSize=12},panel)
 make("UICorner",{CornerRadius=UDim.new(0,7)},b);b.Activated:Connect(function() remote:FireServer("spawn",item[1]);panel.Visible=false end)
end
local exit=make("TextButton",{Size=UDim2.new(1,-16,0,30),Position=UDim2.fromOffset(8,210-30),Text="RETURN / REMOVE VEHICLE",TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(135,65,55),Font=Enum.Font.GothamBold,TextSize=10},panel)
-- Move exit button to bottom of panel without overlapping the fourth vehicle option.
exit.Position=UDim2.fromOffset(8,210-30)
exit.Activated:Connect(function() remote:FireServer("exit") end)
open.Activated:Connect(function() panel.Visible=not panel.Visible end)
close.Activated:Connect(function() panel.Visible=false end)
local controls=make("Frame",{Size=UDim2.fromOffset(230,150),Position=UDim2.new(1,-242,1,-170),BackgroundTransparency=1,Visible=false},gui)
local function control(text,x,y,w,h)
 local b=make("TextButton",{Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(x,y),Text=text,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(30,75,110),Font=Enum.Font.GothamBold,TextSize=16},controls)
 make("UICorner",{CornerRadius=UDim.new(0,10)},b);return b
end
local forward=control("▲",82,0,66,54);local reverse=control("▼",82,94,66,48)
local left=control("◀",8,48,66,48);local right=control("▶",156,48,66,48)
local throttle,steer=0,0
local held={}
local function send()
 local t=(held.forward and 1 or 0)-(held.reverse and 1 or 0)
 local s=(held.right and 1 or 0)-(held.left and 1 or 0)
 throttle=t;steer=s;remote:FireServer("input",t,s)
end
local function bind(button,key)
 button.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then held[key]=true;send() end end)
 local function release(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then held[key]=false;send() end end
 button.InputEnded:Connect(release)
end
bind(forward,"forward");bind(reverse,"reverse");bind(left,"left");bind(right,"right")
UserInputService.InputEnded:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
  local changed=false;for k in pairs(held) do held[k]=false;changed=true end;if changed then send() end
 end
end)
remote.OnClientEvent:Connect(function(kind,message)
 if kind=="spawned" then status.Text=message.." spawned. Use ▲ ▼ ◀ ▶ controls.";controls.Visible=true
 elseif kind=="notice" then status.Text=tostring(message) end
end)
player.CharacterAdded:Connect(function() controls.Visible=false;held={};throttle=0;steer=0 end)
