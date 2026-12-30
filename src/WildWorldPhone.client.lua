-- WILD WORLD | Mobile Phone, Job Board, Map and Road Guidance
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local jobsFolder = workspace:WaitForChild("WILD_WORLD_JOBS", 30)
if not jobsFolder then warn("WILD WORLD jobs folder not found"); return end

local gui = Instance.new("ScreenGui")
gui.Name = "WildWorldPhone"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local open = make("TextButton", {
    Name="PhoneButton", Text="📱 PHONE", TextSize=15, Font=Enum.Font.GothamBold,
    TextColor3=Color3.new(1,1,1), BackgroundColor3=Color3.fromRGB(28,45,65),
    Size=UDim2.fromOffset(112,46), Position=UDim2.new(1,-124,0.58,0),
    AnchorPoint=Vector2.new(0,0), AutoButtonColor=true
}, gui)
make("UICorner",{CornerRadius=UDim.new(0,12)},open)

local panel = make("Frame",{
    Name="PhonePanel", Size=UDim2.fromOffset(330,490), Position=UDim2.new(1,-340,0.5,0),
    AnchorPoint=Vector2.new(0,0.5), BackgroundColor3=Color3.fromRGB(17,25,38),
    Visible=false
},gui)
make("UICorner",{CornerRadius=UDim.new(0,18)},panel)
make("UIStroke",{Color=Color3.fromRGB(75,130,180),Thickness=2},panel)
local header = make("TextLabel",{Size=UDim2.new(1,-20,0,34),Position=UDim2.fromOffset(10,8),BackgroundTransparency=1,
    Text="WILD WORLD  |  SMARTPHONE",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=16},panel)
local close = make("TextButton",{Size=UDim2.fromOffset(32,30),Position=UDim2.new(1,-40,0,8),Text="×",
    TextSize=24,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(145,55,55)},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},close)

local stats = player:WaitForChild("leaderstats",20)
local info = make("TextLabel",{Size=UDim2.new(1,-20,0,42),Position=UDim2.fromOffset(10,45),BackgroundColor3=Color3.fromRGB(32,48,65),
    TextColor3=Color3.fromRGB(230,240,255),Font=Enum.Font.GothamSemibold,TextSize=12,TextWrapped=true},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},info)

local mapTitle = make("TextLabel",{Size=UDim2.new(1,-20,0,22),Position=UDim2.fromOffset(10,92),BackgroundTransparency=1,
    Text="CITY MAP  •  ROADS & GPS ROUTE",TextColor3=Color3.fromRGB(110,210,255),Font=Enum.Font.GothamBold,TextSize=12},panel)
local map = make("Frame",{Size=UDim2.fromOffset(290,190),Position=UDim2.fromOffset(20,116),BackgroundColor3=Color3.fromRGB(40,70,60),ClipsDescendants=true},panel)
make("UICorner",{CornerRadius=UDim.new(0,10)},map)
-- Main road grid shown on the phone map.
make("Frame",{Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,0.49,-5),BackgroundColor3=Color3.fromRGB(85,90,95),BorderSizePixel=0},map)
make("Frame",{Size=UDim2.fromOffset(10,190),Position=UDim2.new(0.49,-5,0,0),BackgroundColor3=Color3.fromRGB(85,90,95),BorderSizePixel=0},map)
for i=1,5 do
    make("Frame",{Size=UDim2.new(1,0,0,2),Position=UDim2.new(0,0,i/6,0),BackgroundColor3=Color3.fromRGB(65,95,75),BorderSizePixel=0},map)
end
local route = make("Frame",{Name="GPSRoute",AnchorPoint=Vector2.new(0,0.5),Size=UDim2.fromOffset(0,4),Position=UDim2.fromOffset(0,0),
    BackgroundColor3=Color3.fromRGB(255,205,55),BorderSizePixel=0,Visible=false},map)
local playerDot = make("Frame",{Size=UDim2.fromOffset(10,10),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(70,190,255),BorderSizePixel=0},map)
make("UICorner",{CornerRadius=UDim.new(1,0)},playerDot)
local route2 = make("Frame",{Name="GPSRoute2",AnchorPoint=Vector2.new(0,0.5),Size=UDim2.fromOffset(0,4),Position=UDim2.fromOffset(0,0),BackgroundColor3=Color3.fromRGB(255,205,55),BorderSizePixel=0,Visible=false},map)
local targetDot = make("Frame",{Size=UDim2.fromOffset(10,10),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(255,90,70),BorderSizePixel=0,Visible=false},map)
make("UICorner",{CornerRadius=UDim.new(1,0)},targetDot)
local gpsText = make("TextLabel",{Size=UDim2.new(1,-20,0,24),Position=UDim2.fromOffset(10,310),BackgroundTransparency=1,
    Text="Choose a job below to set GPS.",TextColor3=Color3.new(1,1,1),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true},panel)
