# Nông nghiệp

| Resource | Việc | Vật phẩm |
|---|---|---|
| `hai_nho` | Hái nho ở vườn bên phải xưởng rượu | `grape` (có sẵn trong ox_inventory) |
| `hai_ca_phe` | Hái cà phê ở vườn bên trái xưởng rượu | `coffee_beans` (mới) |
| `hai_tao` | Hái táo: mở màn hình cây táo, kéo từng quả vào rổ | `apple` (mới) |

## Cách chơi

Đến gần bụi cây, nhìn vào bụi (ox_target) và chọn **Hái nho** / **Hái cà phê**. Hái mất 5 giây, nhận 2–4 vật phẩm. Mỗi bụi mọc lại sau 5 phút. Server kiểm tra khoảng cách, thời gian hái, thời gian chờ và chỗ trống trong túi trước khi phát vật phẩm.

## Hái táo

Nhìn vào cây, chọn **Hái táo**. Mỗi cây tự ra mùa ngẫu nhiên khi chín (ít 1–3, vừa 4–7, sai quả 8–12; chỉnh ở `Config.Harvests`), giữ nguyên tới khi có người hái xong. Màn hình hiện đúng số quả đó và một cái rổ; giữ chuột kéo từng quả vào rổ. Hết táo thì nhận đúng số quả đó. Esc hoặc nút X để dừng. Mỗi cây ra quả lại sau 5 phút. Tọa độ cây ở `hai_tao/config.lua` → `Config.Trees`. Xem thử màn hình: mở `hai_tao/web/index.html` bằng trình duyệt.

## Thêm tọa độ bụi

Mở `config.lua` của từng resource và thêm vào `Config.Points` mỗi bụi một dòng `vector4(x, y, z, hướng)` (đứng sát bụi, nhìn vào bụi rồi lấy tọa độ). Sau đó gõ `ensure hai_nho` hoặc `ensure hai_ca_phe` trong console txAdmin.

## Vật phẩm trong ox_inventory

`coffee_beans` phải được khai báo trong `[ox]/ox_inventory/data/items.lua` (đã thêm ngay sau `coffee`) và ảnh nằm ở `[ox]/ox_inventory/web/images/coffee_beans.png` (bản gốc: `hai_ca_phe/images/coffee_beans.png`). Nếu cập nhật ox_inventory, thêm lại đoạn này:

```lua
    ['coffee_beans'] = {
        label = 'Coffee Beans',
        weight = 10,
        description = 'Hạt cà phê vừa hái',
    },
```

```lua
    ['apple'] = {
        label = 'Apple',
        weight = 100,
        description = 'Táo vừa hái',
    },
```

Ảnh: `[ox]/ox_inventory/web/images/apple.png` (bản gốc `hai_tao/images/apple.png`).
