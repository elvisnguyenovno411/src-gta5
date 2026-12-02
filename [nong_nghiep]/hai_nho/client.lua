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

-- Quay người về chỗ người chơi vừa nhắm vào bụi (điểm chạm của ox_target)
local function faceTowards(coords)
    if not coords then return end
    local ped = cache.ped
    local pos = GetEntityCoords(ped)
    if #(pos.xy - coords.xy) < 0.2 then return end
    TaskTurnPedToFaceCoord(ped, coords.x, coords.y, coords.z, 600)
    Wait(600)
end

local function harvest(point, aimedAt)
    if busy then return end

    local ok, reason, secondsLeft = lib.callback.await(resource .. ':start', false, point)
    if not ok then return notifyFail(reason, secondsLeft) end

    busy = true
    faceTowards(aimedAt)
    local finished = lib.progressCircle({
        duration = Config.Duration,
        label = Config.Progress,
        position = 'bottom',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = Config.Animation.dict, clip = Config.Animation.clip, flag = Config.Animation.flag },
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

-- Tọa độ là chỗ người chơi đứng (z ở ngang hông), nên hạ tâm hộp xuống một chút
-- và kéo dài từ mặt đất lên trên đầu để tia nhìn trúng bụi.
-- Hàng có height lớn hơn mặc định chỉ nới xuống dưới (chỗ đất trũng), nóc hộp giữ nguyên.
for index, bush in ipairs(Config.Bushes) do
    local height = bush.height or Config.Zone.height
    local length = bush.length or Config.Zone.length
    exports.ox_target:addBoxZone({
        name = ('%s:%d'):format(resource, index),
        coords = bush.coords - vec3(0.0, 0.0, (height - Config.Zone.height) / 2 + 0.3),
        size = vec3(Config.Zone.width, length, height),
        rotation = bush.heading,
        debug = Config.Debug,
        options = {
            {
                name = ('%s:harvest:%d'):format(resource, index),
                label = Config.Target.label,
                icon = Config.Target.icon,
                distance = 2.0,
                canInteract = function() return not busy end,
                onSelect = function(data) harvest(index, data and data.coords) end,
            },
        },
    })
end
