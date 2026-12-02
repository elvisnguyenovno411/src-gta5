Config = {}

-- Vật phẩm nhận được (đã có sẵn trong ox_inventory/data/items.lua)
Config.Item = 'grape'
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
    label = 'Hái nho',
    icon = 'fas fa-hand-holding',
}

Config.Progress = 'Đang hái nho...'

Config.Animation = {
    dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@',  -- ngồi xổm, hai tay hái lá ngang tầm bụi
    clip = 'weed_crouch_checkingleaves_idle_01_inspector',
    flag = 1,   -- toàn thân, lặp lại
}

-- Mỗi hàng nho: { bụi đầu, bụi cuối }. Code tự chia đều theo Config.Spacing,
-- nội suy cả x, y và z nên bám theo dốc. Ví dụ:
-- { vector4(-1787.54, 1929.20, 131.98, 246.1), vector4(-1772.34, 1955.36, 125.07, 194.7) },
Config.Rows = {
    { vector4(-1686.1410, 1948.6967, 137.1880, 348.4629), vector4(-1684.5076, 1968.7972, 132.3860, 173.0298) }, -- hàng 1: 20.2 m, 9 bụi
    { vector4(-1687.6084, 1973.2520, 130.3905, 178.1085), vector4(-1690.9686, 1943.8773, 138.8333, 175.1167) }, -- hàng 2: 29.6 m, 13 bụi
    { vector4(-1688.7944, 2018.6860, 117.4807, 177.0844), vector4(-1696.4932, 1928.2069, 145.9549, 358.2647), height = 8.0, length = 2.4 }, -- hàng 3 (nới cao, dài): 90.8 m, 37 bụi
    { vector4(-1701.6287, 1922.6671, 147.6083, 358.1069), vector4(-1692.0261, 2034.5255, 113.9883, 180.5478), height = 8.0, length = 2.4 }, -- hàng 4 (nới cao, dài): 112.3 m, 46 bụi
    { vector4(-1695.6383, 2037.5471, 112.7180, 26.6894), vector4(-1705.7465, 1928.3933, 143.9663, 128.3430), height = 8.0, length = 2.4 }, -- hàng 5 (nới cao, dài): 109.6 m, 45 bụi
    { vector4(-1709.7480, 1933.9406, 140.2836, 353.1453), vector4(-1700.3365, 2036.0586, 113.6302, 171.9248), height = 8.0, length = 2.4 }, -- hàng 6 (nới cao, dài): 102.6 m, 42 bụi
    { vector4(-1714.3188, 2035.5616, 114.1805, 178.6965), vector4(-1721.5847, 1958.3524, 128.0790, 174.5235) }, -- hàng 7: 77.6 m, 32 bụi
    { vector4(-1725.2479, 1963.1666, 126.1005, 7.3580), vector4(-1720.4937, 2021.6508, 116.6181, 354.7597) }, -- hàng 8: 58.7 m, 24 bụi
    { vector4(-1726.0957, 2011.0908, 117.3791, 185.2323), vector4(-1729.2183, 1969.6949, 124.5751, 175.7048) }, -- hàng 9: 41.5 m, 18 bụi
    { vector4(-1733.3208, 1972.3035, 123.1804, 359.0118), vector4(-1731.0109, 2003.8839, 117.9489, 353.6575) }, -- hàng 10: 31.7 m, 14 bụi
    { vector4(-1735.9594, 1996.8185, 118.9669, 179.8782), vector4(-1737.7052, 1976.6414, 121.7494, 171.9256) }, -- hàng 11: 20.3 m, 9 bụi
    { vector4(-1705.1215, 2037.5887, 112.7722, 175.5866), vector4(-1713.5465, 1943.5171, 135.9370, 173.4603), height = 8.0, length = 2.4 }, -- hàng 12 (nới cao, dài): 94.4 m, 39 bụi
    { vector4(-1717.0399, 1949.9801, 130.9908, 355.3577), vector4(-1709.6874, 2037.7286, 113.3521, 356.4600), height = 8.0, length = 2.4 }, -- hàng 13 (nới cao, dài): 88.1 m, 36 bụi
}

-- Bụi lẻ không nằm trong hàng: vector3(x, y, z) hoặc vector4(x, y, z, hướng)
Config.Points = {
}

-- Bảng tên khu hái (code bang_ten.lua, ảnh phủ mặt bảng ở images/bang_ten.png)
Config.Sign = {
    coords = vector4(-1740.0701, 1976.4062, 119.7478, 288.0544),  -- chỗ dựng bảng; số cuối là hướng bảng (cộng/trừ 180 để quay mặt ngược lại)
    models = { 'tr_prop_tr_planning_board_01a' },  -- vật thể làm bảng
    -- Vùng dán ảnh trên mặt bảng (m, tính từ chân vật thể). Để trống thì tự tính theo kích thước model.
    face = {
        -- top = 2.0,     -- độ cao mép trên
        -- y = 0.0,       -- lệch ra trước/sau
        -- width = 2.4,   -- bề ngang
        -- height = 1.5,  -- chiều cao
    },
    distance = 60.0,     -- dựng bảng khi người chơi ở trong khoảng này (m)
    debug = true,        -- bật lệnh /hai_nho_bang để chỉnh vùng ảnh ngay trong game; tắt khi xong
}
