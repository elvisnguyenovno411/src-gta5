Config = {}

-- Vật phẩm nhận được (đã có sẵn trong ox_inventory/data/items.lua)
Config.Item = 'grape'
Config.Amount = { min = 2, max = 4 }   -- số lượng mỗi lần hái

Config.Duration = 5000                 -- thời gian hái (ms)
Config.Cooldown = 300                  -- mỗi bụi mọc lại sau bao nhiêu giây
Config.Debug = true                    -- hiện khung vùng hái để kiểm tra; đổi thành false khi xong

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
    dict = 'amb@prop_human_movie_bulb@base',
    clip = 'base',
}

-- Mỗi hàng nho: { bụi đầu, bụi cuối }. Code tự chia đều theo Config.Spacing,
-- nội suy cả x, y và z nên bám theo dốc. Ví dụ:
-- { vector4(-1787.54, 1929.20, 131.98, 246.1), vector4(-1772.34, 1955.36, 125.07, 194.7) },
Config.Rows = {
}

-- Bụi lẻ không nằm trong hàng: vector3(x, y, z) hoặc vector4(x, y, z, hướng)
Config.Points = {
}
