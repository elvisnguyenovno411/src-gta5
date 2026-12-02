Config = {}

-- Vật phẩm nhận được (khai báo trong ox_inventory/data/items.lua, ảnh ở web/images/coffee_beans.png)
Config.Item = 'coffee_beans'
Config.Amount = { min = 2, max = 4 }   -- số lượng mỗi lần hái

Config.Duration = 5000                 -- thời gian hái (ms)
Config.Cooldown = 300                  -- mỗi bụi mọc lại sau bao nhiêu giây
Config.Debug = true                    -- hiện khung vùng hái để kiểm tra; đổi thành false khi xong

-- Vùng hái quanh mỗi tọa độ (hộp xoay theo hướng người đứng lấy tọa độ)
Config.Zone = {
    width = 1.2,     -- bề ngang (m)
    length = 1.6,    -- bề dài theo hướng nhìn (m)
    height = 3.0,    -- chiều cao, phủ từ mặt đất lên trên đầu (m)
    forward = 0.4,   -- đẩy vùng về phía trước mặt người đứng (m)
}
Config.MaxDistance = 3.0               -- server chỉ chấp nhận khi người chơi đứng gần bụi trong khoảng này

Config.Target = {
    label = 'Hái cà phê',
    icon = 'fas fa-hand-holding',
}

Config.Progress = 'Đang hái cà phê...'

Config.Animation = {
    dict = 'amb@prop_human_movie_bulb@base',
    clip = 'base',
}

-- Tọa độ từng bụi cà phê: vector4(x, y, z, hướng) lấy khi đứng sát bụi và nhìn vào bụi.
-- Dùng vector3(x, y, z) cũng được (khi đó hướng = 0).
-- vector4(-1890.12, 2120.45, 132.10, 90.0),
Config.Points = {
    vector4(-1784.3344, 1934.6588, 130.6563, 241.5527),
    vector4(-1785.3291, 1933.4503, 130.8480, 168.8506),
}
