-- WILD WORLD | Jobs, Bank and Bike Delivery V1
-- Install as a Script in ServerScriptService.
-- All money here is fictional in-game Credits. No real bank/payment connection.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local BankStore = DataStoreService:GetDataStore("WildWorldBank_V1")
local jobFolder = Workspace:FindFirstChild("WILD_WORLD_JOBS")
if jobFolder then jobFolder:Destroy() end
jobFolder = Instance.new("Folder")
jobFolder.Name = "WILD_WORLD_JOBS"
jobFolder.Parent = Workspace

local bankLoaded = {}
local activeJobs = {}
local bikes = {}

local function part(name, size, cf, color, material, parent)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent or jobFolder
    return p
end

local function getBank(player)
    local stats = player:FindFirstChild("leaderstats")
    return stats and stats:FindFirstChild("Bank")
end

local function saveBank(player)
    if not bankLoaded[player.UserId] then return end
    local bank = getBank(player)
    if not bank then return end
    local value = math.clamp(math.floor(bank.Value), 0, 2000000000)
    local ok, err = pcall(function()
        BankStore:SetAsync("bank_" .. player.UserId, value)
    end)
    if not ok then warn("[WILD WORLD] Bank save failed for " .. player.Name .. ": " .. tostring(err)) end
end

local function setupBank(player)
    local stats = player:WaitForChild("leaderstats", 20)
    if not stats then return end
    local bank = stats:FindFirstChild("Bank")
    if not bank then
        bank = Instance.new("IntValue")
        bank.Name = "Bank"
        bank.Value = 0
        bank.Parent = stats
    end
    local account = Instance.new("StringValue")
    account.Name = "BankAccount"
    account.Value = string.format("WW-%08d", player.UserId % 100000000)
    account.Parent = player
    local earnings = stats:FindFirstChild("JobEarnings") or Instance.new("IntValue")
    earnings.Name = "JobEarnings"
    earnings.Value = 0
    earnings.Parent = stats
    local rank = stats:FindFirstChild("Rank") or Instance.new("StringValue")
    rank.Name = "Rank"
    rank.Value = "Newcomer"
    rank.Parent = stats

    local ok, value = pcall(function()
        return BankStore:GetAsync("bank_" .. player.UserId)
    end)
    if ok then
        bank.Value = math.clamp(math.floor(tonumber(value) or 0), 0, 2000000000)
        bankLoaded[player.UserId] = true
        local function refreshRank()
            local total = earnings.Value
            rank.Value = total >= 25000 and "Legend" or total >= 10000 and "Executive" or total >= 5000 and "Professional" or total >= 2000 and "Skilled" or total >= 500 and "Worker" or "Newcomer"
        end
        earnings.Changed:Connect(refreshRank)
        refreshRank()
    else
        warn("[WILD WORLD] Bank data failed for " .. player.Name .. ": " .. tostring(value))
        player:Kick("Your bank data could not load. Please rejoin.")
    end
end

Players.PlayerAdded:Connect(setupBank)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(setupBank, player) end

Players.PlayerRemoving:Connect(function(player)
    saveBank(player)
    bankLoaded[player.UserId] = nil
    activeJobs[player.UserId] = nil
    local bike = bikes[player.UserId]
    if bike then bike:Destroy() end
    bikes[player.UserId] = nil
end)

task.spawn(function()
    while true do
        task.wait(60)
        for _, player in ipairs(Players:GetPlayers()) do task.spawn(saveBank, player) end
    end
end)

