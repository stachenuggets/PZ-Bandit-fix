-- No bandit may spawn inside a safehouse (admin "safezones" included) or a non-PvP zone.
if isClient() then return end

require "BanditCompatibility"
require "BanditServerSpawner"

local function isSafeZone(x, y)
    x, y = math.floor(x), math.floor(y)
    local houses = SafeHouse.getSafehouseList()
    for i = 0, houses:size() - 1 do
        local h = houses:get(i)
        if x >= h:getX() and x < h:getX() + h:getW() and y >= h:getY() and y < h:getY() + h:getH() then
            return true
        end
    end
    local zones = NonPvpZone.getAllZones()
    for i = 0, zones:size() - 1 do
        local z = zones:get(i)
        if x >= z:getX() and x < z:getX2() and y >= z:getY() and y < z:getY2() then
            return true
        end
    end
    return false
end

local function blocked(x, y)
    if not isSafeZone(x, y) then return false end
    print("[BanditFix] blocked a bandit spawn in a safe zone at " .. math.floor(x) .. "," .. math.floor(y))
    return true
end

-- Set while restoring a friendly bandit, so companions can come back inside their own safehouse.
local allowFriendly = false

local addZombies = BanditCompatibility.AddZombiesInOutfit
BanditCompatibility.AddZombiesInOutfit = function(x, y, ...)
    if not allowFriendly and blocked(x, y) then return ArrayList.new() end
    return addZombies(x, y, ...)
end

local spawner = BanditServer.Spawner

local restore = spawner.Restore
spawner.Restore = function(player, brain)
    allowFriendly = not (brain.hostile or brain.hostileP)
    local ok, result = pcall(restore, player, brain)
    allowFriendly = false
    if not ok then error(result) end
    return result
end

-- Individual does not cope with an empty spawn result, and Virtual creates no body yet,
-- so both are checked before they run.
for _, name in ipairs({ "Individual", "Virtual" }) do
    local original = spawner[name]
    spawner[name] = function(player, args)
        local x = args.x or (player and player:getX())
        local y = args.y or (player and player:getY())
        if x and y and blocked(x, y) then return end
        return original(player, args)
    end
end
