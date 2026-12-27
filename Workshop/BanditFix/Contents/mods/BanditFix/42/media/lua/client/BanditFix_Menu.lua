-- The Bandits right-click function errors before it reaches the spawn entry when
-- there is no clicked square, or a bandit near the cursor has no brain or program.
-- Run it protected, then add whatever entries it did not get to.

require "BanditMenu"

local original = BanditMenu.WorldContextMenuPre

local function findSquare(player, worldobjects)
    local square = BanditCompatibility.GetClickedSquare()
    if square then return square end
    for _, object in ipairs(worldobjects) do
        if object:getSquare() then return object:getSquare() end
    end
    return player:getCurrentSquare()
end

local function addMissingOptions(playerID, context, worldobjects)
    local debug = isDebugEnabled()
    if not (debug or isAdmin()) then return end
    if context:getOptionFromName("Spawn Bandit Clan") then return end

    local player = getSpecificPlayer(playerID)
    local square = findSquare(player, worldobjects)
    if not square then return end

    if debug then
        if not context:getOptionFromName("[DGB] Bandit Map") then
            context:addOption("[DGB] Bandit Map", player, BanditMenu.Map)
        end
        if not context:getOptionFromName("[DGB] Remove All Bandits") then
            context:addOption("[DGB] Remove All Bandits", player, BanditMenu.BanditFlush, square)
        end
    end

    BanditCustom.Load()
    local option = context:addOption("Spawn Bandit Clan")
    local menu = context:getNew(context)
    context:addSubMenu(option, menu)
    for cid, clan in pairs(BanditCustom.ClanGetAllSorted()) do
        menu:addOption("Clan " .. clan.general.name, player, BanditMenu.SpawnClan, square, cid)
    end
end

local function safeMenu(playerID, context, worldobjects, test)
    local ok, err = pcall(original, playerID, context, worldobjects, test)
    if not ok then
        print("[BanditFix] Bandits menu failed: " .. tostring(err))
    end
    addMissingOptions(playerID, context, worldobjects)
end

Events.OnPreFillWorldObjectContextMenu.Remove(original)
Events.OnPreFillWorldObjectContextMenu.Add(safeMenu)