local function spawnBike(player)
    local old = bikes[player.UserId]
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = player.Name .. "_DeliveryBike"
    model.Parent = jobFolder
    local origin = CFrame.new(12, 3, 72)
    local frame = part("BikeFrame", Vector3.new(0.8, 0.8, 8), origin, Color3.fromRGB(35, 95, 180), Enum.Material.Metal, model)
    model.PrimaryPart = frame

    for _, z in ipairs({-3, 3}) do
        local wheel = part("BikeWheel", Vector3.new(0.6, 4, 4), origin * CFrame.new(0, -1, z), Color3.fromRGB(25, 25, 28), Enum.Material.Rubber, model)
        wheel.Shape = Enum.PartType.Cylinder
        wheel.CanCollide = false
    end
    local seat = Instance.new("VehicleSeat")
    seat.Name = "BikeSeat"
    seat.Size = Vector3.new(2, 0.7, 2)
    seat.CFrame = origin * CFrame.new(0, 1, 0)
    seat.Anchored = true
    seat.Parent = model
    seat.CanCollide = false
    local handle = part("Handlebar", Vector3.new(4, 0.4, 0.4), origin * CFrame.new(0, 2, -2), Color3.fromRGB(45, 45, 45), Enum.Material.Metal, model)
    handle.CanCollide = false

    local connection
    connection = RunService.Heartbeat:Connect(function(dt)
        if not model.Parent then connection:Disconnect(); return end
        if seat.Occupant then
            local speed = math.clamp(seat.ThrottleFloat * 30, -12, 30)
            local turn = -seat.SteerFloat * math.rad(75) * dt
            model:PivotTo(model:GetPivot() * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -speed * dt))
        end
    end)
    bikes[player.UserId] = model
end

local jobs = {
    {id="uber", title="Ride Driver", reward=180, start=Vector3.new(22, 1, 30), finish=Vector3.new(190, 1, 185), description="Pick up a passenger and reach the City Mall taxi stand."},
    {id="bike", title="Bike Delivery", reward=150, start=Vector3.new(22, 1, 55), finish=Vector3.new(-120, 1, 105), description="Deliver a parcel to the Hospital reception."},
    {id="office", title="Office Assistant", reward=120, start=Vector3.new(-150, 1, 30), finish=Vector3.new(-120, 1, -105), description="Complete the office document run at the School office."},
    {id="mall", title="Mall Staff", reward=130, start=Vector3.new(150, 1, 30), finish=Vector3.new(120, 1, 105), description="Restock a parcel at the Market loading desk."},
    {id="airport", title="Airport Crew", reward=170, start=Vector3.new(220, 1, 205), finish=Vector3.new(285, 1, 170), description="Deliver the flight paperwork to the control tower."},
    {id="ticket", title="Airport Ticket Agent", reward=155, start=Vector3.new(175, 1, 205), finish=Vector3.new(220, 1, 180), description="Take the passenger documents to the terminal check-in desk."},
    {id="baggage", title="Baggage Handler", reward=145, start=Vector3.new(265, 1, 205), finish=Vector3.new(225, 1, 115), description="Move the luggage delivery to the airport loading area."},
    {id="ground", title="Airport Ground Staff", reward=195, start=Vector3.new(290, 1, 220), finish=Vector3.new(285, 1, 170), description="Deliver ground-service equipment to the control tower."},
    {id="reception", title="Office Receptionist", reward=125, start=Vector3.new(-175, 1, 45), finish=Vector3.new(-120, 1, -105), description="Deliver the visitor register to the school administration office."},
    {id="accountant", title="Office Accountant", reward=165, start=Vector3.new(-125, 1, 45), finish=Vector3.new(0, 1, -155), description="Take the office accounts file to the WILD WORLD Bank."},
    {id="cashier", title="Mall Cashier", reward=135, start=Vector3.new(175, 1, 45), finish=Vector3.new(120, 1, 105), description="Deliver the cash report to the market loading desk."},
    {id="stock", title="Mall Stock Manager", reward=155, start=Vector3.new(125, 1, 45), finish=Vector3.new(190, 1, 185), description="Move the stock inventory report to the City Mall taxi stand."},
    {id="foodcourt", title="Food Court Staff", reward=140, start=Vector3.new(175, 1, -45), finish=Vector3.new(120, 1, 105), description="Deliver food supplies to the market service entrance."},
    {id="farm", title="Farm Worker", reward=110, start=Vector3.new(-275, 1, 245), finish=Vector3.new(-275, 1, 165), description="Take the harvest crate to the farm field."},
}

