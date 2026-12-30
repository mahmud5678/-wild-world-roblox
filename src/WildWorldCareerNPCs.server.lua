-- WILD WORLD | Career NPCs V1
-- Place as a Script in ServerScriptService.
-- NPCs open the existing career phone; job rank/pay validation stays server-side.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local careerEvent = ReplicatedStorage:WaitForChild("WildWorldCareerEvent", 30)
if not careerEvent then
    warn("[WILD WORLD] Career NPCs: WildWorldCareerEvent was not found.")
    return
end

local old = Workspace:FindFirstChild("WILD_WORLD_CAREER_NPCS")
if old then old:Destroy() end
local folder = Instance.new("Folder")
folder.Name = "WILD_WORLD_CAREER_NPCS"
folder.Parent = Workspace

local npcData = {
    {name="Alex Morgan", role="Career Advisor", place=Vector3.new(0, 3, -155), color=Color3.fromRGB(40, 115, 175), message="Welcome! I can show you every career and its rank requirement."},
    {name="Mia Carter", role="Delivery Supervisor", place=Vector3.new(22, 3, 55), color=Color3.fromRGB(55, 145, 95), message="Looking for delivery or transport work? Open the career list."},
    {name="Noah Brooks", role="Farm Manager", place=Vector3.new(-275, 3, 245), color=Color3.fromRGB(145, 105, 55), message="Farm careers are available to new players too."},
    {name="Olivia Reed", role="Hospital Reception", place=Vector3.new(-120, 3, 105), color=Color3.fromRGB(185, 65, 75), message="Hospital careers unlock as your rank increases."},
    {name="Ethan Cole", role="Mall Manager", place=Vector3.new(150, 3, 30), color=Color3.fromRGB(145, 95, 175), message="The mall has several roles. Check the career phone."},
    {name="Sophia Lane", role="Hotel Manager", place=Vector3.new(420, 3, 420), color=Color3.fromRGB(185, 145, 75), message="Welcome to the Grand Hotel. Explore the available careers."},
    {name="Lucas Gray", role="Airport Coordinator", place=Vector3.new(220, 3, 205), color=Color3.fromRGB(55, 135, 155), message="Airport jobs include ground operations and pilot careers."},
    {name="Ava Stone", role="Workshop Mechanic", place=Vector3.new(420, 3, -420), color=Color3.fromRGB(115, 125, 135), message="Interested in vehicle work? Check the job list."},
    {name="Mason Hill", role="Construction Foreman", place=Vector3.new(-650, 3, 250), color=Color3.fromRGB(190, 145, 45), message="Construction careers require experience and higher ranks."},
    {name="Grace Park", role="Fire Station Officer", place=Vector3.new(650, 3, -250), color=Color3.fromRGB(185, 75, 55), message="Public service careers are listed in your career phone."},
}

local function makePart(model, name, size, position, color, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Color = color
    p.Anchored = true
    p.CanCollide = false
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    if shape then p.Shape = shape end
    p.Parent = model
    return p
end

for index, data in ipairs(npcData) do
    local model = Instance.new("Model")
    model.Name = "CareerNPC_" .. index
    model.Parent = folder

    local root = makePart(model, "HumanoidRootPart", Vector3.new(2, 2, 1), data.place, Color3.new(1, 1, 1))
    root.Transparency = 1
    local torso = makePart(model, "Torso", Vector3.new(2, 2, 1), data.place + Vector3.new(0, 1.5, 0), data.color)
    local head = makePart(model, "Head", Vector3.new(1.35, 1.35, 1.35), data.place + Vector3.new(0, 3.2, 0), Color3.fromRGB(230, 190, 155), Enum.PartType.Ball)
    local leftArm = makePart(model, "Left Arm", Vector3.new(0.7, 2, 0.7), data.place + Vector3.new(-1.35, 1.5, 0), data.color)
    local rightArm = makePart(model, "Right Arm", Vector3.new(0.7, 2, 0.7), data.place + Vector3.new(1.35, 1.5, 0), data.color)
    local leftLeg = makePart(model, "Left Leg", Vector3.new(0.8, 2, 0.8), data.place + Vector3.new(-0.5, -0.5, 0), Color3.fromRGB(45, 55, 70))
    local rightLeg = makePart(model, "Right Leg", Vector3.new(0.8, 2, 0.8), data.place + Vector3.new(0.5, -0.5, 0), Color3.fromRGB(45, 55, 70))

    local humanoid = Instance.new("Humanoid")
    humanoid.DisplayName = data.name .. " • " .. data.role
    humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
    humanoid.NameDisplayDistance = 35
    humanoid.Parent = model
    model.PrimaryPart = root

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "TalkToCareerAdvisor"
    prompt.ActionText = "Talk"
    prompt.ObjectText = data.name .. " - " .. data.role
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = head

    prompt.Triggered:Connect(function(player)
        if not player or player.Parent ~= Players then return end
        local character = player.Character
        local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
        if not playerRoot or (playerRoot.Position - root.Position).Magnitude > 16 then return end
        careerEvent:FireClient(player, "openPhone", data.message)
    end)
end

print("[WILD WORLD] Career NPC network loaded: " .. #npcData .. " advisors.")
