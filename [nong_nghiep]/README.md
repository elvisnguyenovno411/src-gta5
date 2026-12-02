# Nông nghiệp

| Resource | Việc | Vật phẩm |
|---|---|---|
| `hai_nho` | Hái nho ở vườn bên phải xưởng rượu | `grape` (có sẵn trong ox_inventory) |
| `hai_ca_phe` | Hái cà phê ở vườn bên trái xưởng rượu | `coffee_beans` (mới) |

## Cách chơi

Đến gần bụi cây, nhìn vào bụi (ox_target) và chọn **Hái nho** / **Hái cà phê**. Hái mất 5 giây, nhận 2–4 vật phẩm. Mỗi bụi mọc lại sau 5 phút. Server kiểm tra khoảng cách, thời gian hái, thời gian chờ và chỗ trống trong túi trước khi phát vật phẩm.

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
