-- Bảng tên khu hái: dựng vật thể bảng (Config.Sign.models) cố định theo hướng trong coords,
-- rồi dán ảnh images/bang_ten.png phủ kín mặt bảng (cả hai mặt, mặt nào cũng đọc xuôi).
local sign = Config.Sign
if not sign or not sign.coords then return end

local resource = GetCurrentResourceName()
local txd = resource .. '_bang_ten'
local txn = 'bang_ten'
CreateRuntimeTextureFromImage(CreateRuntimeTxd(txd), txn, 'images/bang_ten.png')

local base = vec3(sign.coords.x, sign.coords.y, sign.coords.z - 1.0)  -- tọa độ đứng của nhân vật cao hơn mặt đất ~1 m
local models = sign.models or {}
local face = sign.face or {}
local object, sides

local function pickModel()
    for _, name in ipairs(models) do
        local hash = joaat(name)
        if IsModelInCdimage(hash) then return name, hash end
    end
end

local function despawn()
    if object and DoesEntityExist(object) then DeleteEntity(object) end
    object, sides = nil, nil
end

-- Tính 4 góc ảnh trên mặt trước (-Y) và mặt sau (+Y) của vật thể
local function buildSides(hash)
    local mn, mx = GetModelDimensions(hash)
    local w = face.width or (mx.x - mn.x) * 0.96
    local h = face.height or w / 1.6
    local top = face.top or (mx.z - 0.03)
    local y = face.y or 0.0
    local d = face.depth or 0.04
    local function at(x, yy, z) return GetOffsetFromEntityInWorldCoords(object, x, yy, z) end
    local l, r, b = -w / 2, w / 2, top - h
    return {
        -- mặt trước: người xem đứng phía -Y, bên phải là +X
        { tl = at(l, y - d, top), tr = at(r, y - d, top), bl = at(l, y - d, b), br = at(r, y - d, b) },
        -- mặt sau: người xem đứng phía +Y, bên phải là -X
        { tl = at(r, y + d, top), tr = at(l, y + d, top), bl = at(r, y + d, b), br = at(l, y + d, b) },
    }
end

local function spawn()
    despawn()
    local name, hash = pickModel()
    if not hash or not lib.requestModel(hash, 5000) then
        print(('[%s] Không có model bảng nào dùng được trong Config.Sign.models'):format(resource))
        return
    end
    object = CreateObjectNoOffset(hash, base.x, base.y, base.z, false, false, false)
    SetEntityHeading(object, sign.coords.w)
    PlaceObjectOnGroundProperly(object)
    FreezeEntityPosition(object, true)
    SetEntityInvincible(object, true)
    SetModelAsNoLongerNeeded(hash)
    sides = buildSides(hash)
    return name
end

-- Vẽ một tam giác cả hai chiều để không bị ẩn theo hướng nhìn
local function tri(a, b, c, ua, va, ub, vb, uc, vc)
    DrawSpritePoly(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z, 255, 255, 255, 255, txd, txn,
        ua, va, 1.0, ub, vb, 1.0, uc, vc, 1.0)
    DrawSpritePoly(c.x, c.y, c.z, b.x, b.y, b.z, a.x, a.y, a.z, 255, 255, 255, 255, txd, txn,
        uc, vc, 1.0, ub, vb, 1.0, ua, va, 1.0)
end

AddEventHandler('onResourceStop', function(name)
    if name == resource then despawn() end
end)

CreateThread(function()
    local distance = sign.distance or 60.0
    local tried = false
    while true do
        local near = #(GetEntityCoords(cache.ped) - base) < distance
        if near and not object and not tried then spawn(); tried = true end
        if not near then
            if object then despawn() end
            tried = false
        end

        if sides then
            for _, s in ipairs(sides) do
                tri(s.tl, s.tr, s.bl, 0.0, 0.0, 1.0, 0.0, 0.0, 1.0)
                tri(s.tr, s.br, s.bl, 1.0, 0.0, 1.0, 1.0, 0.0, 1.0)
            end
            Wait(0)
        else
            Wait(1000)
        end
    end
end)

-- Lệnh chỉnh khi Config.Sign.debug = true:  /<tên resource>_bang [cao mép trên] [lệch trước/sau] [rộng] [cao]
-- Ví dụ: /hai_tao_bang 2.1 0.0 2.4 1.5   (bỏ trống số nào thì giữ số đang dùng)
if sign.debug then
    RegisterCommand(resource .. '_bang', function(_, args)
        face.top = tonumber(args[1]) or face.top
        face.y = tonumber(args[2]) or face.y
        face.width = tonumber(args[3]) or face.width
        face.height = tonumber(args[4]) or face.height
        local name = spawn()
        local _, hash = pickModel()
        local mn, mx = GetModelDimensions(hash or 0)
        print(('[%s] model=%s  khung model x %.2f..%.2f  y %.2f..%.2f  z %.2f..%.2f'):format(
            resource, name or 'không có', mn.x, mx.x, mn.y, mx.y, mn.z, mx.z))
        print(('[%s] face: top=%s y=%s width=%s height=%s'):format(resource,
            tostring(face.top), tostring(face.y), tostring(face.width), tostring(face.height)))
    end, false)
end
