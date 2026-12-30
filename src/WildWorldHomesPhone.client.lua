-- WILD WORLD | Homes phone app
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.

local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remote=ReplicatedStorage:WaitForChild("WildWorldHomesEvent",30)
if not remote then warn("Homes remote missing"); return end

local gui=Instance.new("ScreenGui")
gui.Name="WildWorldHomesPhone"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local function make(class,props,parent)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local open=make("TextButton",{Name="HomesButton",Text="🏠 HOMES",TextSize=14,Font=Enum.Font.GothamBold,
    TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(35,85,115),
    Size=UDim2.fromOffset(112,44),Position=UDim2.new(1,-124,0.68,0)},gui)
make("UICorner",{CornerRadius=UDim.new(0,10)},open)
local panel=make("Frame",{Size=UDim2.fromOffset(310,330),Position=UDim2.new(0.5,-155,0.5,-165),
    BackgroundColor3=Color3.fromRGB(18,28,42),Visible=false},gui)
make("UICorner",{CornerRadius=UDim.new(0,16)},panel)
make("UIStroke",{Color=Color3.fromRGB(80,150,190),Thickness=2},panel)
make("TextLabel",{Size=UDim2.new(1,-50,0,36),Position=UDim2.fromOffset(12,8),BackgroundTransparency=1,
    Text="WILD WORLD • MY HOME",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,
    TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},panel)
local close=make("TextButton",{Size=UDim2.fromOffset(32,30),Position=UDim2.new(1,-40,0,8),Text="×",
    TextSize=23,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(145,55,55)},panel)
local info=make("TextLabel",{Size=UDim2.new(1,-20,0,48),Position=UDim2.fromOffset(10,48),
    BackgroundColor3=Color3.fromRGB(34,50,68),TextColor3=Color3.fromRGB(225,240,255),
    Font=Enum.Font.GothamSemibold,TextSize=12,TextWrapped=true},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},info)
local status=make("TextLabel",{Size=UDim2.new(1,-20,0,32),Position=UDim2.fromOffset(10,100),
    BackgroundTransparency=1,Text="Choose a home to purchase.",TextColor3=Color3.fromRGB(255,220,125),
    Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true},panel)
local buttons={}
local options={
    {tier=1,text="STARTER HOME • 5,000 CREDITS"},
    {tier=2,text="FAMILY HOUSE • 15,000 CREDITS"},
    {tier=3,text="LUXURY VILLA • 50,000 CREDITS"},
}
for i,item in ipairs(options) do
    local b=make("TextButton",{Size=UDim2.new(1,-20,0,38),Position=UDim2.fromOffset(10,140+(i-1)*45),
        Text=item.text,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(45,85,105),
        Font=Enum.Font.GothamBold,TextSize=10},panel)
    make("UICorner",{CornerRadius=UDim.new(0,8)},b)
    buttons[item.tier]=b
    b.Activated:Connect(function() remote:FireServer("buy",item.tier) end)
end
local home=make("TextButton",{Size=UDim2.new(1,-20,0,38),Position=UDim2.fromOffset(10,280),
    Text="GO TO MY HOME",TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(35,130,85),
    Font=Enum.Font.GothamBold,TextSize=12},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},home)
home.Activated:Connect(function() remote:FireServer("teleport") end)
open.Activated:Connect(function()
    panel.Visible=not panel.Visible
    if panel.Visible then remote:FireServer("get") end
end)
close.Activated:Connect(function() panel.Visible=false end)
remote.OnClientEvent:Connect(function(kind,tier,bank,message)
    if kind~="state" then return end
    tier=tonumber(tier) or 0
    info.Text="BANK: "..tostring(bank or 0).." Credits  |  HOME: "..({"None","Starter","Family","Luxury"})[math.clamp(tier+1,1,4)]
    for i,b in pairs(buttons) do
        if i<=tier then b.Text="OWNED • "..options[i].text
        elseif i==tier+1 then b.Text="UPGRADE • "..options[i].text
        else b.Text="LOCKED • "..options[i].text end
        b.Active=(i==tier+1); b.AutoButtonColor=(i==tier+1)
        b.BackgroundColor3=i<=tier and Color3.fromRGB(45,105,75) or (i==tier+1 and Color3.fromRGB(45,85,105) or Color3.fromRGB(55,55,60))
    end
    status.Text=message or "Choose your next home upgrade."
end)
