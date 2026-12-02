-- Dựng danh sách bụi từ Config.Rows (chia đều từ bụi đầu đến bụi cuối) và Config.Points.
-- Chạy ở cả client và server nên chỉ số bụi hai bên luôn khớp nhau.
Config.Bushes = {}

local function add(x, y, z, heading, row)
    Config.Bushes[#Config.Bushes + 1] = {
        coords = vec3(x, y, z),
        heading = heading,
        height = row and row.height,   -- tùy chọn riêng từng hàng, nil = dùng Config.Zone
        length = row and row.length,
    }
end

for _, row in ipairs(Config.Rows or {}) do
    local first, last = row[1], row[2]
    local dx, dy, dz = last.x - first.x, last.y - first.y, last.z - first.z
    local length = math.sqrt(dx * dx + dy * dy)
    local steps = math.max(1, math.floor(length / Config.Spacing + 0.5))
    local heading = math.deg(math.atan(-dx, dy)) % 360  -- hướng dọc theo hàng (quy ước heading của GTA)

    for i = 0, steps do
        local t = i / steps
        add(first.x + dx * t, first.y + dy * t, first.z + dz * t, heading, row)
    end
end

for _, point in ipairs(Config.Points or {}) do
    add(point.x, point.y, point.z, type(point) == 'vector4' and point.w or 0.0)
end
