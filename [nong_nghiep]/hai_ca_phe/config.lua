Config = {}

-- Vật phẩm nhận được (khai báo trong ox_inventory/data/items.lua, ảnh ở web/images/coffee_beans.png)
Config.Item = 'coffee_beans'
Config.Amount = { min = 2, max = 4 }   -- số lượng mỗi lần hái

Config.Duration = 5000                 -- thời gian hái (ms)
Config.Cooldown = 300                  -- mỗi bụi mọc lại sau bao nhiêu giây
Config.Radius = 0.7                    -- bán kính vùng ox_target quanh bụi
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

-- Tọa độ từng bụi cà phê (vector3). Thêm mỗi bụi một dòng, ví dụ:
-- vector3(-1890.12, 2120.45, 132.10),
Config.Points = {
    vector3(-1784.3344, 1934.6588, 130.6563),
    vector3(-1785.3291, 1933.4503, 130.8480),
}
