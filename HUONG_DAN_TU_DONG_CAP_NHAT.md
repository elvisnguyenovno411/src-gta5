# Tự động cập nhật server GTA5 khi push lên GitHub

Sau khi cài xong, ai trong hai người push code lên nhánh `main` thì khoảng 1–2 phút sau server chính tự có bản mới. Không cần ai mở máy server, không cần khởi động lại cả server, người chơi không bị văng.

## Cách nó chạy

1. Push lên `main`.
2. GitHub kiểm tra cú pháp mọi file `.lua`. File nào sai cú pháp thì **dừng ở đây**, server không bị đụng tới.
3. Chương trình nhỏ của GitHub cài trên máy server (gọi là *runner*) kéo code mới vào thư mục `resources\[jobs]`.
4. Resource `tu_cap_nhat` trong server chạy `refresh` rồi `ensure` **đúng những nghề vừa sửa**. Nghề nào bị xóa khỏi repo thì được `stop`.
5. Nghề nào không bật lên được thì runner **tự quay về bản cũ**, bật lại bản cũ, rồi báo đỏ trên GitHub (GitHub gửi email cho người vừa push).

Những file liên quan trong repo:

| File | Việc |
|---|---|
| `.github/workflows/tu_dong_cap_nhat.yml` | Khi nào chạy, kiểm tra cú pháp, gọi script trên máy server |
| `.github/scripts/cap_nhat_server.ps1` | Kéo code, tìm nghề vừa đổi, quay về bản cũ khi lỗi |
| `[he_thong]/tu_cap_nhat/` | Resource trong server nhận lệnh và chạy `refresh` / `ensure` |

---

## Phần A. Elvis (chủ repo) làm một lần

### A1. Mời bạn vào repo

GitHub → repo `src-gta5` → **Settings** → **Collaborators** → **Add people** → nhập tên GitHub của bạn. Bạn mở email (hoặc github.com/notifications) và bấm **Accept**.

### A2. Chuyển repo sang riêng tư (nên làm)

Repo đang để **Public**. Khi có runner trên máy server, người lạ có thể gửi pull request kèm lệnh chạy trên máy đó. Để an toàn:

**Settings** → **General** → kéo xuống **Danger Zone** → **Change visibility** → **Make private**.

Nếu vẫn muốn để công khai: **Settings** → **Actions** → **General** → mục *Approval for running fork pull request workflows* chọn **Require approval for all external contributors**, và không bao giờ bấm duyệt pull request của người lạ.

### A3. Tạo mã đăng ký runner (làm lúc bạn sẵn sàng cài ở Phần B5)

**Settings** → **Actions** → **Runners** → **New self-hosted runner** → chọn **Windows**, **x64**. Trang này hiện sẵn các lệnh, trong đó có một mã `--token ...`. Chỉ chủ repo thấy trang này, nên Elvis copy **phần Download** và **mã token** gửi riêng cho bạn. Mã chỉ dùng để đăng ký, **hết hạn sau 1 giờ**.

### A4. Bật tự động (làm sau khi Phần B xong)

**Settings** → **Secrets and variables** → **Actions** → tab **Variables** → **New repository variable**:

- Name: `TU_DONG_CAP_NHAT`
- Value: `bat`

Khi chưa có biến này, GitHub chỉ kiểm tra cú pháp, không đụng tới server. Muốn tạm tắt tự động thì sửa giá trị thành `tat`.

---

## Phần B. Chủ server làm một lần trên máy server (khoảng 20 phút)

### B1. Cài Git

Tải **Git for Windows** ở https://git-scm.com/download/win, cài, bấm **Next** đến hết (để mặc định).

### B2. Đưa thư mục nghề về dạng bản sao của GitHub

1. Tắt server trong txAdmin (**Stop**).
2. Mở thư mục `resources` của server. Nếu đã có thư mục `[jobs]`, đổi tên thành `[jobs]_cu` (giữ lại để phòng khi cần).
3. Bấm vào thanh địa chỉ của cửa sổ thư mục `resources`, gõ `powershell`, Enter. Trong cửa sổ hiện ra, gõ:

   ```
   git clone https://github.com/elvisnguyenovno411/src-gta5.git "[jobs]"
   ```

   Nếu hiện cửa sổ đăng nhập GitHub thì đăng nhập bằng tài khoản đã được mời ở A1.
