local resource = GetCurrentResourceName()
local readyAt = {}   -- [chỉ số bụi] = os.time() khi bụi mọc lại
local pending = {}   -- [source] = { point = chỉ số bụi, started = GetGameTimer() }

local function secondsLeft(point)
    return math.max(0, (readyAt[point] or 0) - os.time())
end

local function isNear(src, point)
    local coords = Config.Points[point]
    local ped = GetPlayerPed(src)
    if not coords or ped == 0 then return false end
    return #(GetEntityCoords(ped) - vec3(coords.x, coords.y, coords.z)) <= Config.MaxDistance
end

local function isTaken(src, point)
    local now = GetGameTimer()
    for other, job in pairs(pending) do
        if other ~= src and job.point == point and now - job.started < Config.Duration + 5000 then
            return true
        end
    end
    return false
end

lib.callback.register(resource .. ':start', function(src, point)
    if type(point) ~= 'number' or not Config.Points[point] then return false, 'invalid' end
    if not isNear(src, point) then return false, 'far' end

    local left = secondsLeft(point)
    if left > 0 then return false, 'cooldown', left end
    if isTaken(src, point) then return false, 'busy' end
    if not exports.ox_inventory:CanCarryItem(src, Config.Item, Config.Amount.max) then return false, 'full' end

    pending[src] = { point = point, started = GetGameTimer() }
    return true
end)

lib.callback.register(resource .. ':finish', function(src, point)
    local job = pending[src]
    pending[src] = nil

    if not job or job.point ~= point then return false, 'invalid' end
    if GetGameTimer() - job.started < Config.Duration - 500 then return false, 'invalid' end
    if not isNear(src, point) then return false, 'far' end

    local left = secondsLeft(point)
    if left > 0 then return false, 'cooldown', left end

    local amount = math.random(Config.Amount.min, Config.Amount.max)
    if not exports.ox_inventory:CanCarryItem(src, Config.Item, amount) then return false, 'full' end
    if not exports.ox_inventory:AddItem(src, Config.Item, amount) then return false, 'full' end

    readyAt[point] = os.time() + Config.Cooldown
    return true, amount
end)

RegisterNetEvent(resource .. ':cancel', function()
    pending[source] = nil
end)

AddEventHandler('playerDropped', function()
    pending[source] = nil
end)

if #Config.Points == 0 then
    print(('[%s] Chưa có tọa độ bụi nào trong config.lua (Config.Points).'):format(resource))
end
