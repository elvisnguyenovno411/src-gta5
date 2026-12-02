Config = {}

-- Vật phẩm nhận được (khai báo trong ox_inventory/data/items.lua, ảnh ở web/images/coffee_beans.png)
Config.Item = 'coffee_beans'
Config.Amount = { min = 2, max = 4 }   -- số lượng mỗi lần hái

Config.Duration = 5000                 -- thời gian hái (ms)
Config.Cooldown = 300                  -- mỗi bụi mọc lại sau bao nhiêu giây
Config.Debug = false                   -- hiện khung vùng hái để kiểm tra; đổi thành false khi xong

-- Vùng hái của mỗi bụi: hộp xoay dọc theo hàng
Config.Zone = {
    width = 2.0,     -- bề ngang hàng (m), rộng để lấy tọa độ lệch sang hai bên vẫn trúng
    length = 1.4,    -- bề dọc hàng (m), nhỏ hơn khoảng cách bụi để hai bụi không chồng nhau
    height = 3.0,    -- chiều cao, phủ từ mặt đất lên trên đầu (m)
}
Config.Spacing = 2.5                   -- khoảng cách giữa hai bụi liền nhau trong hàng (m)
Config.MaxDistance = 3.0               -- server chỉ chấp nhận khi người chơi đứng gần bụi trong khoảng này

Config.Target = {
    label = 'Hái cà phê',
    icon = 'fas fa-hand-holding',
}

Config.Progress = 'Đang hái cà phê...'

Config.Animation = {
    dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@',  -- ngồi xổm, hai tay hái lá ngang tầm bụi
    clip = 'weed_crouch_checkingleaves_idle_01_inspector',
    flag = 1,   -- toàn thân, lặp lại
}

-- Mỗi hàng cà phê: { bụi đầu, bụi cuối }. Code tự chia đều theo Config.Spacing,
-- nội suy cả x, y và z nên bám theo dốc. Ví dụ:
-- { vector4(-1787.54, 1929.20, 131.98, 246.1), vector4(-1772.34, 1955.36, 125.07, 194.7) },
Config.Rows = {
    { vector4(-1787.5426, 1929.2012, 131.9879, 246.1316), vector4(-1772.3446, 1955.3649, 125.0748, 194.6979) }, -- hàng 1: 30.3 m, 20 bụi
    { vector4(-1785.1835, 1923.0438, 134.6212, 22.1643), vector4(-1756.2897, 1973.1619, 120.4475, 133.7529) }, -- hàng 2: 57.9 m, 38 bụi
    { vector4(-1749.0784, 1976.4264, 119.9045, 112.4087), vector4(-1783.6864, 1915.8036, 139.3266, 347.0139) }, -- hàng 3: 69.8 m, 45 bụi
    { vector4(-1781.9905, 1911.1362, 141.7750, 344.0210), vector4(-1747.0443, 1972.2784, 122.4832, 152.3667) }, -- hàng 4: 70.4 m, 46 bụi
    { vector4(-1745.5466, 1965.4275, 125.3247, 170.8314), vector4(-1780.7982, 1904.5455, 143.7374, 152.4848) }, -- hàng 5: 70.4 m, 46 bụi
    { vector4(-1778.7898, 1898.8599, 147.4160, 330.0450), vector4(-1740.5734, 1964.0928, 123.8673, 143.9033) }, -- hàng 6: 75.6 m, 49 bụi
    { vector4(-1738.1796, 1958.3474, 125.8281, 140.5172), vector4(-1774.9313, 1895.1709, 148.5623, 127.6430) }, -- hàng 7: 73.1 m, 48 bụi
    { vector4(-1771.8041, 1893.4579, 150.3383, 320.5558), vector4(-1735.0486, 1956.4747, 126.7382, 144.8074) }, -- hàng 8: 73.0 m, 47 bụi
    { vector4(-1732.2534, 1951.9720, 128.5520, 169.4135), vector4(-1766.5963, 1892.6669, 151.0191, 345.6729) }, -- hàng 9: 68.5 m, 45 bụi
    { vector4(-1762.6459, 1889.6331, 152.6633, 347.6411), vector4(-1729.4504, 1947.7679, 130.1163, 150.1607) }, -- hàng 10: 66.9 m, 44 bụi
    { vector4(-1729.3842, 1939.9161, 134.1509, 160.8692), vector4(-1759.2401, 1887.2830, 153.5363, 338.2708) }, -- hàng 11: 60.5 m, 40 bụi
    { vector4(-1753.3285, 1889.8379, 154.2475, 336.4592), vector4(-1728.0706, 1933.1820, 139.0349, 189.4516) }, -- hàng 12: 50.2 m, 33 bụi
    { vector4(-1725.8424, 1926.2142, 141.3725, 162.7588), vector4(-1747.1550, 1889.0941, 155.5157, 148.9004) }, -- hàng 13: 42.8 m, 28 bụi
    { vector4(-1742.9752, 1889.4320, 156.1642, 337.4829), vector4(-1723.3983, 1922.6273, 143.4949, 341.1045) }, -- hàng 14: 38.5 m, 26 bụi
    { vector4(-1715.5713, 1917.8630, 146.8885, 150.7106), vector4(-1731.3887, 1890.5944, 157.7189, 150.3955) }, -- hàng 15: 31.5 m, 21 bụi
    { vector4(-1721.5813, 1890.5585, 160.4950, 326.3788), vector4(-1709.6293, 1909.4579, 152.4264, 20.3150) }, -- hàng 16: 22.4 m, 15 bụi
    { vector4(-1707.5581, 1904.4080, 154.7307, 154.6459), vector4(-1716.8687, 1888.8693, 160.2489, 148.8979) }, -- hàng 17: 18.1 m, 13 bụi
    { vector4(-1712.2043, 1888.3107, 161.5363, 329.2912), vector4(-1705.3347, 1899.7395, 157.4242, 152.3227) }, -- hàng 18: 13.3 m, 9 bụi
}

-- Bụi lẻ không nằm trong hàng: vector3(x, y, z) hoặc vector4(x, y, z, hướng)
Config.Points = {
}

-- Bảng tên khu hái (code bang_ten.lua, ảnh phủ mặt bảng ở images/bang_ten.png)
Config.Sign = {
    coords = vector4(-1753.9849, 1980.2069, 118.7460, 200.4850),  -- chỗ dựng bảng; số cuối là hướng bảng (cộng/trừ 180 để quay mặt ngược lại)
    models = { 'tr_prop_tr_planning_board_01a' },  -- vật thể làm bảng
    -- Vùng dán ảnh trên mặt bảng (m, tính từ chân vật thể). Để trống thì tự tính theo kích thước model.
    face = {
        -- top = 2.0,     -- độ cao mép trên
        -- y = 0.0,       -- lệch ra trước/sau
        -- width = 2.4,   -- bề ngang
        -- height = 1.5,  -- chiều cao
    },
    distance = 60.0,     -- dựng bảng khi người chơi ở trong khoảng này (m)
    debug = true,        -- bật lệnh /hai_ca_phe_bang để chỉnh vùng ảnh ngay trong game; tắt khi xong
}
