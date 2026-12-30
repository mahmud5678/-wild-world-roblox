-- WILD WORLD | Owner Admin System (server-authoritative)
-- Install as a Script in ServerScriptService.
local Players=game:GetService("Players")
local Lighting=game:GetService("Lighting")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local CareerStore=DataStoreService:GetDataStore("WildWorldCareer_V2")
local OWNER_USERNAME="nadim19686"
local ownerUserId
local tournament={active=false,prize=0,title="WILD WORLD Tournament"}
local function resolveOwner()
 local ok,id=pcall(function() return Players:GetUserIdFromNameAsync(OWNER_USERNAME) end)
 if ok and typeof(id)=="number" then ownerUserId=id else warn("[WILD WORLD] Owner lookup failed; admin disabled.") end
end
resolveOwner()
local function isOwner(p) return ownerUserId~=nil and p.UserId==ownerUserId end
local function findPlayer(name)
 name=string.lower(name or "")
 for _,p in ipairs(Players:GetPlayers()) do if string.lower(p.Name)==name or string.lower(p.DisplayName)==name then return p end end
end
local function remote(name)
 local r=ReplicatedStorage:FindFirstChild(name)
 if not r then r=Instance.new("RemoteEvent"); r.Name=name; r.Parent=ReplicatedStorage end
 return r
end
local announcement=remote("WildWorldAdminAnnouncement")
local commandEvent=remote("WildWorldAdminCommand")
local function announce(msg) announcement:FireAllClients(tostring(msg)); print("[WILD WORLD]",msg) end
local function creditsOf(p)
 local s=p:FindFirstChild("leaderstats"); local v=s and s:FindFirstChild("Credits")
 if v and v:IsA("IntValue") then return v end
