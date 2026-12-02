Config = {}

-- Vật phẩm nhận được (đã có sẵn trong ox_inventory/data/items.lua)
Config.Item = 'grape'
Config.Amount = { min = 2, max = 4 }   -- số lượng mỗi lần hái

Config.Duration = 5000                 -- thời gian hái (ms)
Config.Cooldown = 300                  -- mỗi bụi mọc lại sau bao nhiêu giây
Config.Radius = 1.2                    -- bán kính vùng ox_target quanh bụi
Config.MaxDistance = 3.0               -- server chỉ chấp nhận khi người chơi đứng gần bụi trong khoảng này

Config.Target = {
    label = 'Hái nho',
    icon = 'fas fa-hand-holding',
}

Config.Progress = 'Đang hái nho...'

Config.Animation = {
    dict = 'amb@prop_human_movie_bulb@base',
    clip = 'base',
}

-- Tọa độ từng bụi nho (vector3). Thêm mỗi bụi một dòng, ví dụ:
-- vector3(-1890.12, 2120.45, 132.10),
Config.Points = {
}
