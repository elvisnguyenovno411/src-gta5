local resource = GetCurrentResourceName()
local readyAt = {}   -- [chỉ số cây] = os.time() khi cây ra quả lại
local pending = {}   -- [source] = { tree = chỉ số cây, apples = số táo, started = GetGameTimer() }
local PENDING_TIMEOUT = 120000  -- sau 2 phút không kéo xong thì coi như bỏ

local function secondsLeft(tree)
    return math.max(0, (readyAt[tree] or 0) - os.time())
end

local function isNear(src, tree)
    local coords = Config.Trees[tree]
    local ped = GetPlayerPed(src)
    if not coords or ped == 0 then return false end
    return #(GetEntityCoords(ped) - vec3(coords.x, coords.y, coords.z)) <= Config.MaxDistance
end

local function isTaken(src, tree)
    local now = GetGameTimer()
    for other, job in pairs(pending) do
        if other ~= src and job.tree == tree and now - job.started < PENDING_TIMEOUT then
            return true
        end
    end
    return false
end

lib.callback.register(resource .. ':start', function(src, tree)
    if type(tree) ~= 'number' or not Config.Trees[tree] then return false, 'invalid' end
    if not isNear(src, tree) then return false, 'far' end

    local left = secondsLeft(tree)
    if left > 0 then return false, 'cooldown', left end
    if isTaken(src, tree) then return false, 'busy' end

    local apples = math.random(Config.Apples.min, Config.Apples.max)
    if not exports.ox_inventory:CanCarryItem(src, Config.Item, apples) then return false, 'full' end

    pending[src] = { tree = tree, apples = apples, started = GetGameTimer() }
    return true, apples
end)

lib.callback.register(resource .. ':finish', function(src, tree)
    local job = pending[src]
    pending[src] = nil

    if not job or job.tree ~= tree then return false, 'invalid' end
    local elapsed = GetGameTimer() - job.started
    if elapsed < job.apples * Config.MinSecondsPerApple * 1000 or elapsed > PENDING_TIMEOUT then
        return false, 'invalid'
    end
    if not isNear(src, tree) then return false, 'far' end

    local left = secondsLeft(tree)
    if left > 0 then return false, 'cooldown', left end

    if not exports.ox_inventory:CanCarryItem(src, Config.Item, job.apples) then return false, 'full' end
    if not exports.ox_inventory:AddItem(src, Config.Item, job.apples) then return false, 'full' end

    readyAt[tree] = os.time() + Config.Cooldown
    return true, job.apples
end)

RegisterNetEvent(resource .. ':cancel', function()
    pending[source] = nil
end)

AddEventHandler('playerDropped', function()
    pending[source] = nil
end)

if #Config.Trees == 0 then
    print(('[%s] Chưa có cây táo nào trong config.lua (Config.Trees).'):format(resource))
end