local jobsTitle = make("TextLabel",{Size=UDim2.new(1,-20,0,22),Position=UDim2.fromOffset(10,337),BackgroundTransparency=1,
    Text="AVAILABLE JOBS  •  TAP TO NAVIGATE",TextColor3=Color3.fromRGB(110,210,255),Font=Enum.Font.GothamBold,TextSize=11},panel)
local list = make("ScrollingFrame",{Size=UDim2.new(1,-20,0,115),Position=UDim2.fromOffset(10,362),BackgroundColor3=Color3.fromRGB(27,39,55),
    BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=5},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},list)
local layout = make("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},list)
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() list.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+8) end)

local jobs = {
    {"Ride Driver","uber",180},{"Bike Delivery","bike",150},{"Office Assistant","office",120},
    {"Mall Staff","mall",130},{"Airport Crew","airport",170},{"Airport Ticket Agent","ticket",155},
    {"Baggage Handler","baggage",145},{"Airport Ground Staff","ground",195},
    {"Office Receptionist","reception",125},{"Office Accountant","accountant",165},
    {"Mall Cashier","cashier",135},{"Mall Stock Manager","stock",155},{"Food Court Staff","foodcourt",140},
    {"Farm Worker","farm",110}
}
local targetPosition = nil
local function mapPoint(pos)
    return Vector2.new(math.clamp((pos.X+380)/760,0,1)*map.AbsoluteSize.X, math.clamp((pos.Z+380)/760,0,1)*map.AbsoluteSize.Y)
end
for index,job in ipairs(jobs) do
    local button=make("TextButton",{Size=UDim2.new(1,-8,0,28),BackgroundColor3=Color3.fromRGB(42,63,86),Text=job[1].."   •   +"..job[3].." Credits   ›",
        TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamSemibold,TextSize=11,LayoutOrder=index},list)
    make("UICorner",{CornerRadius=UDim.new(0,6)},button)
    button.Activated:Connect(function()
        local desk=jobsFolder:FindFirstChild(job[2].."_JobDesk")
        if desk then
            targetPosition=desk.Position
            gpsText.Text="GPS: "..job[1].." desk • Follow the yellow route, then use the desk prompt."
        end
    end)
end

local function refreshInfo()
    local bank=stats and stats:FindFirstChild("Bank")
    local rank=stats and stats:FindFirstChild("Rank")
    local active=player:GetAttribute("WildWorldActiveJob")
    info.Text="BANK: "..tostring(bank and bank.Value or 0).." Credits   |   RANK: "..tostring(rank and rank.Value or "Newcomer")..
        (active and ("\nACTIVE: "..active) or "\nNo active job")
end
local function updateTarget()
    local activeDestination=player:GetAttribute("WildWorldJobDestination")
    if typeof(activeDestination)=="Vector3" then
        targetPosition=activeDestination
        gpsText.Text="GPS: Active job destination • Follow the yellow road route."
    elseif not player:GetAttribute("WildWorldActiveJob") and player:GetAttribute("WildWorldJobDestination")==nil then
        -- Keep a selected job-desk waypoint until the player reaches it.
    end
end
player:GetAttributeChangedSignal("WildWorldJobDestination"):Connect(updateTarget)
player:GetAttributeChangedSignal("WildWorldActiveJob"):Connect(function()
    refreshInfo()
    updateTarget()
end)
if stats then
    for _,name in ipairs({"Bank","Rank"}) do
        local value=stats:WaitForChild(name,25)
        if value then value.Changed:Connect(refreshInfo) end
    end
end
open.Activated:Connect(function() panel.Visible=not panel.Visible; refreshInfo() end)
close.Activated:Connect(function() panel.Visible=false end)

RunService.RenderStepped:Connect(function()
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if root then
        local p=mapPoint(root.Position)
        playerDot.Position=UDim2.fromOffset(p.X,p.Y)
        if targetPosition then
            local t=mapPoint(targetPosition)
            targetDot.Position=UDim2.fromOffset(t.X,t.Y)
            targetDot.Visible=true
            local delta=t-p
            route.Position=UDim2.fromOffset(p.X,p.Y)
            route.Size=UDim2.fromOffset(delta.Magnitude,4)
            route.Rotation=math.deg(math.atan2(delta.Y,delta.X))
            local elbow=Vector2.new(t.X,p.Y)
            local first=elbow-p
            route.Position=UDim2.fromOffset(p.X,p.Y)
            route.Size=UDim2.fromOffset(first.Magnitude,4)
            route.Rotation=math.deg(math.atan2(first.Y,first.X))
            local second=t-elbow
            route2.Position=UDim2.fromOffset(elbow.X,elbow.Y)
            route2.Size=UDim2.fromOffset(second.Magnitude,4)
            route2.Rotation=math.deg(math.atan2(second.Y,second.X))
            route.Visible=first.Magnitude>1
            route2.Visible=second.Magnitude>1
        else
            targetDot.Visible=false
            route.Visible=false
            route2.Visible=false
        end
    end
end)
refreshInfo()
print("[WILD WORLD] Mobile phone, job list and GPS map loaded.")
