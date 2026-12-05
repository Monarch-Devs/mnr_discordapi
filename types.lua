---@alias DiscordTokenError 'invalid_token' | 'rate_limited' | 'unknown'

---@alias RequestJob fun(done: fun())

---@class DiscordUser
---@field discordId string
---@field username string
---@field displayName string
---@field avatar string

---@class DiscordData : DiscordUser
---@field cachedAt number

---@class Discords
---@field hasToken fun(): boolean                                                                   Checks the token convar has been set
---@field validateToken fun(cb: fun(valid: boolean, error: DiscordTokenError?, status: number?))    Validates the bot token against the Discord API
---@field fetchUser fun(discordId: string, cb: fun(data: DiscordUser?, status: number))             Fetches a Discord user's data from the API

---@class Registry
---@field setQueue fun(src: number, discordId: string): boolean                                     Adds a player to the queue, false if already queued or cached
---@field isQueued fun(src: number, discordId: string): boolean                                     Checks if the player is still queued with that discord ID
---@field delQueue fun(src: number)                                                                 Deletes a player from queue
---@field get fun(src: number): DiscordData?                                                        Retrieves the data of a player
---@field search fun(filter: number[]): table<number, DiscordData>                                  Retrieves the data of the given player IDs (skips those not in the cache)
---@field getAll fun(): table<number, DiscordData>                                                  Retrieves the data of all players
---@field set fun(src: number, data: DiscordUser)                                                   Stores a player's data in the cache
---@field remove fun(src: number)                                                                   Removes a player from the cache

---@class Requests
---@field jobs table<number, RequestJob>
---@field head number
---@field tail number
---@field busy boolean
---@field lastRequest number
---@field push fun(self: self, job: RequestJob)                                                     Adds a job and starts dispatching if idle
---@field next fun(self: self)                                                                      Runs the next job respecting the interval