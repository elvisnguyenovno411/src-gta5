Config = {}

-- Vật phẩm nhận được (khai báo trong ox_inventory/data/items.lua, ảnh ở web/images/apple.png)
Config.Item = 'apple'
-- Mỗi cây tự ra một mùa ngẫu nhiên khi chín (lúc server bật hoặc khi hết thời gian chờ).
-- Số táo trên cây = số táo nhận được, giữ nguyên tới khi có người hái xong.
-- weight: tỉ lệ xuất hiện (tổng không cần bằng 100)
Config.Harvests = {
    { name = 'ít',      min = 1, max = 3,  weight = 30 },
    { name = 'vừa',     min = 4, max = 7,  weight = 50 },
    { name = 'sai quả', min = 8, max = 12, weight = 20 },
}

Config.Cooldown = 300                  -- mỗi cây ra quả lại sau bao nhiêu giây
Config.MinSecondsPerApple = 0.3        -- server từ chối nếu kéo xong nhanh hơn mức này (chống gian lận)
Config.Debug = false                   -- hiện khung vùng hái để kiểm tra; đổi thành false khi xong

-- Vùng hái quanh mỗi cây (hộp xoay theo hướng người đứng lấy tọa độ)
Config.Zone = {
    width = 6.0,     -- bề ngang (m)
    length = 6.0,    -- bề sâu theo hướng nhìn (m)
    height = 10.0,   -- chiều cao (m)
    forward = 1.5,   -- đẩy vùng về phía trước mặt người đứng, nơi có thân cây (m)
    raise = 0.5,     -- nâng tâm vùng lên so với tọa độ (m): phủ từ dưới chân tới ngọn cây
}
Config.MaxDistance = 6.0               -- server chỉ chấp nhận khi người chơi đứng gần cây trong khoảng này

Config.Target = {
    label = 'Hái táo',
    icon = 'fas fa-apple-whole',
}

Config.Animation = {
    dict = 'amb@prop_human_movie_bulb@base',  -- đứng với tay lên cây
    clip = 'base',
    flag = 1,
}

-- Tọa độ từng cây táo: vector4(x, y, z, hướng) lấy khi đứng sát gốc và nhìn vào cây. Ví dụ:
-- vector4(-1890.12, 2120.45, 132.10, 90.0),
Config.Trees = {
    vector4(-1745.8408, 2032.5953, 120.0549, 237.5814), -- cây 1
    vector4(-1741.5554, 2022.1761, 118.0076, 128.0479), -- cây 2
    vector4(-1748.9485, 2014.8622, 121.2884, 43.4859), -- cây 3
    vector4(-1754.6748, 2025.6940, 123.0940, 144.6673), -- cây 4
    vector4(-1758.6069, 2037.5590, 123.1321, 46.3209), -- cây 5
    vector4(-1761.6758, 2018.1741, 123.7288, 21.9118), -- cây 6
    vector4(-1766.0234, 2027.9952, 125.5962, 35.2977), -- cây 7
    vector4(-1770.0568, 2040.4816, 127.8953, 40.8096), -- cây 8
    vector4(-1776.3579, 2032.7207, 127.6469, 172.4629), -- cây 9
    vector4(-1775.8746, 2014.9844, 126.4717, 203.6440), -- cây 10
    vector4(-1770.0151, 2005.5662, 122.5044, 233.0138), -- cây 11
    vector4(-1791.2444, 2023.7991, 129.4892, 206.0844), -- cây 12
    vector4(-1785.9049, 2014.9762, 127.1200, 211.2811), -- cây 13
    vector4(-1778.0524, 2003.9640, 122.8653, 23.0137), -- cây 14
    vector4(-1804.2770, 2011.6068, 128.7106, 38.6827), -- cây 15
    vector4(-1808.6740, 2019.4617, 133.0835, 28.4465), -- cây 16
    vector4(-1814.1791, 2009.1393, 130.7929, 30.7302), -- cây 17
    vector4(-1794.1445, 2011.7917, 128.1264, 26.7125), -- cây 18
    vector4(-1797.4294, 2020.2780, 130.7937, 39.6259), -- cây 19
}

-- Bảng tên khu hái (code bang_ten.lua, ảnh phủ mặt bảng ở images/bang_ten.png)
Config.Sign = {
    coords = vector4(-1753.9277, 2006.8948, 117.3028, 349.2146),  -- chỗ dựng bảng; số cuối là hướng bảng (cộng/trừ 180 để quay mặt ngược lại)
    models = { 'tr_prop_tr_planning_board_01a' },  -- vật thể làm bảng
    -- Vùng dán ảnh trên mặt bảng (m, tính từ chân vật thể). Để trống thì tự tính theo kích thước model.
    face = {
        -- top = 2.0,     -- độ cao mép trên
        -- y = 0.0,       -- lệch ra trước/sau
        -- width = 2.4,   -- bề ngang
        -- height = 1.5,  -- chiều cao
    },
    distance = 60.0,     -- dựng bảng khi người chơi ở trong khoảng này (m)
    debug = true,        -- bật lệnh /hai_tao_bang để chỉnh vùng ảnh ngay trong game; tắt khi xong
}
