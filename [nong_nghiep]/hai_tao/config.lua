Config = {}

-- Vật phẩm nhận được (khai báo trong ox_inventory/data/items.lua, ảnh ở web/images/apple.png)
Config.Item = 'apple'
Config.Apples = { min = 4, max = 7 }   -- số táo trên cây mỗi lần hái = số táo nhận được

Config.Cooldown = 300                  -- mỗi cây ra quả lại sau bao nhiêu giây
Config.MinSecondsPerApple = 0.3        -- server từ chối nếu kéo xong nhanh hơn mức này (chống gian lận)
Config.Debug = true                    -- hiện khung vùng hái để kiểm tra; đổi thành false khi xong

-- Vùng hái quanh mỗi cây (hộp xoay theo hướng người đứng lấy tọa độ)
Config.Zone = {
    width = 3.0,
    length = 3.0,
    height = 4.0,
    forward = 1.0,   -- đẩy vùng về phía trước mặt người đứng, nơi có thân cây (m)
}
Config.MaxDistance = 4.0               -- server chỉ chấp nhận khi người chơi đứng gần cây trong khoảng này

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
}
