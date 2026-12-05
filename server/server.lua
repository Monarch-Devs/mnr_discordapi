local discords = require 'server.modules.discords'
local registry = require 'server.modules.registry'
local requests = require 'server.modules.requests'

---@param color string
---@param message string
local function log(color, message)
    print(('%s[DISCORD API] %s^0'):format(color, message))
end

CreateThread(function()
    if not discords.hasToken() then
        log('^1', 'discord token is not set, add "set mnr:discord_token <token>" to server.cfg')
        StopResource(cache.resource)
    end

    discords.validateToken(function(valid, error, status)
        if valid then
            log('^2', 'Discord token validated successfully')
            return
        end

        if error == 'rate_limited' then
            log('^3', 'Discord API rate limited, retry later')
            return
        end

        if error == 'invalid_token' then
            log('^1', 'Discord token is not valid')
            StopResource(cache.resource)
            return
        end

        log('^1', ('Unknown error during token validation (status %s)'):format(status))
    end)
end)

---@param src number
---@return string?
local function getDiscordId(src)
    local identifier = GetPlayerIdentifierByType(src, 'discord')

    return identifier and identifier:match('^discord:(%d+)$')
end

---@param src number
local function cachePlayer(src)
    local discordId = getDiscordId(src)
    if not discordId or not registry.setQueue(src, discordId) then
        return
    end

    requests:push(function(done)
        if not registry.isQueued(src, discordId) then
            done()
            return
        end

        discords.fetchUser(discordId, function(data)
            done()

            if not registry.isQueued(src, discordId) then
                return
            end

            if data then
                registry.set(src, data)
            else
                registry.delQueue(src)
            end
        end)
    end)
end

AddEventHandler('playerJoining', function()
    cachePlayer(source)
end)

AddEventHandler('playerDropped', function()
    registry.remove(source)
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= cache.resource then return end

    for _, playerId in ipairs(GetPlayers()) do
        cachePlayer(tonumber(playerId) --[[@as number]])
    end
end)

-- To get individual player's data
---@param playerId number
---@return DiscordData?
exports('GetPlayerData', function(playerId)
    return registry.get(playerId)
end)

-- To get data from a list of player IDs
---@param filter number[]
---@return table<number, DiscordData>
exports('GetPlayersData', function(filter)
    if type(filter) ~= 'table' then
        return {}
    end

    return registry.search(filter)
end)

-- To get all the data currently in the cache
---@return table<number, DiscordData>
exports('GetAllData', function()
    return registry.getAll()
end)