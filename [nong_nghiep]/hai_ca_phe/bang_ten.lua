-- Bảng tên khu hái: ảnh images/bang_ten.png dựng đứng tại Config.Sign.coords
local sign = Config.Sign
if not sign or not sign.coords then return end

local txd = GetCurrentResourceName() .. '_bang_ten'
local txn = 'bang_ten'
CreateRuntimeTextureFromImage(CreateRuntimeTxd(txd), txn, 'images/bang_ten.png')

-- Tọa độ lấy ở vị trí đứng của nhân vật (cao hơn mặt đất khoảng 1 m), nên tâm bảng đặt ngay đó
local pos = vec3(sign.coords.x, sign.coords.y, sign.coords.z + (sign.raise or 0.0))
local size = sign.size or 2.4
local distance = sign.distance or 40.0
local faceCamera = sign.faceCamera ~= false
local rotZ = (faceCamera and 0.0 or sign.coords.w) + (sign.flip and 180.0 or 0.0)

CreateThread(function()
    while true do
        if #(GetEntityCoords(cache.ped) - pos) < distance then
            DrawMarker(9, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 90.0, 0.0, rotZ,
                size, size, size, 255, 255, 255, 255,
                false, faceCamera, 2, false, txd, txn, false)
            Wait(0)
        else
            Wait(1000)
        end
    end
end)
