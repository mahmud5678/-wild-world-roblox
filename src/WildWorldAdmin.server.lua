-- WILD WORLD | Owner Admin System
-- Install as a Script in ServerScriptService.
-- Owner is verified by Roblox UserId resolved from the username.

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OWNER_USERNAME = "nadim19686"
local ownerUserId = nil
local tournament = { active = false, prize = 0, title = "WILD WORLD Tournament" }

local function resolveOwner()
	local ok, id = pcall(function()
		return Players:GetUserIdFromNameAsync(OWNER_USERNAME)
	end)
	if ok and typeof(id) == "number" then
		ownerUserId = id
		print("[WILD WORLD] Owner verified:", OWNER_USERNAME, id)
	else
		warn("[WILD WORLD] Owner username lookup failed; admin commands disabled.")
	end
end
resolveOwner()

local function isOwner(player)
	return ownerUserId ~= nil and player.UserId == ownerUserId
end

local function findPlayer(name)
	name = string.lower(name or "")
	for _, p in ipairs(Players:GetPlayers()) do
		if string.lower(p.Name) == name or string.lower(p.DisplayName) == name then
			return p
		end
	end
	return nil
end

local announcement = ReplicatedStorage:FindFirstChild("WildWorldAdminAnnouncement")
if not announcement then
	announcement = Instance.new("RemoteEvent")
	announcement.Name = "WildWorldAdminAnnouncement"
	announcement.Parent = ReplicatedStorage
end

local function announce(message)
	announcement:FireAllClients(message)
	print("[WILD WORLD]", message)
end

local function getCredits(player)
	local stats = player:FindFirstChild("leaderstats")
	local value = stats and stats:FindFirstChild("Credits")
	if value and value:IsA("IntValue") then return value end
	return nil
end

local function handleCommand(player, raw)
	if not isOwner(player) then return end
	if string.sub(string.lower(raw), 1, 4) ~= "/ww " then return end

	local args = {}
	for word in string.gmatch(string.sub(raw, 5), "%S+") do
		table.insert(args, word)
	end
	local command = string.lower(args[1] or "")

	if command == "help" then
		announce("OWNER: /ww gift username amount | /ww tournament start prize [title] | /ww tournament winner username | /ww tournament cancel | /ww day | night | rain | clear | announce message")
	elseif command == "day" then
		Lighting.ClockTime = 14
		Lighting.Brightness = 2
		announce("Owner changed the world to daytime.")
	elseif command == "night" then
		Lighting.ClockTime = 0
		Lighting.Brightness = 0.7
		announce("Owner changed the world to nighttime.")
	elseif command == "rain" then
		workspace:SetAttribute("WildWorldWeather", "Rain")
		announce("Owner set weather to rain.")
	elseif command == "clear" then
		workspace:SetAttribute("WildWorldWeather", "Clear")
		announce("Owner cleared the weather.")
	elseif command == "announce" then
		local message = table.concat(args, " ", 2)
		if message ~= "" then announce("[OWNER] " .. message) end
	elseif command == "gift" or command == "credits" then
		local target = findPlayer(args[2])
		local amount = tonumber(args[3])
		if not target then announce("Gift failed: player must be online in this server."); return end
		if not amount or amount < 1 or amount > 1000000 then announce("Gift amount must be 1 to 1000000 Credits."); return end
		local credits = getCredits(target)
		if not credits then announce("Gift failed: Credits leaderboard is not ready."); return end
		amount = math.floor(amount)
		credits.Value += amount
		announce("[GIFT] " .. player.Name .. " gifted " .. target.Name .. " " .. amount .. " Credits!")
	elseif command == "tournament" then
		local action = string.lower(args[2] or "")
		if action == "start" then
			local prize = tonumber(args[3])
			if tournament.active then announce("A tournament is already active."); return end
			if not prize or prize < 0 or prize > 1000000 then announce("Prize must be 0 to 1000000 Credits."); return end
			tournament.active = true
			tournament.prize = math.floor(prize)
			tournament.title = table.concat(args, " ", 4)
			if tournament.title == "" then tournament.title = "WILD WORLD Tournament" end
			announce("[TOURNAMENT] " .. tournament.title .. " has started! Prize: " .. tournament.prize .. " Credits. Owner will announce the winner.")
		elseif action == "winner" then
			if not tournament.active then announce("There is no active tournament."); return end
			local winner = findPlayer(args[3])
			if not winner then announce("Winner must be online in this server."); return end
			local credits = getCredits(winner)
			if not credits then announce("Winner reward failed: Credits leaderboard is not ready."); return end
			credits.Value += tournament.prize
			announce("[TOURNAMENT WINNER] " .. winner.Name .. " wins " .. tournament.prize .. " Credits! Congratulations!")
			tournament.active = false
			tournament.prize = 0
			tournament.title = "WILD WORLD Tournament"
		elseif action == "cancel" then
			tournament.active = false
			tournament.prize = 0
			tournament.title = "WILD WORLD Tournament"
			announce("The tournament was cancelled by the owner.")
		else
			announce("Tournament commands: /ww tournament start 500 Race Cup | /ww tournament winner username | /ww tournament cancel")
		end
	end
end

local function connectPlayer(player)
	player.Chatted:Connect(function(message)
		handleCommand(player, message)
	end)
end
Players.PlayerAdded:Connect(connectPlayer)
for _, player in ipairs(Players:GetPlayers()) do connectPlayer(player) end

print("[WILD WORLD] Owner gifts and tournament admin loaded.")
