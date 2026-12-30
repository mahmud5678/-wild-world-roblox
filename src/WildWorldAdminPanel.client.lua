-- WILD WORLD | In-game Owner Admin Panel
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
if string.lower(player.Name)~="nadim19686" then return end
local event=ReplicatedStorage:WaitForChild("WildWorldAdminCommand")
local announcements=ReplicatedStorage:WaitForChild("WildWorldAdminAnnouncement")
local gui=Instance.new("ScreenGui"); gui.Name="WildWorldOwnerPanel"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local open=Instance.new("TextButton"); open.Size=UDim2.fromOffset(112,42); open.Position=UDim2.new(1,-124,0,16); open.BackgroundColor3=Color3.fromRGB(28,35,48); open.TextColor3=Color3.new(1,1,1); open.Text="OWNER"; open.TextScaled=true; open.Parent=gui
Instance.new("UICorner",open).CornerRadius=UDim.new(0,10)
local panel=Instance.new("Frame"); panel.Size=UDim2.new(0.9,0,0,320); panel.Position=UDim2.new(0.05,0,0.5,-160); panel.BackgroundColor3=Color3.fromRGB(20,25,35); panel.Visible=false; panel.Parent=gui
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,12)
local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,-52,0,40); title.Position=UDim2.fromOffset(10,4); title.BackgroundTransparency=1; title.Text="WILD WORLD • OWNER ADMIN"; title.TextColor3=Color3.new(1,1,1); title.TextScaled=true; title.Parent=panel
local close=Instance.new("TextButton"); close.Size=UDim2.fromOffset(36,32); close.Position=UDim2.new(1,-42,0,6); close.Text="X"; close.Parent=panel
local input=Instance.new("TextBox"); input.Size=UDim2.new(1,-24,0,44); input.Position=UDim2.fromOffset(12,50); input.PlaceholderText="Type command: gift PlayerName 500"; input.Text=""; input.ClearTextOnFocus=false; input.TextScaled=true; input.Parent=panel
local run=Instance.new("TextButton"); run.Size=UDim2.new(1,-24,0,40); run.Position=UDim2.fromOffset(12,102); run.Text="RUN COMMAND"; run.TextScaled=true; run.Parent=panel
local hint=Instance.new("TextLabel"); hint.Size=UDim2.new(1,-24,0,165); hint.Position=UDim2.fromOffset(12,150); hint.BackgroundTransparency=1; hint.TextWrapped=true; hint.TextYAlignment=Enum.TextYAlignment.Top; hint.TextXAlignment=Enum.TextXAlignment.Left; hint.TextColor3=Color3.fromRGB(225,230,240); hint.TextSize=14
hint.Text="help • day • night • noon • sunset\nrain • clear • announce Hello players\ngift PlayerName 500 • setcredits PlayerName 1000\nspeed PlayerName 30 • jump PlayerName 80\nheal/respawn/freeze/unfreeze PlayerName\nbring PlayerName • goto PlayerName\nkick PlayerName reason\ntournament start 500 Race Cup\ntournament winner PlayerName • tournament cancel"
hint.Parent=panel
local function send() local s=string.gsub(input.Text,"^%s+",""); if s~="" then event:FireServer(s); input.Text="" end end
open.Activated:Connect(function() panel.Visible=not panel.Visible end)
close.Activated:Connect(function() panel.Visible=false end)
run.Activated:Connect(send)
local toast=Instance.new("TextLabel"); toast.Size=UDim2.new(0.9,0,0,48); toast.Position=UDim2.new(0.05,0,0,68); toast.BackgroundColor3=Color3.fromRGB(30,40,55); toast.TextColor3=Color3.new(1,1,1); toast.TextScaled=true; toast.TextWrapped=true; toast.Visible=false; toast.Parent=gui
announcements.OnClientEvent:Connect(function(message) toast.Text=tostring(message); toast.Visible=true; task.delay(5,function() toast.Visible=false end) end)
input.FocusLost:Connect(function(enter) if enter then send() end end)
