-- WILD WORLD | Free Career System V2
-- Install as a Script in ServerScriptService.
-- Jobs are voluntary timed shifts, not delivery missions. All currency is fictional.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CareerStore = DataStoreService:GetDataStore("WildWorldCareer_V2")
local LegacyBankStore = DataStoreService:GetDataStore("WildWorldBank_V1")
local remote = ReplicatedStorage:FindFirstChild("WildWorldCareerEvent") or Instance.new("RemoteEvent")
remote.Name = "WildWorldCareerEvent"
remote.Parent = ReplicatedStorage

local jobsFolder = Workspace:FindFirstChild("WILD_WORLD_JOBS")
if jobsFolder then jobsFolder:Destroy() end
jobsFolder = Instance.new("Folder")
jobsFolder.Name = "WILD_WORLD_JOBS"
jobsFolder.Parent = Workspace

local profiles, activeShifts, giftedCars = {}, {}, {}
local RANKS = {
    {name="Beginner", min=0}, {name="Worker", min=500},
    {name="Skilled", min=2500}, {name="Professional", min=8000},
    {name="Expert", min=20000}, {name="Elite", min=50000},
}
local function rankFor(total)
    local rank=RANKS[1].name
    for _,r in ipairs(RANKS) do if total >= r.min then rank=r.name end end
    return rank
end

local jobs = {
    -- Beginner careers
    {id="bike",title="Bike Delivery Rider",category="Delivery",rank=0,rate=95,place=Vector3.new(22,2,55)},
    {id="uber",title="Uber Ride Driver",category="Transport",rank=0,rate=120,place=Vector3.new(95,2,58),car=true},
    {id="farm",title="Farm Worker",category="Farm",rank=0,rate=85,place=Vector3.new(-275,2,245)},
    {id="clean",title="House Cleaning Worker",category="Home Services",rank=0,rate=100,place=Vector3.new(-215,2,-180)},
    {id="restaurant",title="Restaurant Crew",category="Restaurant",rank=0,rate=105,place=Vector3.new(120,2,105)},
    {id="hotel",title="Hotel Housekeeping",category="Hotel",rank=0,rate=110,place=Vector3.new(420,2,420)},
    -- Worker careers
    {id="office",title="Office Assistant",category="Office",rank=1,rate=125,place=Vector3.new(-150,2,30)},
    {id="reception",title="Office Receptionist",category="Office",rank=1,rate=135,place=Vector3.new(-175,2,45)},
    {id="mall",title="Mall Staff",category="Mall",rank=1,rate=130,place=Vector3.new(150,2,30)},
    {id="cashier",title="Mall Cashier",category="Mall",rank=1,rate=145,place=Vector3.new(175,2,45)},
    {id="foodcourt",title="Food Court Staff",category="Mall",rank=1,rate=150,place=Vector3.new(175,2,-45)},
    {id="cleaner",title="Hospital Cleaner",category="Hospital",rank=1,rate=145,place=Vector3.new(-120,2,105)},
    {id="school",title="School Assistant",category="Education",rank=1,rate=140,place=Vector3.new(-120,2,-105)},
    {id="bus",title="City Bus Driver",category="Transport",rank=1,rate=155,place=Vector3.new(350,2,0)},
    -- Skilled careers
    {id="stock",title="Mall Stock Manager",category="Mall",rank=2,rate=185,place=Vector3.new(125,2,45)},
    {id="accountant",title="Office Accountant",category="Office",rank=2,rate=200,place=Vector3.new(-125,2,45)},
    {id="airport",title="Airport Crew",category="Airport",rank=2,rate=195,place=Vector3.new(220,2,205)},
    {id="nurse",title="Hospital Nurse",category="Hospital",rank=2,rate=205,place=Vector3.new(-145,2,125)},
    {id="mechanic",title="Vehicle Mechanic",category="Workshop",rank=2,rate=190,place=Vector3.new(420,2,-420)},
    {id="security",title="Mall Security Officer",category="Security",rank=2,rate=185,place=Vector3.new(155,2,70)},
    {id="deliveryvan",title="Van Delivery Driver",category="Delivery",rank=2,rate=200,place=Vector3.new(500,2,250)},
    -- Professional careers
    {id="ticket",title="Airport Ticket Agent",category="Airport",rank=3,rate=230,place=Vector3.new(175,2,205)},
    {id="baggage",title="Baggage Handler",category="Airport",rank=3,rate=220,place=Vector3.new(265,2,205)},
    {id="doctor",title="Hospital Doctor",category="Hospital",rank=3,rate=250,place=Vector3.new(-95,2,125)},
    {id="firefighter",title="Fire Station Officer",category="Public Service",rank=3,rate=240,place=Vector3.new(650,2,-250)},
    {id="construction",title="Construction Supervisor",category="Construction",rank=3,rate=235,place=Vector3.new(-650,2,250)},
    -- Expert careers
    {id="ground",title="Airport Ground Operations",category="Airport",rank=4,rate=280,place=Vector3.new(290,2,220)},
    {id="manager",title="Hospital Department Manager",category="Hospital",rank=4,rate=300,place=Vector3.new(-120,2,145)},
    {id="pilot",title="Airline Pilot",category="Airport",rank=5,rate=350,place=Vector3.new(225,2,180)},
}
local rankIndex = {}
for i,r in ipairs(RANKS) do rankIndex[r.name]=i-1 end