4. Nếu trong `[jobs]_cu` có nghề **không có** trên GitHub, chép nghề đó sang `[jobs]` hoặc nhờ Elvis đưa lên repo. Không sửa tay file trong `[jobs]` nữa: mọi thay đổi đi qua GitHub.

### B3. Sửa `server.cfg`

Mở `server.cfg` (trong thư mục `txData\...base\`), kiểm tra có dòng `ensure [jobs]` nằm **sau** các dòng ensure của ox_lib, ox_target, ox_inventory, qbx. Rồi thêm 3 dòng cho phép resource `tu_cap_nhat` chạy lệnh:

```
add_ace resource.tu_cap_nhat command.refresh allow
add_ace resource.tu_cap_nhat command.ensure allow
add_ace resource.tu_cap_nhat command.stop allow
```

Vật phẩm `coffee_beans`, `apple` trong ox_inventory làm theo `README.md` nếu server chưa có.

Bật server lại trong txAdmin. Trong console **không** được có dòng `[tu_cap_nhat] Thieu quyen`. Nếu có, xem lại 3 dòng trên.

### B4. Lấy đường dẫn thư mục nghề

Mở thư mục `resources\[jobs]`, bấm vào thanh địa chỉ, copy đường dẫn. Ví dụ:

```
D:\FXServer\txData\Qbox.base\resources\[jobs]
```

### B5. Cài runner

1. Tạo thư mục `C:\actions-runner` (để ở ổ C, **không** để trong OneDrive, Desktop hay Documents).
2. Mở PowerShell trong thư mục đó (gõ `powershell` vào thanh địa chỉ như B2).
3. Dán **các lệnh phần Download** Elvis gửi (tải và giải nén runner).
4. Đăng ký runner, thay `MA_TOKEN` bằng mã Elvis gửi:

   ```
   .\config.cmd --url https://github.com/elvisnguyenovno411/src-gta5 --token MA_TOKEN --name may-server --labels gta-server --unattended
   ```

   Thấy `Settings Saved` là được.
5. Mở Notepad, gõ một dòng (thay bằng đường dẫn ở B4):

   ```
   GTA_JOBS_DIR=D:\FXServer\txData\Qbox.base\resources\[jobs]
   ```

   **File** → **Save As** → vào `C:\actions-runner` → *Save as type* chọn **All files** → tên file `.env` → **Save**.
6. Cho runner tự chạy mỗi khi bật máy: bấm **Win + R**, gõ `shell:startup`, Enter. Trong thư mục hiện ra, chuột phải → **New** → **Shortcut** → chọn `C:\actions-runner\run.cmd` → **Finish**.
7. Chạy runner ngay: nhấp đúp `C:\actions-runner\run.cmd`. Cửa sổ đen hiện `Listening for Jobs`. **Đừng tắt cửa sổ này** (thu nhỏ thì được).

Runner phải chạy bằng **cùng tài khoản Windows** đang chạy txAdmin, để có quyền ghi vào thư mục server. Cách shortcut ở bước 6 đảm bảo điều đó.

### B6. Kiểm tra

- GitHub → **Settings** → **Actions** → **Runners**: thấy `may-server` màu xanh, chữ **Idle**.
- Báo Elvis làm bước A4.

---

## Phần C. Thử lần đầu

1. Elvis sửa một dòng chú thích trong `[nong_nghiep]/hai_tao/config.lua`, push lên `main`.
2. Mở repo trên GitHub → tab **Actions** → thấy lần chạy *Tu dong cap nhat server*, hai bước **Kiem tra cu phap Lua** và **Cap nhat server chinh** đều có dấu tích xanh.
3. Console txAdmin hiện:

   ```
   [tu_cap_nhat] ensure hai_tao
   [tu_cap_nhat] Xong 1 resource
   ```

---

## Phần D. Hai người làm việc hằng ngày

1. **Trước khi bắt đầu sửa:** `git pull` để lấy phần người kia đã làm.
2. **Mỗi người một nghề.** Mỗi nghề là một thư mục riêng (ví dụ `[nong_nghiep]/hai_tao`). Hai người không sửa cùng một nghề cùng lúc thì gần như không bao giờ đụng nhau.
3. **Thử trên server test của mình trước.** Lên `main` là lên server thật.
4. **Push lên `main`.** 1–2 phút sau server chính có bản mới. Xem tab **Actions**: xanh là đã lên, đỏ là có lỗi (bấm vào để đọc dòng lỗi). Lỗi thì GitHub tự gửi email cho người push.
5. **Push bị từ chối** (`rejected`, `fetch first`): người kia vừa push trước. Chạy `git pull` rồi push lại. Nếu báo `CONFLICT`: mở file bị báo, giữ phần đúng, xóa các dòng `<<<<<<<`, `=======`, `>>>>>>>`, rồi commit và push.
6. **Muốn quay lại bản trước:** `git revert MA_COMMIT` rồi push. Server tự chạy lại bản cũ. (Trên GitHub Desktop: chuột phải commit → *Revert changes in commit*.)

## Phần E. Những việc vẫn làm tay

Tự động chỉ lo code trong thư mục `[jobs]`. Những việc sau chủ server vẫn làm tay rồi khởi động lại server:

- Thêm vật phẩm vào `ox_inventory` (`items.lua`, ảnh trong `web/images`).
- Sửa `server.cfg` hoặc resource nằm ngoài `[jobs]`.
- Sửa chính resource `tu_cap_nhat` (GitHub sẽ báo vàng nhắc việc này).

Cũng cần biết:

- Lỗi khi đang chơi (`SCRIPT ERROR` trong console) không làm nghề tắt, nên runner **không** tự quay về bản cũ với loại lỗi này. Vì vậy luôn thử trên server test trước khi push.
- Khi một nghề được chạy lại, người đang hái dở nghề đó phải hái lại.

## Phần F. Sự cố thường gặp

| GitHub báo | Nghĩa là | Làm gì |
|---|---|---|
| *Waiting for a runner to pick up this job* | Máy server tắt hoặc cửa sổ `run.cmd` bị đóng | Bật máy hoặc mở lại `run.cmd`. Việc chờ sẽ tự chạy (GitHub giữ tối đa 24 giờ). Quá hạn cũng không sao: lần push sau kéo luôn mọi thay đổi bị lỡ, hoặc vào tab **Actions** → **Tu dong cap nhat server** → **Run workflow**. |
| *co file bi sua tay* | Có người sửa thẳng file trên máy server | Chủ server mở PowerShell trong `[jobs]`, gõ `git status` xem file nào. Sao lưu nếu cần, rồi `git checkout -- .` và bấm **Re-run jobs** trên GitHub. |
| *Server khong tra loi* (vàng) | Server đang tắt hoặc `tu_cap_nhat` chưa chạy | Code đã được kéo về. Bật server là có bản mới. |
| *Chua dat GTA_JOBS_DIR* | Thiếu file `.env` ở B5 | Làm lại B5 bước 5, rồi tắt và mở lại `run.cmd`. |
| *Nghe khong bat duoc ... da quay ve ban cu* | Nghề mới bị lỗi khi bật (thường do `fxmanifest.lua` hoặc thiếu resource phụ thuộc) | Server đang chạy bản cũ. Sửa lỗi, thử trên server test, push lại. |
| Lỗi đỏ ở bước *Kiem tra cu phap Lua* | Sai cú pháp Lua | Bấm vào xem file và dòng bị lỗi, sửa rồi push lại. Server không bị ảnh hưởng. |

## Phần G. Dự phòng khi runner hỏng

Ai có quyền vào máy server hoặc txAdmin vẫn cập nhật được bằng tay:

1. Mở PowerShell trong `resources\[jobs]`, gõ `git pull`.
2. Trong console txAdmin gõ `refresh` rồi `ensure TEN_NGHE` (ví dụ `ensure hai_tao`). Hoặc bấm **Restart** server.

## Bảo mật

- Không ghi mật khẩu, token hay mã vào file trong repo.
- Mã đăng ký runner chỉ dùng một lần và hết hạn sau 1 giờ.
- Khi kéo code, runner dùng mã tạm GitHub cấp riêng cho mỗi lần chạy, tự hết hạn khi chạy xong, không lưu xuống máy.
