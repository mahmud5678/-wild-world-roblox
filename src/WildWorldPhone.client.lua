-- WILD WORLD | Smartphone Career App V2
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.

local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local remote=ReplicatedStorage:WaitForChild("WildWorldCareerEvent",30)
if not remote then warn("Career remote missing"); return end
local gui=Instance.new("ScreenGui"); gui.Name="WildWorldPhone"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local function make(class,props,parent)
    local o=Instance.new(class); for k,v in pairs(props) do o[k]=v end; o.Parent=parent; return o
end
local open=make("TextButton",{Text="📱 PHONE",TextSize=15,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1),
    BackgroundColor3=Color3.fromRGB(28,45,65),Size=UDim2.fromOffset(112,46),Position=UDim2.new(1,-124,0.58,0)},gui)
make("UICorner",{CornerRadius=UDim.new(0,12)},open)
local panel=make("Frame",{Size=UDim2.fromOffset(345,565),Position=UDim2.new(1,-355,0.5,0),AnchorPoint=Vector2.new(0,0.5),
    BackgroundColor3=Color3.fromRGB(17,25,38),Visible=false},gui)
make("UICorner",{CornerRadius=UDim.new(0,18)},panel); make("UIStroke",{Color=Color3.fromRGB(75,130,180),Thickness=2},panel)
make("TextLabel",{Size=UDim2.new(1,-55,0,32),Position=UDim2.fromOffset(12,8),BackgroundTransparency=1,
    Text="WILD WORLD PHONE",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=16,TextXAlignment=Enum.TextXAlignment.Left},panel)
local close=make("TextButton",{Size=UDim2.fromOffset(32,30),Position=UDim2.new(1,-40,0,8),Text="×",TextSize=24,
    TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(145,55,55)},panel)
local stats=player:WaitForChild("leaderstats",20)
local summary=make("TextLabel",{Size=UDim2.new(1,-20,0,48),Position=UDim2.fromOffset(10,45),BackgroundColor3=Color3.fromRGB(32,48,65),
    TextColor3=Color3.fromRGB(230,240,255),Font=Enum.Font.GothamSemibold,TextSize=12,TextWrapped=true},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},summary)
local status=make("TextLabel",{Size=UDim2.new(1,-20,0,34),Position=UDim2.fromOffset(10,98),BackgroundTransparency=1,
    Text="Choose your career. You decide when to work.",TextColor3=Color3.fromRGB(255,220,120),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true},panel)
local map=make("Frame",{Size=UDim2.new(1,-20,0,145),Position=UDim2.fromOffset(10,132),BackgroundColor3=Color3.fromRGB(40,70,60),ClipsDescendants=true},panel)
make("UICorner",{CornerRadius=UDim.new(0,9)},map)
make("Frame",{Size=UDim2.new(1,0,0,9),Position=UDim2.new(0,0,0.49,-4),BackgroundColor3=Color3.fromRGB(85,90,95),BorderSizePixel=0},map)
make("Frame",{Size=UDim2.fromOffset(9,145),Position=UDim2.new(0.49,-4,0,0),BackgroundColor3=Color3.fromRGB(85,90,95),BorderSizePixel=0},map)
local you=make("Frame",{Size=UDim2.fromOffset(9,9),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=Color3.fromRGB(70,190,255)},map)
make("UICorner",{CornerRadius=UDim.new(1,0)},you)
local route=make("Frame",{AnchorPoint=Vector2.new(0,0.5),Size=UDim2.fromOffset(0,4),BackgroundColor3=Color3.fromRGB(255,205,55),BorderSizePixel=0,Visible=false},map)
local dest=make("Frame",{Size=UDim2.fromOffset(9,9),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=Color3.fromRGB(255,90,70),Visible=false},map)
make("UICorner",{CornerRadius=UDim.new(1,0)},dest)
local gps=make("TextLabel",{Size=UDim2.new(1,-20,0,22),Position=UDim2.fromOffset(10,280),BackgroundTransparency=1,
    Text="MAP: Select a job to show its workplace.",TextColor3=Color3.new(1,1,1),Font=Enum.Font.Gotham,TextSize=10,TextWrapped=true},panel)
local timeTitle=make("TextLabel",{Size=UDim2.new(1,-20,0,20),Position=UDim2.fromOffset(10,302),BackgroundTransparency=1,
    Text="CHOOSE SHIFT LENGTH",TextColor3=Color3.fromRGB(110,210,255),Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left},panel)
local duration=10
local durationButtons={}
for i,mins in ipairs({5,10,20}) do
    local b=make("TextButton",{Size=UDim2.fromOffset(95,28),Position=UDim2.fromOffset(10+(i-1)*105,324),
        Text=mins.." MIN",TextColor3=Color3.new(1,1,1),BackgroundColor3=mins==duration and Color3.fromRGB(30,130,95) or Color3.fromRGB(45,65,85),
        Font=Enum.Font.GothamBold,TextSize=11},panel)
    make("UICorner",{CornerRadius=UDim.new(0,7)},b); durationButtons[mins]=b
    b.Activated:Connect(function()
        duration=mins
        for n,button in pairs(durationButtons) do button.BackgroundColor3=n==duration and Color3.fromRGB(30,130,95) or Color3.fromRGB(45,65,85) end
    end)
end
local start=make("TextButton",{Size=UDim2.new(1,-20,0,30),Position=UDim2.fromOffset(10,358),Text="START SELECTED CAREER SHIFT",
    TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(35,125,85),Font=Enum.Font.GothamBold,TextSize=11},panel)
