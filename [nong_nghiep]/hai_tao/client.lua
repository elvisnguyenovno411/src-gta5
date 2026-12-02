local resource = GetCurrentResourceName()
local active = nil   -- chỉ số cây đang hái, nil khi không hái

local messages = {
    far = 'Bạn đứng quá xa cây.',
    full = 'Túi đồ không còn chỗ.',
    busy = 'Có người đang hái cây này.',
    invalid = 'Không hái được, hãy thử lại.',
}

local function notify(description, kind)
    lib.notify({ title = Config.Target.label, description = description, type = kind or 'error' })
end

local function notifyFail(reason, secondsLeft)
    if reason == 'cooldown' then
        notify(('Cây này vừa được hái, quay lại sau %d giây.'):format(secondsLeft or 0))
    else
        notify(messages[reason] or messages.invalid)
    end
end

local function itemLabel()
    local item = exports.ox_inventory:Items(Config.Item)
    return item and item.label or Config.Item
end

local function faceTowards(coords)
    if not coords then return end
    local ped = cache.ped
    if #(GetEntityCoords(ped).xy - coords.xy) < 0.2 then return end
    TaskTurnPedToFaceCoord(ped, coords.x, coords.y, coords.z, 600)
    Wait(600)
end

local function playAnimation()
    local anim = Config.Animation
    lib.requestAnimDict(anim.dict)
    TaskPlayAnim(cache.ped, anim.dict, anim.clip, 3.0, 3.0, -1, anim.flag or 1, 0.0, false, false, false)
    RemoveAnimDict(anim.dict)
end

local function closeGame()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    ClearPedTasks(cache.ped)
end

local function startPicking(tree, aimedAt)
    if active then return end

    local ok, result, secondsLeft = lib.callback.await(resource .. ':start', false, tree)
    if not ok then return notifyFail(result, secondsLeft) end

    active = tree
    faceTowards(aimedAt)
    playAnimation()
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', apples = result })
end

-- Người chơi kéo hết táo vào rổ
RegisterNUICallback('done', function(_, cb)
    cb('ok')
    local tree = active
    if not tree then return end
    active = nil
    closeGame()

    local success, result, left = lib.callback.await(resource .. ':finish', false, tree)
    if success then
        notify(('Bạn nhận được %d %s.'):format(result, itemLabel()), 'success')
    else
        notifyFail(result, left)
    end
end)

-- Người chơi đóng màn hình (nút X hoặc Esc)
RegisterNUICallback('close', function(_, cb)
    cb('ok')
    if not active then return end
    active = nil
    closeGame()
    TriggerServerEvent(resource .. ':cancel')
    notify('Đã dừng hái.', 'inform')
end)

AddEventHandler('onResourceStop', function(name)
    if name == resource and active then
        SetNuiFocus(false, false)
        ClearPedTasks(cache.ped)
    end
end)

-- Tọa độ là chỗ người chơi đứng nhìn vào cây: đẩy vùng về phía trước tới thân cây.
for index, point in ipairs(Config.Trees) do
    local heading = type(point) == 'vector4' and point.w or 0.0
    local rad = math.rad(heading)
    local forward = Config.Zone.forward
    exports.ox_target:addBoxZone({
        name = ('%s:%d'):format(resource, index),
        coords = vec3(point.x - math.sin(rad) * forward, point.y + math.cos(rad) * forward, point.z + (Config.Zone.raise or 0.5)),
        size = vec3(Config.Zone.width, Config.Zone.length, Config.Zone.height),
        rotation = heading,
        debug = Config.Debug,
        options = {
            {
                name = ('%s:pick:%d'):format(resource, index),
                label = Config.Target.label,
                icon = Config.Target.icon,
                distance = 3.0,
                canInteract = function() return not active end,
                onSelect = function(data) startPicking(index, data and data.coords) end,
            },
        },
    })
end
