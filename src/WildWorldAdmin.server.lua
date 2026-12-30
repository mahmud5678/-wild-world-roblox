-- WILD WORLD Admin System
-- Install this Script in ServerScriptService.
-- Owner username supplied by the game creator: nadim19686
-- Roblox usernames are unique; the username is checked server-side.

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local MessagingService = game:GetService("MessagingService")

local OWNER_USERNAME = "nadim19686"
local ADMIN_USER_IDS = {}

local function isAdmin(player)
	return player.UserId == ADMIN_USER_IDS[OWNER_USERNAME]
end

local function setupOwnerId()
	local ok, userId = pcall(function()
		return Players:GetUserIdFromNameAsync(OWNER_USERNAME)
	end)
	if ok and typeof(userId) == "number" then
		ADMIN_USER_IDS[OWNER_USERNAME] = userId
		print("[WILD WORLD] Owner admin verified:", OWNER_USERNAME, userId)
	else
		warn("[WILD WORLD] Could not resolve owner username. Admin commands are disabled until Roblox can resolve it.")
	end
end

setupOwnerId()

local function findPlayer(name)
	name = string.lower(name or "")
	for _, player in ipairs(Players:GetPlayers()) do
		if string.lower(player.Name) == name or string.lower(player.DisplayName) == name then
			return player
		end
	end
	return nil
end

local function announce(message)
	local event = game:GetService("ReplicatedStorage"):FindFirstChild("WildWorldAdminAnnouncement")
	if not event then
		event = Instance.new("RemoteEvent")
		event.Name = "WildWorldAdminAnnouncement"
		event.Parent = game:GetService("ReplicatedStorage")
	end
	event:FireAllClients(message)
	print("[WILD WORLD ANNOUNCEMENT]", message)
end

local function handleCommand(player, raw)
	if not isAdmin(player) then
		return
	end
	if string.sub(string.lower(raw), 1, 4) ~= "/ww " then
		return
	end

	local args = {}
	for word in string.gmatch(string.sub(raw, 5), "%S+") do
		table.insert(args, word)
	end
	local command = string.lower(args[1] or "")

	if command == "help" then
		announce("Owner commands: /ww day | night | rain | clear | announce message | credits username amount")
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
		announce("Owner changed the weather to rain.")
	elseif command == "clear" then
		workspace:SetAttribute("WildWorldWeather", "Clear")
		announce("Owner cleared the weather.")
	elseif command == "announce" then
		local message = table.concat(args, " ", 2)
		if message ~= "" then
			announce("[OWNER] " .. message)
		end
	elseif command == "credits" then
		local target = findPlayer(args[2])
		local amount = tonumber(args[3])
		if target and amount and amount > 0 and amount <= 1000000 then
			local stats = target:FindFirstChild("leaderstats")
			local credits = stats and stats:FindFirstChild("Credits")
			if credits and credits:IsA("IntValue") then
				credits.Value += math.floor(amount)
				announce("Owner gave " .. target.Name .. " " .. math.floor(amount) .. " Credits.")
			end
		end
	end
end

Players.PlayerAdded:Connect(function(player)
	player.Chatted:Connect(function(message)
		handleCommand(player, message)
	end)
end)

for _, player in ipairs(Players:GetPlayers()) do
	player.Chatted:Connect(function(message)
		handleCommand(player, message)
	end)
end
