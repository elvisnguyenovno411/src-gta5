local resource = GetCurrentResourceName()
local busy = false

local messages = {
    far = 'Bạn đứng quá xa bụi cây.',
    full = 'Túi đồ không còn chỗ.',
    busy = 'Có người đang hái bụi này.',
    invalid = 'Không hái được, hãy thử lại.',
}

local function notify(description, kind)
    lib.notify({ title = Config.Target.label, description = description, type = kind or 'error' })
end

local function notifyFail(reason, secondsLeft)
    if reason == 'cooldown' then
        notify(('Bụi này vừa được hái, quay lại sau %d giây.'):format(secondsLeft or 0))
    else
        notify(messages[reason] or messages.invalid)
    end
end

local function itemLabel()
    local item = exports.ox_inventory:Items(Config.Item)
    return item and item.label or Config.Item
end

local function harvest(point)
    if busy then return end

    local ok, reason, secondsLeft = lib.callback.await(resource .. ':start', false, point)
    if not ok then return notifyFail(reason, secondsLeft) end

    busy = true
    local finished = lib.progressCircle({
        duration = Config.Duration,
        label = Config.Progress,
        position = 'bottom',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = Config.Animation.dict, clip = Config.Animation.clip },
    })

    if not finished then
        TriggerServerEvent(resource .. ':cancel')
        busy = false
        return notify('Đã hủy.', 'inform')
    end

    local success, result, left = lib.callback.await(resource .. ':finish', false, point)
    busy = false

    if success then
        notify(('Bạn nhận được %d %s.'):format(result, itemLabel()), 'success')
    else
        notifyFail(result, left)
    end
end

-- Tọa độ là chỗ người chơi đứng (z ở ngang hông). Dựng hộp xoay theo hướng nhìn,
-- đẩy nhẹ về phía trước và kéo dài từ mặt đất lên trên đầu để tia nhìn trúng bụi.
local function zoneFor(point)
    local heading = type(point) == 'vector4' and point.w or 0.0
    local rad = math.rad(heading)
    local forward = Config.Zone.forward
    local center = vec3(point.x - math.sin(rad) * forward, point.y + math.cos(rad) * forward, point.z - 0.3)
    return center, heading
end

for index, point in ipairs(Config.Points) do
    local center, heading = zoneFor(point)
    exports.ox_target:addBoxZone({
        name = ('%s:%d'):format(resource, index),
        coords = center,
        size = vec3(Config.Zone.width, Config.Zone.length, Config.Zone.height),
        rotation = heading,
        debug = Config.Debug,
        options = {
            {
                name = ('%s:harvest:%d'):format(resource, index),
                label = Config.Target.label,
                icon = Config.Target.icon,
                distance = 2.0,
                canInteract = function() return not busy end,
                onSelect = function() harvest(index) end,
            },
        },
    })
end