local function statsOf(p) return p:FindFirstChild("leaderstats") end
local function valueOf(p,name) local s=statsOf(p); return s and s:FindFirstChild(name) end
local function notify(p,message) remote:FireClient(p,"notice",message) end
local function setCareerStats(p)
    local profile=profiles[p.UserId]; if not profile then return end
    local s=statsOf(p); if not s then return end
    local earned=s:FindFirstChild("JobEarnings")
    if not earned then earned=Instance.new("IntValue"); earned.Name="JobEarnings"; earned.Parent=s end
    earned.Value=profile.totalEarned
    local rank=s:FindFirstChild("Rank")
    if not rank then rank=Instance.new("StringValue"); rank.Name="Rank"; rank.Parent=s end
    rank.Value=rankFor(profile.totalEarned)
end

local function save(p)
    local profile=profiles[p.UserId]; if not profile then return end
    local bank=valueOf(p,"Bank")
    if bank then profile.bank=bank.Value end
    local ok,err=pcall(function()
        CareerStore:UpdateAsync("career_"..p.UserId,function(old)
            old=typeof(old)=="table" and old or {}
            old.bank=profile.bank
            old.totalEarned=profile.totalEarned
            return old
        end)
    end)
    if not ok then warn("[WILD WORLD] Career save failed: "..tostring(err)) end
end

local function setupPlayer(p)
    local s=p:WaitForChild("leaderstats",25); if not s then return end
    local bank=s:FindFirstChild("Bank")
    if not bank then bank=Instance.new("IntValue"); bank.Name="Bank"; bank.Value=0; bank.Parent=s end
    local account=p:FindFirstChild("BankAccount") or Instance.new("StringValue")
    account.Name="BankAccount"; account.Value=string.format("WW-%08d",p.UserId%100000000); account.Parent=p
    local ok,data=pcall(function() return CareerStore:GetAsync("career_"..p.UserId) end)
    if not ok then p:Kick("Career data could not load. Please rejoin."); return end
    data=typeof(data)=="table" and data or {}
    -- Migrate balances from the previous bank-only save so existing players keep their Credits.
    if data.bank == nil then
        local legacyOk,legacyValue=pcall(function() return LegacyBankStore:GetAsync("bank_"..p.UserId) end)
        if legacyOk then data.bank=legacyValue end
    end
    profiles[p.UserId]={bank=math.clamp(math.floor(tonumber(data.bank) or 0),0,2000000000),
        totalEarned=math.clamp(math.floor(tonumber(data.totalEarned) or 0),0,2000000000)}
    bank.Value=profiles[p.UserId].bank
    setCareerStats(p)
    p:SetAttribute("WildWorldCareerReady",true)
end

Players.PlayerAdded:Connect(setupPlayer)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(setupPlayer,p) end
Players.PlayerRemoving:Connect(function(p)
    save(p); profiles[p.UserId]=nil; activeShifts[p.UserId]=nil
    local car=giftedCars[p.UserId]; if car then car:Destroy() end
    giftedCars[p.UserId]=nil
end)
task.spawn(function()
    while true do task.wait(60); for _,p in ipairs(Players:GetPlayers()) do task.spawn(save,p) end end
end)
game:BindToClose(function() for _,p in ipairs(Players:GetPlayers()) do save(p) end end)

