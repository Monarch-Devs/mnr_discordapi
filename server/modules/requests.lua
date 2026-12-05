local RATE_LIMIT_INTERVAL = 1100

---@class Requests
local requests = { jobs = {}, head = 1, tail = 0, busy = false, lastRequest = 0 }

function requests:next()
    if self.head > self.tail then
        self.busy = false
        return
    end

    local job = self.jobs[self.head]
    self.jobs[self.head] = nil
    self.head = self.head + 1
    self.busy = true

    local wait = RATE_LIMIT_INTERVAL - (GetGameTimer() - self.lastRequest)

    SetTimeout(math.max(wait, 0), function()
        self.lastRequest = GetGameTimer()

        local finished = false
        local function done()
            if finished then return end

            finished = true
            self:next()
        end

        local ok, err = pcall(job, done)
        if not ok then
            print(('^1[DISCORD API] Queue job failed: %s^0'):format(err))
            done()
        end
    end)
end

function requests:push(job)
    self.tail = self.tail + 1
    self.jobs[self.tail] = job

    if not self.busy then
        self:next()
    end
end

return requests