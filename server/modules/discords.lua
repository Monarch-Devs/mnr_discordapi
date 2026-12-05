local API_URL = 'https://discord.com/api/v10'
local CDN_URL = 'https://cdn.discordapp.com'

local MAX_ATTEMPTS = 5
local RETRY_DELAY = 1000
local MAX_RETRY_AFTER = 15000

local TOKEN = GetConvar('mnr:discord_token', '_unset')
local HEADERS = { ['Accept'] = 'application/json', ['User-Agent'] = 'Monarch-Devs/mnr_discordapi', ['Authorization'] = ('Bot %s'):format(TOKEN) }

local TOKEN_ERRORS = { [401] = 'invalid_token', [429] = 'rate_limited' }                                                                            ---@type table<number, DiscordTokenError>

-- Builds the avatar URL from the discord ID and the hash 
---@param discordId string
---@param hash string?
---@return string
local function buildAvatarUrl(discordId, hash)
    if hash and hash ~= '' then
        return ('%s/avatars/%s/%s.%s'):format(CDN_URL, discordId, hash, hash:sub(1, 2) == 'a_' and 'gif' or 'png')
    end

    return ('%s/embed/avatars/%d.png'):format(CDN_URL, ((tonumber(discordId) or 0) >> 22) % 6)
end

-- Parses the JSON response of the /users/{id} endpoint
---@param body string
---@return DiscordData?
local function parseUser(body)
    local ok, decoded = pcall(json.decode, body)
    if not ok or type(decoded) ~= 'table' or not decoded.id then
        return nil
    end

    local discordId = tostring(decoded.id)
    local username = decoded.username or 'unknown'

    return { discordId = discordId, username = username, displayName = decoded.global_name or username, avatar = buildAvatarUrl(discordId, decoded.avatar) }
end

-- Returns the delay in ms from the Retry-After header (case-insensitive, capped)
---@param headers table<string, string>?
---@return number
local function getRetryDelay(headers)
    local retryAfter = headers and (headers['Retry-After'] or headers['retry-after'])

    return math.min(math.ceil((tonumber(retryAfter) or 1) * 1000), MAX_RETRY_AFTER)
end

-- HTTP request to the Discord API, retries only on 429, network and 5xx errors
---@param discordId string
---@param attempt number
---@param cb fun(data: DiscordUser?, status: number)
local function requestUser(discordId, attempt, cb)
    PerformHttpRequest(('%s/users/%s'):format(API_URL, discordId), function(status, body, respHeaders)
        if status == 200 then
            cb(parseUser(body), status)
            return
        end

        local retryable = status == 429 or status == 0 or status >= 500
        if not retryable or attempt >= MAX_ATTEMPTS then
            cb(nil, status)
            return
        end

        SetTimeout(status == 429 and getRetryDelay(respHeaders) or RETRY_DELAY, function()
            requestUser(discordId, attempt + 1, cb)
        end)
    end, 'GET', '', HEADERS)
end

---@class Discords
local discords = {}

function discords.hasToken()
    return TOKEN ~= '' and TOKEN ~= '_unset'
end

function discords.validateToken(cb)
    PerformHttpRequest(('%s/users/@me'):format(API_URL), function(status)
        if status == 200 then
            cb(true)
            return
        end

        cb(false, TOKEN_ERRORS[status] or 'unknown', status)
    end, 'GET', '', HEADERS)
end

function discords.fetchUser(discordId, cb)
    requestUser(discordId, 1, cb)
end

return discords