local function makePart(parent,name,size,cf,color,material)
    local part=Instance.new("Part"); part.Name=name; part.Size=size; part.CFrame=cf
    part.Anchored=true; part.Color=color; part.Material=material or Enum.Material.SmoothPlastic
    part.TopSurface=Enum.SurfaceType.Smooth; part.BottomSurface=Enum.SurfaceType.Smooth
    part.Parent=parent; return part
end

-- Every new player receives one personal starter delivery car, also usable for Uber shifts.
local function giveStarterCar(p)
    if giftedCars[p.UserId] and giftedCars[p.UserId].Parent then return end
    local model=Instance.new("Model"); model.Name=p.Name.."_GiftedStarterCar"; model.Parent=jobsFolder
    local lane=(p.UserId%5)*13
    local origin=CFrame.new(75+lane,3,58+(math.floor(p.UserId/5)%3)*18)
    local chassis=makePart(model,"Chassis",Vector3.new(8,1,14),origin,Color3.fromRGB(30,120,190),Enum.Material.Metal)
    model.PrimaryPart=chassis
    makePart(model,"Body",Vector3.new(7.5,2,8),origin*CFrame.new(0,1.5,1),Color3.fromRGB(35,145,220),Enum.Material.Metal)
    makePart(model,"Roof",Vector3.new(6.5,1.2,5),origin*CFrame.new(0,3,1),Color3.fromRGB(25,100,175),Enum.Material.Metal)
    local seat=Instance.new("VehicleSeat"); seat.Name="DriverSeat"; seat.Size=Vector3.new(2,1,2)
    seat.CFrame=origin*CFrame.new(0,2.2,-2); seat.Anchored=true; seat.Parent=model; seat.CanCollide=false
    for _,x in ipairs({-4.1,4.1}) do for _,z in ipairs({-4.3,4.3}) do
        local wheel=makePart(model,"Wheel",Vector3.new(1.2,2.8,2.8),origin*CFrame.new(x,-0.1,z),Color3.fromRGB(25,25,28),Enum.Material.Rubber)
        wheel.Shape=Enum.PartType.Cylinder; wheel.CanCollide=false
    end end
    local conn
    conn=RunService.Heartbeat:Connect(function(dt)
        if not model.Parent then conn:Disconnect(); return end
        if seat.Occupant then
            local speed=math.clamp(seat.ThrottleFloat*34,-16,34)
            local turn=-seat.SteerFloat*math.rad(65)*dt
            model:PivotTo(model:GetPivot()*CFrame.Angles(0,turn,0)*CFrame.new(0,0,-speed*dt))
        end
    end)
    giftedCars[p.UserId]=model
    p:SetAttribute("HasStarterCar",true)
end
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(2)
        if p.Parent then giveStarterCar(p) end
    end)
end)
for _,p in ipairs(Players:GetPlayers()) do p.CharacterAdded:Connect(function() task.wait(2); if p.Parent then giveStarterCar(p) end end) end

local function sendJobs(p)
    local profile=profiles[p.UserId]; if not profile then return end
    local rank=rankFor(profile.totalEarned)
    remote:FireClient(p,"jobs",jobs,rank,profile.totalEarned)
end
local function stopShift(p,reason)
    local shift=activeShifts[p.UserId]; if not shift then return end
    activeShifts[p.UserId]=nil
    p:SetAttribute("WildWorldActiveJob",nil)
    p:SetAttribute("WildWorldJobDestination",nil)
    p:SetAttribute("WildWorldShiftEndsAt",nil)
    notify(p,reason or "Your work shift has ended.")
end

