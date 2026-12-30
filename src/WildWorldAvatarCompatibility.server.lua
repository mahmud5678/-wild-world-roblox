-- WILD WORLD | Native Roblox Avatar Compatibility
-- Place this Script in ServerScriptService.
-- IMPORTANT: Do not add a custom StarterCharacter model. Roblox must load each
-- player's own account avatar so bundles, layered clothing, accessories and body
-- packages remain the player's choice.

local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")

-- Keep Roblox's normal character/appearance pipeline enabled.
Players.CharacterAutoLoads = true
StarterPlayer.LoadCharacterAppearance = true

local function markAvatarReady(player, character)
    if player.Character ~= character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        humanoid = character:WaitForChild("Humanoid", 10)
    end
    if not humanoid or player.Character ~= character then return end

    -- Do not replace the HumanoidDescription or force a body type/scale.
    -- Roblox has already applied the player's current avatar appearance.
    character:SetAttribute("WildWorldAvatarReady", true)
    player:SetAttribute("WildWorldAvatarReady", true)
end

local function setupPlayer(player)
    player.CharacterAppearanceLoaded:Connect(function(character)
        markAvatarReady(player, character)
    end)

    -- CharacterAppearanceLoaded can fire before this script connects for a
    -- player who is already in the server (e.g. during script reload in Studio).
    local character = player.Character
    if character and player:HasAppearanceLoaded() then
        task.defer(markAvatarReady, player, character)
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end
Players.PlayerAdded:Connect(setupPlayer)

print("[WILD WORLD] Native Roblox player avatars enabled.");
