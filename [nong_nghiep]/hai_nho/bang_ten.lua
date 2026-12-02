-- Bảng tên khu hái: dựng một vật thể bảng (Config.Sign.models) cố định theo hướng trong coords,
-- rồi gắn tấm bảng gỗ có chữ (images/bang_ten.png) lên mặt trước của nó.
local sign = Config.Sign
if not sign or not sign.coords then return end

local resource = GetCurrentResourceName()
local txd = resource .. '_bang_ten'
local txn = 'bang_ten'
CreateRuntimeTextureFromImage(CreateRuntimeTxd(txd), txn, 'images/bang_ten.png')

local base = vec3(sign.coords.x, sign.coords.y, sign.coords.z - 1.0)  -- tọa độ đứng của nhân vật cao hơn mặt đất ~1 m
local heading = sign.coords.w
local models = sign.models or {}
local object, plate, modelName

local function pickModel()
    for _, name in ipairs(models) do
        local hash = joaat(name)
        if IsModelInCdimage(hash) then return name, hash end
    end
end

local function despawn()
    if object and DoesEntityExist(object) then DeleteEntity(object) end
    object, plate = nil, nil
end

local function spawn()
    despawn()
    local hash
    modelName, hash = pickModel()
    local o = sign.plateOffset or vec3(0.0, -0.08, 1.4)

    if hash and lib.requestModel(hash, 5000) then
        object = CreateObjectNoOffset(hash, base.x, base.y, base.z, false, false, false)
        SetEntityHeading(object, heading)
        PlaceObjectOnGroundProperly(object)
        FreezeEntityPosition(object, true)
        SetEntityInvincible(object, true)
        SetModelAsNoLongerNeeded(hash)
        plate = GetOffsetFromEntityInWorldCoords(object, o.x, o.y, o.z)
    else
        -- Không có model nào dùng được: vẫn treo tấm bảng đúng chỗ
        plate = base + vec3(0.0, 0.0, o.z)
    end
end

AddEventHandler('onResourceStop', function(name)
    if name == resource then despawn() end
end)

CreateThread(function()
    local size = sign.size or 1.6
    local distance = sign.distance or 60.0
    while true do
        local near = #(GetEntityCoords(cache.ped) - base) < distance
        if near and not plate then spawn() end
        if not near and plate then despawn() end

        if plate then
            local rotZ = heading + (sign.flip and 180.0 or 0.0)
            DrawMarker(9, plate.x, plate.y, plate.z, 0.0, 0.0, 0.0, 90.0, 0.0, rotZ,
                size, size, size, 255, 255, 255, 255,
                false, false, 2, false, txd, txn, false)
            Wait(0)
        else
            Wait(1000)
        end
    end
end)

-- Lệnh thử khi Config.Sign.debug = true:  /<tên resource>_bang <model> [cao] [ra trước]
-- Ví dụ: /hai_tao_bang prop_fruitstand_b 1.6 -0.1
if sign.debug then
    RegisterCommand(resource .. '_bang', function(_, args)
        if args[1] then models = { args[1] } end
        local o = sign.plateOffset or vec3(0.0, -0.08, 1.4)
        sign.plateOffset = vec3(o.x, tonumber(args[3]) or o.y, tonumber(args[2]) or o.z)
        spawn()
        print(('[%s] bảng: model=%s, cao=%.2f, ra trước=%.2f'):format(resource, modelName or 'không có',
            sign.plateOffset.z, sign.plateOffset.y))
    end, false)
end