end
local function rootOf(p) local c=p.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function handleCommand(player,raw)
 if not isOwner(player) or typeof(raw)~="string" or #raw>220 then return end
 raw=string.gsub(raw,"^%s+","")
 if string.sub(string.lower(raw),1,4)=="/ww " then raw=string.sub(raw,5) end
 local args={}; for word in string.gmatch(raw,"%S+") do table.insert(args,word) end
 local cmd=string.lower(args[1] or ""); local target=findPlayer(args[2])
 if cmd=="help" then announce("[ADMIN] help | day/night/noon/sunset | rain/clear | announce message | gift player amount | setcredits player amount | giftbank player amount | setbank player amount | speed player 16-100 | jump player 25-150 | heal/respawn/freeze/unfreeze/bring/goto/kick player | tournament start/winner/cancel")
 elseif cmd=="day" then Lighting.ClockTime=14; Lighting.Brightness=2; announce("Daytime enabled.")
 elseif cmd=="night" then Lighting.ClockTime=0; Lighting.Brightness=0.7; announce("Nighttime enabled.")
 elseif cmd=="noon" then Lighting.ClockTime=12; announce("Noon enabled.")
 elseif cmd=="sunset" then Lighting.ClockTime=18.2; announce("Sunset enabled.")
 elseif cmd=="rain" then workspace:SetAttribute("WildWorldWeather","Rain"); announce("Rain selected.")
 elseif cmd=="clear" then workspace:SetAttribute("WildWorldWeather","Clear"); announce("Clear weather selected.")
 elseif cmd=="announce" then local msg=table.concat(args," ",2); if msg~="" then announce("[OWNER] "..msg) end
 elseif cmd=="gift" or cmd=="credits" or cmd=="setcredits" then
  local amount=tonumber(args[3]); local v=target and creditsOf(target)
  if not v then announce("Player/Credits unavailable.")
  elseif not amount or amount<(cmd=="setcredits" and 0 or 1) or amount>(cmd=="setcredits" and 100000000 or 1000000) then announce("Invalid Credits amount.")
  else amount=math.floor(amount); if cmd=="setcredits" then v.Value=amount else v.Value+=amount end; announce(target.Name.." Credits: "..v.Value) end
 elseif cmd=="giftbank" or cmd=="setbank" then
  local amount=tonumber(args[3])
  local stats=target and target:FindFirstChild("leaderstats")
  local bank=stats and stats:FindFirstChild("Bank")
  if not target or not bank or not bank:IsA("IntValue") then
   announce("Player/Bank unavailable. Target must be online.")
  elseif not amount or amount<(cmd=="setbank" and 0 or 1) or amount>(cmd=="setbank" and 100000000 or 1000000) then
   announce("Invalid Bank amount.")
  else
   amount=math.floor(amount)
   local ok,updated=pcall(function()
    return CareerStore:UpdateAsync("career_"..target.UserId,function(old)
     old=typeof(old)=="table" and old or {}
     local current=math.max(0,math.floor(tonumber(old.bank) or bank.Value))
     old.bank=cmd=="setbank" and amount or math.clamp(current+amount,0,2000000000)
     return old
    end)
   end)
   if ok and typeof(updated)=="table" then
    bank.Value=math.max(0,math.floor(tonumber(updated.bank) or 0))
    announce(target.Name.." Bank balance saved: "..bank.Value.." Credits.")
   else
    announce("Bank update failed to save. No change was applied in-game.")
   end
  end
 elseif cmd=="speed" or cmd=="jump" then
  local amount=tonumber(args[3]); local h=target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
  local lo=cmd=="speed" and 16 or 25; local hi=cmd=="speed" and 100 or 150
  if not h then announce("Player character unavailable.")
  elseif not amount or amount<lo or amount>hi then announce("Value must be "..lo.."-"..hi..".")
  elseif cmd=="speed" then h.WalkSpeed=amount; announce(target.Name.." speed set.")
  else h.UseJumpPower=true; h.JumpPower=amount; announce(target.Name.." jump set.") end
 elseif cmd=="heal" then local h=target and target.Character and target.Character:FindFirstChildOfClass("Humanoid"); if h then h.Health=h.MaxHealth; announce(target.Name.." healed.") else announce("Character unavailable.") end
 elseif cmd=="respawn" then if target then target:LoadCharacter(); announce(target.Name.." respawned.") else announce("Player not found.") end
 elseif cmd=="freeze" or cmd=="unfreeze" then local r=target and rootOf(target); if r then r.Anchored=(cmd=="freeze"); announce(target.Name.." updated.") else announce("Character unavailable.") end
 elseif cmd=="bring" or cmd=="goto" then local a=rootOf(player); local b=target and rootOf(target); if a and b then if cmd=="bring" then b.CFrame=a.CFrame*CFrame.new(3,0,0) else a.CFrame=b.CFrame*CFrame.new(3,0,0) end; announce("Teleport complete.") else announce("Character unavailable.") end
 elseif cmd=="kick" then if target and target~=player then target:Kick(table.concat(args," ",3)~="" and table.concat(args," ",3) or "Removed by game owner."); announce(target.Name.." kicked.") else announce("Choose another online player.") end
 elseif cmd=="tournament" then
  local action=string.lower(args[2] or "")
  if action=="start" then local prize=tonumber(args[3]); if tournament.active then announce("Tournament already active.") elseif not prize or prize<0 or prize>1000000 then announce("Prize must be 0-1000000.") else tournament.active=true; tournament.prize=math.floor(prize); tournament.title=table.concat(args," ",4); if tournament.title=="" then tournament.title="WILD WORLD Tournament" end; announce("[TOURNAMENT] "..tournament.title.." started. Prize "..tournament.prize.." Credits.") end
  elseif action=="winner" then local v=target and creditsOf(target); if not tournament.active then announce("No active tournament.") elseif not v then announce("Winner must be online.") else v.Value+=tournament.prize; announce("[WINNER] "..target.Name.." wins "..tournament.prize.." Credits!"); tournament.active=false; tournament.prize=0; tournament.title="WILD WORLD Tournament" end
  elseif action=="cancel" then tournament.active=false; tournament.prize=0; tournament.title="WILD WORLD Tournament"; announce("Tournament cancelled.")
  else announce("Use tournament start 500 Race Cup | tournament winner username | tournament cancel") end
 else announce("Unknown command. Type help.") end
end
commandEvent.OnServerEvent:Connect(handleCommand)
Players.PlayerAdded:Connect(function(p)
 p.Chatted:Connect(function(m) handleCommand(p,m) end)
 if isOwner(p) then task.delay(2,function() if p.Parent==Players then announce("[ADMIN] The game admin has joined the server!") end end) end
end)
for _,p in ipairs(Players:GetPlayers()) do p.Chatted:Connect(function(m) handleCommand(p,m) end) end
print("[WILD WORLD] Owner admin loaded.")
