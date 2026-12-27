-- Living Hordes (ZombieMigration) removes any zombie it did not tag whose mod data
-- is empty, after 10 seconds. Bandits keeps a bandit's brain in global mod data, so
-- the server-side body is empty. Writing one key on the body makes Living Hordes
-- treat it as another mod's zombie and leave it alone.

local INTERVAL_MS = 1000
local lastRun = 0

local function isBandit(zombie)
    local id = BanditUtils.GetZombieID(zombie)
    local cluster = GetBanditClusterData(id)
    if cluster and cluster[id] then return true end
    -- only Bandits dresses zombies in Naked* outfits
    local outfit = zombie:getOutfitName()
    return outfit ~= nil and string.sub(outfit, 1, 5) == "Naked"
end

local function protectBandits()
    if isClient() then return end

    local now = getTimestampMs()
    if now - lastRun < INTERVAL_MS then return end
    lastRun = now

    local cell = getCell()
    if not cell then return end

    local zombies = cell:getZombieList()
    local count = 0
    for i = 0, zombies:size() - 1 do
        local zombie = zombies:get(i)
        if zombie and not zombie:isDead() then
            local md = zombie:getModData()
            if not md.BanditFix and isBandit(zombie) then
                md.BanditFix = true
                count = count + 1
            end
        end
    end

    if count > 0 then
        print("[BanditFix] protected " .. count .. " bandit(s)")
    end
end

Events.OnTick.Add(protectBandits)