local function makeJobPoint(job, position, isFinish)
    local marker = part(isFinish and (job.id .. "_Destination") or (job.id .. "_JobDesk"),
        Vector3.new(10, 2, 10), CFrame.new(position.X, position.Y, position.Z),
        isFinish and Color3.fromRGB(55, 165, 90) or Color3.fromRGB(40, 100, 165),
        Enum.Material.Neon)
    marker.Transparency = 0.18
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = isFinish and "Complete job" or "Start job"
    prompt.ObjectText = isFinish and (job.title .. " Destination") or (job.title .. " Job Desk")
    prompt.HoldDuration = 0.6
    prompt.MaxActivationDistance = 12
    prompt.Parent = marker
    return prompt
end

for _, job in ipairs(jobs) do
    local startPrompt = makeJobPoint(job, job.start, false)
    local finishPrompt = makeJobPoint(job, job.finish, true)

    startPrompt.Triggered:Connect(function(player)
        if activeJobs[player.UserId] then
            local current = activeJobs[player.UserId]
            if current.id == job.id then
                return
            end
            return
        end
        activeJobs[player.UserId] = {id=job.id, reward=job.reward, title=job.title}
        player:SetAttribute("WildWorldActiveJob", job.title)
        player:SetAttribute("WildWorldJobInstructions", job.description)
        player:SetAttribute("WildWorldJobDestination", job.finish)
        player:SetAttribute("WildWorldJobReward", job.reward)
        if job.id == "bike" then spawnBike(player) end
        local hint = Instance.new("Hint")
        hint.Text = "JOB STARTED: " .. job.title .. " — " .. job.description
        hint.Parent = Workspace
        task.delay(5, function() if hint.Parent then hint:Destroy() end end)
    end)

    finishPrompt.Triggered:Connect(function(player)
        local current = activeJobs[player.UserId]
        if not current or current.id ~= job.id then return end
        local bank = getBank(player)
        if not bank then return end
        bank.Value = math.clamp(bank.Value + current.reward, 0, 2000000000)
        local stats = player:FindFirstChild("leaderstats")
        local earnings = stats and stats:FindFirstChild("JobEarnings")
        if earnings then earnings.Value = math.clamp(earnings.Value + current.reward, 0, 2000000000) end
        activeJobs[player.UserId] = nil
        player:SetAttribute("WildWorldActiveJob", nil)
        player:SetAttribute("WildWorldJobInstructions", nil)
        player:SetAttribute("WildWorldJobDestination", nil)
        player:SetAttribute("WildWorldJobReward", nil)
        local bike = bikes[player.UserId]
        if bike then bike:Destroy(); bikes[player.UserId] = nil end
        local hint = Instance.new("Hint")
        hint.Text = "JOB COMPLETE: +" .. current.reward .. " Credits deposited to your WILD WORLD Bank!"
        hint.Parent = Workspace
        task.delay(5, function() if hint.Parent then hint:Destroy() end end)
    end)
end

-- Bank branch and account information prompt (virtual game currency only).
local bankBuilding = part("WILD_WORLD_Bank", Vector3.new(34, 18, 26),
    CFrame.new(0, 8, -155), Color3.fromRGB(65, 90, 125), Enum.Material.Concrete)
local bankPrompt = Instance.new("ProximityPrompt")
bankPrompt.ActionText = "View account"
bankPrompt.ObjectText = "WILD WORLD Bank"
bankPrompt.HoldDuration = 0.5
bankPrompt.MaxActivationDistance = 12
bankPrompt.Parent = bankBuilding
bankPrompt.Triggered:Connect(function(player)
    local bank = getBank(player)
    local account = player:FindFirstChild("BankAccount")
    if not bank or not account then return end
    local hint = Instance.new("Hint")
    hint.Text = "GAME BANK | Account: " .. account.Value .. " | Balance: " .. bank.Value .. " Credits"
    hint.Parent = Workspace
    task.delay(7, function() if hint.Parent then hint:Destroy() end end)
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do saveBank(player) end
end)

-- Phone map can read the same job markers and player waypoint attributes.
for _, marker in ipairs(jobFolder:GetChildren()) do
    if marker.Name:match("_JobDesk$") or marker.Name:match("_Destination$") then
        marker:SetAttribute("PhoneMapMarker", true)
    end
end

print("[WILD WORLD] Job boards, virtual bank, earnings and rank system loaded.")
