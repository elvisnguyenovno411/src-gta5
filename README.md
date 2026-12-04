# src-gta5: nghề nông cho server FiveM Qbox

Bộ nghề nông cho server **Qbox (qbx_core)**, viết bằng Lua, dùng **ox_lib**, **ox_target** và **ox_inventory**. Tọa độ đã đặt sẵn cho vườn cạnh xưởng rượu (Tongva Hills).

| Nghề | Thư mục | Cách chơi | Vật phẩm nhận |
|---|---|---|---|
| Hái cà phê | `[nong_nghiep]/hai_ca_phe` | Alt nhìn vào bụi → **Hái cà phê** → ngồi hái 5 giây | `coffee_beans` 2–4 |
| Hái nho | `[nong_nghiep]/hai_nho` | Alt nhìn vào bụi → **Hái nho** → ngồi hái 5 giây | `grape` 2–4 |
| Hái táo | `[nong_nghiep]/hai_tao` | Alt nhìn vào cây → **Hái táo** → màn hình kéo từng quả vào rổ | `apple` 1–12 (mỗi cây ngẫu nhiên) |

Mỗi khu có một tấm bảng in ảnh vật phẩm và tên nghề (Hái táo, Hái cà phê, Hái nho) nằm sẵn trong thư mục nghề, chép repo là có. Mỗi bụi/cây có thời gian chờ riêng (mặc định 5 phút). Server tự kiểm tra khoảng cách, thời gian hái, túi còn chỗ và không cho hai người hái cùng một chỗ.

---

**Hai người cùng làm, server tự cập nhật:** xem [HUONG_DAN_TU_DONG_CAP_NHAT.md](HUONG_DAN_TU_DONG_CAP_NHAT.md). Push lên `main` là server chính tự kéo code và chạy lại đúng nghề vừa sửa.

## Cần có sẵn

- Server Qbox (`qbx_core`), OneSync bật (mặc định của Qbox/txAdmin).
- `ox_lib`, `ox_target`, `ox_inventory` đang chạy.

## Cài đặt (5 bước)

### 1. Chép code vào server

Chép **cả repo** vào thư mục `resources` của server, đặt tên thư mục là `[jobs]`:

```
resources/
  [jobs]/
    [nong_nghiep]/
      hai_ca_phe/
      hai_nho/
      hai_tao/
```

Có Git thì chạy trong thư mục `resources`:

```
git clone https://github.com/elvisnguyenovno411/src-gta5.git "[jobs]"
```

### 2. Bật trong `server.cfg`

Thêm dòng này **sau** các dòng ensure của ox_lib, ox_target, ox_inventory và qbx:

```
ensure [jobs]
```

Muốn bật riêng từng nghề thì dùng `ensure hai_ca_phe`, `ensure hai_nho`, `ensure hai_tao`.

### 3. Thêm vật phẩm vào ox_inventory

Mở `resources/[ox]/ox_inventory/data/items.lua`, dán vào trong bảng `return { ... }`. Món nào file đã có thì bỏ qua (Qbox thường có sẵn `grape`):

```lua
    ['coffee_beans'] = {
        label = 'Coffee Beans',
        weight = 10,
        description = 'Hạt cà phê vừa hái',
    },

    ['apple'] = {
        label = 'Apple',
        weight = 100,
        description = 'Táo vừa hái',
    },

    ['grape'] = {
        label = 'Grape',
        weight = 10,
    },
```

### 4. Chép ảnh vật phẩm

Chép vào `resources/[ox]/ox_inventory/web/images/`:

| Lấy từ repo | Tên file trong ox_inventory |
|---|---|
| `[nong_nghiep]/hai_ca_phe/images/coffee_beans.png` | `coffee_beans.png` |
| `[nong_nghiep]/hai_tao/images/apple.png` | `apple.png` |

`grape.png` ox_inventory đã có sẵn.

### 5. Khởi động lại server

Khởi động lại **cả server** một lần để ox_inventory nhận vật phẩm mới.

Sau này khi server đang chạy mà cập nhật code nghề, gõ trong console txAdmin:

```
refresh
ensure hai_tao
```

`refresh` bắt buộc khi có **thêm hoặc xóa file**. Chỉ sửa nội dung file thì `ensure` là đủ.

## Kiểm tra sau khi cài

1. Console không có dòng đỏ `SCRIPT ERROR` của `hai_ca_phe`, `hai_nho`, `hai_tao`.
2. Ra vườn cạnh xưởng rượu, giữ Alt nhìn vào bụi/cây thấy chữ **Hái cà phê / Hái nho / Hái táo**.
3. Mỗi khu có bảng in ảnh vật phẩm và tên nghề.
4. Hái xong, mở túi thấy Coffee Beans / Grape / Apple.

Lỗi hay gặp:

- `attempt to get length of a nil value (field 'Bushes')`: chưa chạy `refresh` sau khi cập nhật. Chạy `refresh` rồi `ensure` lại.
- Vật phẩm không có ảnh hoặc hái xong báo túi đầy: chưa làm bước 3–4, hoặc chưa khởi động lại ox_inventory.
- Màn hình hái táo không hiện: chạy `refresh` rồi `ensure hai_tao`.

---

## Chỉnh sửa

Mỗi nghề chỉ cần sửa `config.lua` của nó, không cần đụng `client.lua`/`server.lua`.

| Muốn đổi | Sửa |
|---|---|
| Số vật phẩm mỗi lần hái (cà phê, nho) | `Config.Amount = { min = 2, max = 4 }` |
| Thời gian hái (cà phê, nho) | `Config.Duration` (mili giây) |
| Thời gian bụi/cây mọc lại | `Config.Cooldown` (giây) |
| Tỉ lệ cây táo ít / vừa / sai quả | `Config.Harvests` trong `hai_tao/config.lua` |
| Động tác nhân vật | `Config.Animation` |
| Bảng tên: chỗ dựng, hướng, vật thể, vùng dán ảnh | `Config.Sign` (`coords`, `models`, `face`). Bật `debug = true` rồi gõ `/hai_tao_bang <cao mép trên> <lệch trước/sau> <rộng> <cao>` để chỉnh ngay trong game |
| Hiện khung đỏ để soi vùng hái | `Config.Debug = true` (soi xong nhớ để lại `false`) |

### Thêm hoặc dời chỗ hái

- **Cà phê, nho** trồng theo hàng. Mỗi hàng là một dòng trong `Config.Rows`, gồm **bụi đầu** và **bụi cuối**:
  `{ vector4(x, y, z, hướng), vector4(x, y, z, hướng) },`
  Code tự rải bụi đều giữa hai đầu, cách nhau `Config.Spacing` mét (mặc định 2.5). Chỗ đất dốc mà khung chưa chạm tới bụi thì thêm `height = 8.0` vào hàng đó, khung sẽ kéo dài xuống dưới.
- Bụi lẻ không theo hàng: thêm vào `Config.Points`, mỗi bụi một dòng `vector4(x, y, z, hướng)`.
- **Táo**: mỗi cây một dòng `vector4(x, y, z, hướng)` trong `Config.Trees`.
- Lấy tọa độ: đứng sát bụi/cây, quay mặt vào nó rồi copy tọa độ dạng `x, y, z, hướng` (vector4) bằng công cụ copy tọa độ của server.

## Cấu trúc code

```
[nong_nghiep]/
  hai_ca_phe/            (hai_nho giống hệt, chỉ khác config.lua)
    fxmanifest.lua
    config.lua           cấu hình và tọa độ các hàng
    bushes.lua           rải bụi theo hàng (chạy cả client và server)
    client.lua           vùng ox_target, quay mặt vào bụi, thanh tiến trình
    server.lua           kiểm tra và phát vật phẩm
    bang_ten.lua         dựng bảng tên khu hái
    images/              ảnh vật phẩm (chép sang ox_inventory) và bang_ten.png
  hai_tao/
    fxmanifest.lua
    config.lua           cấu hình và tọa độ cây
    client.lua           vùng ox_target, mở/đóng màn hình kéo táo
    server.lua           quay số táo mỗi cây, kiểm tra, phát vật phẩm
    bang_ten.lua         dựng bảng tên khu hái
    web/                 màn hình kéo táo (HTML, CSS, JS)
    images/              ảnh vật phẩm (chép sang ox_inventory) và bang_ten.png
```

Luồng xử lý: client gọi `<tên nghề>:start` → server kiểm tra khoảng cách, thời gian chờ, chỗ trong túi → client chạy thanh tiến trình hoặc màn hình kéo táo → client gọi `<tên nghề>:finish` → server kiểm tra lại rồi mới phát vật phẩm.

Xem thử màn hình hái táo không cần vào game: chạy `python -m http.server` trong `[nong_nghiep]/hai_tao/web` rồi mở `http://localhost:8000`.

---

## Dành cho AI cài giúp

Làm đúng thứ tự, không đổi tên vật phẩm hay tên resource:

1. Đặt repo tại `resources/[jobs]` của server Qbox. Xác nhận `ox_lib`, `ox_target`, `ox_inventory`, `qbx_core` có trong `resources`.
2. Thêm `ensure [jobs]` vào `server.cfg`, sau các dòng ensure ox/qbx. Không thêm trùng nếu đã có.
3. Sao lưu `ox_inventory/data/items.lua`, rồi thêm `coffee_beans`, `apple` (và `grape` nếu chưa có) đúng như khối Lua ở bước 3. Giữ đúng cú pháp bảng Lua (dấu phẩy giữa các mục).
4. Chép `coffee_beans.png` và `apple.png` vào `ox_inventory/web/images/`.
5. Khởi động lại server, xác nhận console không có `SCRIPT ERROR` của ba resource.
6. Đổi số lượng, thời gian, tọa độ chỉ bằng `config.lua`.