make("UICorner",{CornerRadius=UDim.new(0,7)},start)
local stop=make("TextButton",{Size=UDim2.new(1,-20,0,30),Position=UDim2.fromOffset(10,393),Text="END CURRENT SHIFT",
    TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(150,65,55),Font=Enum.Font.GothamBold,TextSize=11},panel)
make("UICorner",{CornerRadius=UDim.new(0,7)},stop)
local listTitle=make("TextLabel",{Size=UDim2.new(1,-20,0,20),Position=UDim2.fromOffset(10,428),BackgroundTransparency=1,
    Text="CAREERS • LOCKED JOBS NEED HIGHER RANK",TextColor3=Color3.fromRGB(110,210,255),Font=Enum.Font.GothamBold,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left},panel)
local list=make("ScrollingFrame",{Size=UDim2.new(1,-20,0,102),Position=UDim2.fromOffset(10,450),BackgroundColor3=Color3.fromRGB(27,39,55),
    BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=5},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},list)
local layout=make("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},list)
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() list.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+8) end)
local allJobs,selected={},nil
local workplace=nil
local function updateSummary()
    local bank=stats and stats:FindFirstChild("Bank")
    local rank=stats and stats:FindFirstChild("Rank")
    local earnings=stats and stats:FindFirstChild("JobEarnings")
    local total=earnings and earnings.Value or 0
    local thresholds={{"Beginner",0},{"Worker",500},{"Skilled",2500},{"Professional",8000},{"Expert",20000},{"Elite",50000}}
    local nextRank,nextValue=nil,nil
    for _,entry in ipairs(thresholds) do
        if total<entry[2] then nextRank,nextValue=entry[1],entry[2]; break end
    end
    local progress=nextRank and ("NEXT: "..nextRank.." at "..nextValue.." ("..math.max(0,nextValue-total).." to go)") or "MAX RANK REACHED"
    summary.Text="BANK: "..tostring(bank and bank.Value or 0).." Credits  |  RANK: "..tostring(rank and rank.Value or "Beginner")..
        "\nCAREER EARNINGS: "..tostring(total).." Credits\n"..progress
end
local function showJobs(data,rank,total)
    allJobs=data or {}; for _,child in ipairs(list:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
    for index,job in ipairs(allJobs) do
        local locked=(job.rank>({Beginner=0,Worker=1,Skilled=2,Professional=3,Expert=4,Elite=5})[rank or "Beginner"])
        local label=job.title.."  |  "..job.rate.."/min  |  "..(locked and "LOCKED" or "SELECT")
        local b=make("TextButton",{Size=UDim2.new(1,-8,0,28),BackgroundColor3=locked and Color3.fromRGB(65,55,58) or Color3.fromRGB(42,75,88),
            Text=label,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamSemibold,TextSize=10,LayoutOrder=index},list)
        make("UICorner",{CornerRadius=UDim.new(0,6)},b)
        b.Activated:Connect(function()
            if locked then status.Text="Locked job. Increase your career rank first."; return end
            selected=job
            local marker=workspace:FindFirstChild("WILD_WORLD_JOBS") and workspace.WILD_WORLD_JOBS:FindFirstChild(job.id.."_Workplace")
            workplace=marker and marker.Position or job.place
            local required=({"Beginner","Worker","Skilled","Professional","Expert","Elite"})[(job.rank or 0)+1]
            status.Text=job.title.." selected • "..job.rate.." Credits/min • "..required.." rank"
            gps.Text="GPS: "..job.title.." workplace • Yellow route on map."
        end)
    end
end
local function mapPoint(v) return Vector2.new(math.clamp((v.X+380)/760,0,1)*map.AbsoluteSize.X,math.clamp((v.Z+380)/760,0,1)*map.AbsoluteSize.Y) end
open.Activated:Connect(function() panel.Visible=not panel.Visible; updateSummary(); if panel.Visible then remote:FireServer("getJobs") end end)
close.Activated:Connect(function() panel.Visible=false end)
start.Activated:Connect(function() if not selected then status.Text="First select an unlocked job from the career list."; return end; remote:FireServer("start",selected.id,duration) end)
stop.Activated:Connect(function() remote:FireServer("stop") end)
remote.OnClientEvent:Connect(function(kind,a,b,c)
    if kind=="jobs" then showJobs(a,b,c)
    elseif kind=="notice" then status.Text=tostring(a)
    elseif kind=="openPhone" then
        panel.Visible=true
        updateSummary()
        status.Text=tostring(a or "Career advisor: choose a career from the list.")
        remote:FireServer("getJobs")
    end
end)
RunService.RenderStepped:Connect(function()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then you.Position=UDim2.fromOffset(mapPoint(root.Position).X,mapPoint(root.Position).Y) end
    if workplace then
        local p=mapPoint(workplace); dest.Position=UDim2.fromOffset(p.X,p.Y); dest.Visible=true
        local current=you.Position
        local startPoint=Vector2.new(current.X.Offset,current.Y.Offset)
        local delta=p-startPoint
        route.Position=UDim2.fromOffset(startPoint.X,startPoint.Y)
        route.Size=UDim2.fromOffset(delta.Magnitude,4)
        route.Rotation=math.deg(math.atan2(delta.Y,delta.X))
        route.Visible=delta.Magnitude>1
    else dest.Visible=false; route.Visible=false end
end)
if stats then
    for _,name in ipairs({"Bank","Rank","JobEarnings"}) do
        local v=stats:WaitForChild(name,25); if v then v.Changed:Connect(updateSummary) end
    end
end
updateSummary()
print("[WILD WORLD] Smartphone free-career app loaded.")
