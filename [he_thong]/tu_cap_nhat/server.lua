-- tu_cap_nhat: chạy lại các resource vừa được cập nhật từ GitHub.
-- Script cap_nhat_server.ps1 (chạy trên máy server) ghi danh sách vào hang_doi.txt,
-- resource này đọc mỗi 3 giây, chạy refresh + ensure/stop, rồi ghi kết quả vào ket_qua.txt.
-- Cần trong server.cfg:
--   add_ace resource.tu_cap_nhat command.refresh allow
--   add_ace resource.tu_cap_nhat command.ensure allow
--   add_ace resource.tu_cap_nhat command.stop allow

local RES = GetCurrentResourceName()
local HANG_DOI = 'hang_doi.txt'
local KET_QUA = 'ket_qua.txt'
local KIEM_TRA_MOI = 3000 -- ms

local function log(msg)
    print(('^5[tu_cap_nhat]^7 %s'):format(msg))
end

for _, lenh in ipairs({ 'refresh', 'ensure', 'stop' }) do
    if not IsPrincipalAceAllowed('resource.' .. RES, 'command.' .. lenh) then
        log(('^1Thieu quyen: them dong "add_ace resource.%s command.%s allow" vao server.cfg^7'):format(RES, lenh))
    end
end

local function docHangDoi(noiDung)
    local viec = {}
    for dong in noiDung:gmatch('[^\r\n]+') do
        local lenh, ten = dong:match('^%s*(%a+)%s+([%w_%-%.]+)%s*$')
        if (lenh == 'ensure' or lenh == 'stop') and ten ~= RES then
            viec[#viec + 1] = { lenh = lenh, ten = ten }
        end
    end
    return viec
end

CreateThread(function()
    -- Bỏ hàng đợi cũ còn sót từ lần trước (server vừa bật thì mọi thứ đã là bản mới).
    SaveResourceFile(RES, HANG_DOI, '', -1)

    while true do
        Wait(KIEM_TRA_MOI)
        local noiDung = LoadResourceFile(RES, HANG_DOI)
        if noiDung and noiDung:find('%S') then
            SaveResourceFile(RES, HANG_DOI, '', -1)
            local viec = docHangDoi(noiDung)

            ExecuteCommand('refresh')
            Wait(1500)
            for _, v in ipairs(viec) do
                log(('%s %s'):format(v.lenh, v.ten))
                ExecuteCommand(('%s %s'):format(v.lenh, v.ten))
                Wait(750)
            end
            Wait(2000)

            local ketQua = {}
            for _, v in ipairs(viec) do
                ketQua[#ketQua + 1] = ('%s %s %s'):format(v.lenh, v.ten, GetResourceState(v.ten))
            end
            SaveResourceFile(RES, KET_QUA, table.concat(ketQua, '\n') .. '\n', -1)
            log(('Xong %d resource'):format(#viec))
        end
    end
end)
