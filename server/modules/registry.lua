local queue = {}            ---@type table<number, string>
local users = {}            ---@type table<number, DiscordData>

---@class Registry
local registry = {}

function registry.setQueue(src, discordId)
    if queue[src] or users[src] then
        return false
    end

    queue[src] = discordId

    return true
end

function registry.isQueued(src, discordId)
    return queue[src] == discordId
end

function registry.delQueue(src)
    queue[src] = nil
end

function registry.get(src)
    return users[src]
end

function registry.search(filter)
    local result = {}
    for _, src in ipairs(filter) do
        result[src] = users[src]
    end

    return result
end

function registry.getAll()
    return users
end

function registry.set(src, data)
    ---@cast data DiscordData
    data.cachedAt = os.time()
    users[src] = data
    queue[src] = nil
end

function registry.remove(src)
    users[src] = nil
    queue[src] = nil
end

return registry