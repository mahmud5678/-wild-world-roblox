-- WILD WORLD | Global announcement notifications
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- This runs for every player, not only the admin.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local event=ReplicatedStorage:WaitForChild("WildWorldAdminAnnouncement")
local gui=Instance.new("ScreenGui")
gui.Name="WildWorldAnnouncements"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel")
label.AnchorPoint=Vector2.new(0.5,0)
label.Position=UDim2.new(0.5,0,0,18)
label.Size=UDim2.new(0.9,0,0,54)
label.BackgroundColor3=Color3.fromRGB(25,34,48)
label.BackgroundTransparency=0.08
label.TextColor3=Color3.fromRGB(255,255,255)
label.TextScaled=true
label.TextWrapped=true
label.Font=Enum.Font.GothamBold
label.Visible=false
label.Parent=gui
Instance.new("UICorner",label).CornerRadius=UDim.new(0,12)
local serial=0
event.OnClientEvent:Connect(function(message)
 serial+=1
 local current=serial
 label.Text=tostring(message)
 label.Visible=true
 task.delay(5,function() if serial==current then label.Visible=false end end)
end)
