---@omw-context global
local types = require("openmw.types")
local world = require("openmw.world")
local storage = require("openmw.storage")
local async = require("openmw.async")

local dispositions = require("scripts.StrangerInAHostileLand.dispositions")
local settingsCache = require("scripts.StrangerInAHostileLand.utils.settingsCache")

local settings = settingsCache.new(
    storage.globalSection("SettingsStrangerInAHostileLand"),
    async
)

local modifiedNPCs = {}
local playerRaces = {}

local function dprint(fmt, ...)
    if settings.log then
        print(fmt:format(...))
    end
end

---@param playerRace string
---@param npcRace string
---@return number offset defaults to 0 if not configured
local function getOffset(playerRace, npcRace)
    local playerTable = dispositions[playerRace]
    if not playerTable then
        return 0
    end
    local offset = playerTable[npcRace] or 0
    return offset
end

local function onActorActive(actor)
    if not types.NPC.objectIsInstance(actor) then
        return
    end
    if modifiedNPCs[actor.id] then
        dprint("Actor '%s' already processed, skipping", actor.recordId)
        return
    end

    local npcRace = actor.type.records[actor.recordId].race
    modifiedNPCs[actor.id] = true

    for _, player in ipairs(world.players) do
        local offset = getOffset(playerRaces[player.id], npcRace)
        if offset ~= 0 then
            dprint("Applying disposition offset %d to actor '%s' (%s) for player '%s' (%s)",
                offset * settings.multiplier, actor.recordId, npcRace, player.recordId, playerRaces[player.id])
            types.NPC.modifyBaseDisposition(actor, player, offset * settings.multiplier)
        end
    end
end

local function onPlayerAdded(player)
    local playerRace = player.type.records[player.recordId].race
    dprint("Player '%s' registered with race '%s'", player.recordId, playerRace)

    if dispositions[playerRace] then
        -- we don't care for players with non-registered races
        playerRaces[player.id] = playerRace
        dprint("Race '%s' is registered, scanning %d active actors", playerRace, #world.activeActors)
        for _, actor in ipairs(world.activeActors) do
            onActorActive(actor)
        end
    else
        dprint("Race '%s' is not registered, ignoring player '%s'", playerRace, player.recordId)
    end
end

local function onSave()
    return {
        modifiedNPCs = modifiedNPCs,
    }
end

local function onLoad(data)
    if not data then return end
    modifiedNPCs = data.modifiedNPCs or modifiedNPCs
end

return {
    engineHandlers = {
        onSave = onSave,
        onLoad = onLoad,
        onActorActive = onActorActive,
    },
    eventHandlers = {
        StraingerInAHostileLand_registerPlayer = onPlayerAdded,
    },
}