remote.OnServerEvent:Connect(function(p,action,a,b)
    if not profiles[p.UserId] then return end
    if action=="getJobs" then sendJobs(p); return end
    if action=="stop" then stopShift(p,"You ended your shift."); return end
    if action~="start" then return end
    if activeShifts[p.UserId] then notify(p,"You already have an active shift. End it before choosing another."); return end
    if typeof(a)~="string" then return end
    local job
    for _,item in ipairs(jobs) do if item.id==a then job=item; break end end
    if not job then return end
    local profile=profiles[p.UserId]
    local currentRank=rankIndex[rankFor(profile.totalEarned)] or 0
    if currentRank < job.rank then notify(p,"Locked: "..job.title.." requires "..RANKS[job.rank+1].name.." rank."); return end
    local character=p.Character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    if not root or (root.Position-job.place).Magnitude > 45 then
        notify(p,"Go to the "..job.title.." workplace marker first, then start your shift.")
        return
    end
    local minutes=tonumber(b)
    if minutes~=5 and minutes~=10 and minutes~=20 then notify(p,"Choose a 5, 10 or 20 minute shift."); return end
    local now=os.time()
    activeShifts[p.UserId]={job=job,ends=now+minutes*60,lastPay=now}
    p:SetAttribute("WildWorldActiveJob",job.title)
    p:SetAttribute("WildWorldJobDestination",job.place)
    p:SetAttribute("WildWorldShiftEndsAt",now+minutes*60)
    notify(p,"Shift started: "..job.title.." for "..minutes.." minutes. Earn "..job.rate.." Credits per minute.")
end)

-- Pay for time worked, not for touching mission markers or completing deliveries.
task.spawn(function()
    while true do
        task.wait(5)
        local now=os.time()
        for _,p in ipairs(Players:GetPlayers()) do
            local shift=activeShifts[p.UserId]
            if shift then
                local elapsed=math.min(now-shift.lastPay,60)
                if elapsed>=60 then
                    shift.lastPay=shift.lastPay+60
                    local profile=profiles[p.UserId]
                    local bank=valueOf(p,"Bank")
                    if profile and bank then
                        bank.Value=math.clamp(bank.Value+shift.job.rate,0,2000000000)
                        profile.totalEarned=math.clamp(profile.totalEarned+shift.job.rate,0,2000000000)
                        setCareerStats(p)
                        notify(p,"Pay received: +"..shift.job.rate.." Credits • "..shift.job.title)
                    end
                end
                if now>=shift.ends then
                    stopShift(p,"Shift complete! Your earned Credits are in your Bank.")
                end
            end
        end
    end
end)

-- Workplace markers double as optional task stations during the matching shift.
local taskCooldowns = {}
for _,job in ipairs(jobs) do
    local marker=makePart(jobsFolder,job.id.."_Workplace",Vector3.new(9,1,9),
        CFrame.new(job.place.X,job.place.Y,job.place.Z),Color3.fromRGB(45,125,185),Enum.Material.Neon)
    marker.Transparency=0.35
    marker:SetAttribute("CareerJobId",job.id)

    local prompt=Instance.new("ProximityPrompt")
    prompt.Name="CompleteCareerTask"
    prompt.ActionText="Complete Work Task"
    prompt.ObjectText=job.title
    prompt.HoldDuration=0.6
    prompt.MaxActivationDistance=12
    prompt.RequiresLineOfSight=false
    prompt.Parent=marker
    prompt.Triggered:Connect(function(player)
        local shift=activeShifts[player.UserId]
        local profile=profiles[player.UserId]
        local bank=valueOf(player,"Bank")
        if not shift or not profile or not bank or shift.job.id~=job.id then
            notify(player,"Start the matching career shift here before completing work tasks.")
            return
        end
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not root or (root.Position-marker.Position).Magnitude>15 then return end
        local now=os.clock()
        local last=taskCooldowns[player.UserId] or 0
        if now-last<15 then
            notify(player,"Work task cooldown: wait "..math.ceil(15-(now-last)).." seconds.")
            return
        end
        taskCooldowns[player.UserId]=now
        local reward=math.max(10,math.floor(job.rate*0.25))
        bank.Value=math.clamp(bank.Value+reward,0,2000000000)
        profile.totalEarned=math.clamp(profile.totalEarned+reward,0,2000000000)
        setCareerStats(player)
        notify(player,"Work task completed: +"..reward.." Bank Credits.")
    end)
end
local bankBuilding=makePart(jobsFolder,"WILD_WORLD_Bank",Vector3.new(34,18,26),CFrame.new(0,8,-155),
    Color3.fromRGB(65,90,125),Enum.Material.Concrete)
print("[WILD WORLD] Free career shifts, rank locks, saved career profile and gifted starter cars loaded.")
