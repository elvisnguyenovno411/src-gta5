# GTA 5 — Quy trình làm việc cho ChatGPT, Claude và Codex

**Thư mục gốc duy nhất của dự án**

```text
C:\Users\Elvis\OneDrive\Documents\Vibecode\Source-GTA5
```

Đặt bản dùng chung của tài liệu tại `Source-GTA5/gta5.md`. Mọi thư mục dự án nằm dưới `Source-GTA5`. Cả ChatGPT, Claude và Codex dùng cùng thư mục này để đọc tài liệu, thực hiện công việc và bàn giao. Mở công cụ có quyền truy cập dự án tại thư mục gốc. Khi công cụ chỉ đọc được bản đính kèm, kiểm tra với người dùng nếu chưa rõ bản đó có phải bản mới nhất.

## 1. Luật bắt buộc

1. **Đọc lại `gta5.md` từ file thật khi bắt đầu, khi nhận bàn giao và ngay trước mỗi lần báo cho người dùng**, kể cả cập nhật tiến độ, câu hỏi, báo lỗi, báo bị chặn và báo hoàn tất. Sau khi cập nhật file, mở lại bản vừa lưu trước khi gửi báo cáo. Nếu mất quyền đọc, báo rõ rằng lần đọc bắt buộc đang bị chặn và nêu đường dẫn cần mở.
2. **Mỗi lần báo cáo đều ghi dòng `GitHub: …`**. Phải nêu bản thay đổi đang báo đã push lên GitHub chưa. Xác minh đúng repo, nhánh và remote nếu có. Dùng mẫu ở mục 5.
3. **Claude và Codex kiểm tra chéo.** Claude làm thì Codex kiểm tra và chạy test. Codex làm thì Claude kiểm tra và chạy test. Agent thực hiện có thể tự kiểm trước khi bàn giao, sau đó agent còn lại phải kiểm tra đúng bản sửa mới nhất.
4. **Tiếp tục sửa và kiểm tra lại khi còn lỗi trong phạm vi yêu cầu.** Chỉ báo sẵn sàng cho người dùng test khi vòng kiểm tra chéo cuối cùng đã đạt và các kiểm tra cần thiết đều chạy thành công. Khi có việc bị chặn, báo trạng thái và phần đang chờ.
5. **Bảo toàn phần việc đang có.** Kiểm tra các thay đổi cục bộ trước khi chỉnh sửa. Mỗi phần việc có một agent chỉnh sửa tại một thời điểm. Giữ file gốc, save, asset và dữ liệu server cần bảo toàn. Chỉ ghi đè dữ liệu quan trọng khi đã có quyền và có cách khôi phục.
6. **Push theo yêu cầu hoặc quyền đã cấp.** Việc phải báo trạng thái GitHub không tự tạo quyền push, publish hay deploy. Ghi nhận đúng các thay đổi còn cục bộ. Giữ mật khẩu, token, khóa và thông tin đăng nhập ngoài tài liệu, repo và log.
7. **Mỗi cơ chế có file riêng.** Gom các nghề và hoạt động liên quan theo nhóm dưới `Source-GTA5`. Xem cách đặt thư mục và tên file ở mục 7.

## 2. Phân công

| Người hoặc công cụ | Vai trò |
|---|---|
| Người dùng | Đưa yêu cầu, chỉ định Claude hoặc Codex làm, tự test sau khi hai agent kiểm tra xong, rồi báo lỗi hoặc xác nhận kết quả. |
| Claude | Thực hiện việc được giao. Khi Codex thực hiện, review thay đổi và chạy lại test độc lập. |
| Codex | Thực hiện việc được giao. Khi Claude thực hiện, review thay đổi và chạy lại test độc lập. |
| ChatGPT | Đọc và giữ ngữ cảnh chung khi hỗ trợ. Có thể giúp làm rõ yêu cầu, tổng hợp tiến độ và chuẩn bị bàn giao. Lượt kiểm tra chéo của Claude hoặc Codex do chính agent đó thực hiện. |

## 3. Quy trình từ yêu cầu đến khi người dùng test

1. **Nhận yêu cầu.** Đọc `gta5.md` và hướng dẫn trong dự án. Ghi mục tiêu, tiêu chí hoàn thành và người thực hiện. Kiểm tra đúng đường dẫn, phiên bản, môi trường và nhánh nếu có.
2. **Thực hiện.** Agent được giao kiểm tra hiện trạng, sửa đúng phạm vi và tự chạy các kiểm tra liên quan. Ghi file đã đổi, cách chạy lại, kết quả, lỗi còn thấy và bản cụ thể cần review.
3. **Chuyển sang kiểm tra chéo ngay khi xong.** Nếu môi trường cho phép gọi agent còn lại, tự gửi bàn giao và chờ kết quả. Nếu hai công cụ không kết nối trực tiếp, lưu bàn giao trong file này và ghi **Đang chờ Claude/Codex review**. Khi agent còn lại mở dự án, đọc file và tiếp tục ngay từ bản bàn giao. Ghi rõ cần người dùng mở phiên bên kia nếu đó là bước duy nhất còn thiếu.
4. **Review và test độc lập.** Agent kiểm tra đọc yêu cầu, xem diff và chạy lại test trên đúng bản cần review. Nếu có lỗi, ghi cách tái hiện, kết quả mong đợi, kết quả thực tế và file liên quan nếu xác định được. Với sửa lỗi, chạy lại tình huống từng bị lỗi và các kiểm tra liên quan.
5. **Lặp lại khi còn lỗi.** Agent thực hiện sửa theo kết quả review, tự kiểm và cập nhật bàn giao. Agent còn lại review và test bản mới. Nếu agent review trực tiếp sửa code, agent kia kiểm tra lại phần vừa sửa. Tiếp tục cho tới khi vòng cuối đạt hoặc có trở ngại cần báo.
6. **Báo sẵn sàng để người dùng test.** Chỉ gửi trạng thái này sau khi lượt kiểm tra chéo cuối cùng đạt. Ghi ai làm, ai kiểm tra, kết quả, cách người dùng test và trạng thái GitHub. Dùng trạng thái **Chờ người dùng test** đến khi có phản hồi.
7. **Xử lý phản hồi của người dùng.** Nếu có lỗi mới, cập nhật cách tái hiện và môi trường người dùng test, mở lại việc và lặp từ bước sửa đến kiểm tra chéo. Nếu người dùng xác nhận đạt, ghi kết quả và đóng việc.

## 4. Ngữ cảnh phải giữ qua mọi phiên

| Mục | Nội dung cần lưu |
|---|---|
| Yêu cầu hiện tại | Mục tiêu, ưu tiên, tiêu chí nghiệm thu, giới hạn và thay đổi yêu cầu mới nhất. |
| Môi trường | Đường dẫn, loại dự án, bản GTA 5, công cụ và phiên bản, lệnh chạy/test, repo, nhánh và remote nếu có. Chỉ điền thông tin đã xác nhận. |
| Bản đang làm | Agent làm, agent kiểm tra, file đã đổi và commit nếu có. Nếu còn sửa cục bộ, ghi rõ để agent sau kiểm tra đúng diff. |
| Lỗi và kết quả thử | Cách tái hiện, điều mong đợi, điều quan sát được, lệnh test, kết quả, lý do nếu chưa chạy được và log đã lọc thông tin nhạy cảm. |
| Quyết định và dữ liệu | Yêu cầu đã chốt, lý do còn ảnh hưởng đến bước sau và vị trí backup nếu đã tạo. |
| Trạng thái và bước kế tiếp | Vòng kiểm tra hiện tại, trạng thái GitHub, phản hồi test của người dùng nếu có, người tiếp nhận và hành động đầu tiên cần làm. |

Cập nhật mục 6 sau mỗi lần bàn giao, sửa lỗi, có kết quả kiểm tra chéo, push hoặc nhận phản hồi từ người dùng. Nếu có tài liệu phụ, ghi đường dẫn tương đối từ `Source-GTA5`.

## 5. Mẫu báo cáo bắt buộc

Đọc lại `gta5.md` ngay trước khi gửi. Giữ nội dung ngắn và chỉ ghi kết quả đã xác minh.

```text
Trạng thái: [Đang làm / Chờ kiểm tra chéo / Đang sửa lỗi / Bị chặn / Chờ người dùng test / Đã nghiệm thu]
Thực hiện: [Claude hoặc Codex, việc đã làm]
Kiểm tra chéo: [Ai kiểm tra, bản đã kiểm, test đã chạy và kết quả hoặc lý do đang chờ]
GitHub: [Đã push / Chưa push / Chưa xác minh / Chưa có repo hoặc remote đã xác nhận]
Bước tiếp theo: [Ai làm gì, hoặc cách người dùng test]
```

Ghi **Đã push** khi đã xác minh bản thay đổi đang báo có trên đúng nhánh GitHub. Kèm tên nhánh và commit nếu có. Nếu commit cũ đã lên GitHub nhưng còn thay đổi cục bộ hoặc commit mới chưa lên, ghi **Chưa push bản hiện tại**. Nếu không kiểm tra được remote, ghi **Chưa xác minh** và lý do.

## 6. Hồ sơ và bàn giao hiện tại

- **Thư mục tài liệu** — `C:\Users\Elvis\OneDrive\Documents\Vibecode\Source-GTA5` (bản `gta5.md` gốc). Bản sao giống hệt nằm ở gốc repo để Codex đọc qua Git; khi sửa thì sửa cả hai.
- **Thư mục code nghề (git working copy)** — `C:\Users\Elvis\OneDrive\Documents\Sever Test GTA5\txData\Qbox_10718A.base\resources\[jobs]`. Mỗi nghề là một resource riêng, gom theo nhóm (`[nong_nghiep]`, `[chan_nuoi]`…).
- **Mục tiêu và loại dự án** — Server FiveM nền Qbox + txAdmin. Viết nghề bằng Lua, dùng ox_lib, ox_inventory, ox_target.
- **Repo GitHub** — [elvisnguyenovno411/src-gta5](https://github.com/elvisnguyenovno411/src-gta5), remote `origin`.
- **Nhánh làm việc** — `main`.
- **server.cfg** — Đã thêm `ensure [jobs]` sau `ensure [assets]` (2026-12-02). Bản trước khi sửa: `server.cfg.pre-jobs.bak` cùng thư mục.
- **Yêu cầu đã chốt** — Dùng chung thư mục và tài liệu. Claude và Codex thay nhau kiểm tra, sửa và kiểm tra lại. Đọc lại file trước mỗi lần báo cáo và luôn kèm trạng thái GitHub. Mỗi cơ chế có file riêng và các nghề liên quan dùng chung thư mục. Người dùng cho phép commit và push lên GitHub sau mỗi lần sửa.
- **Việc hiện tại** — Claude làm 2 nghề hái: `[jobs]/[nong_nghiep]/hai_nho` (item `grape`, vườn bên phải xưởng rượu) và `[jobs]/[nong_nghiep]/hai_ca_phe` (item mới `coffee_beans`, vườn bên trái). Bụi sinh từ `Config.Rows` (bụi đầu, bụi cuối mỗi hàng, chia đều theo `Config.Spacing` = 2,5 m, file `bushes.lua`) và `Config.Points` (bụi lẻ). Cà phê 18 hàng = 389 bụi (ngồi xổm hái lá). Nho 13 hàng = 377 bụi; hàng 3–6, 12, 13 dùng khung cao 8 m nới xuống dưới, dài 2,4 m. Người dùng đã duyệt vị trí khung cả hai vườn, khung debug đã tắt. Ngoài repo đã sửa: `[ox]/ox_inventory/data/items.lua` thêm `coffee_beans` (sao lưu `items.lua.pre-coffee_beans.bak`) và ảnh `[ox]/ox_inventory/web/images/coffee_beans.png`.
- **Hái táo** — `[jobs]/[nong_nghiep]/hai_tao`: ox_target trên 19 cây (`Config.Trees`, vector4) mở NUI kéo táo vào rổ (`web/`: `scene.js` vẽ cây và rổ, `app.js` kéo thả, ảnh `apple_photo.png` đã tách nền). Mỗi cây quay ngẫu nhiên mùa ít 1–3 / vừa 4–7 / sai quả 8–12 (`Config.Harvests`), giữ tới khi hái xong. Server cấp đúng số táo, kiểm khoảng cách, thời gian tối thiểu, cooldown cây. Item mới `apple` trong ox_inventory (sao lưu `items.lua.pre-apple.bak`). Đã thử NUI trong trình duyệt (kéo đủ, thả trượt, Esc, nút X). Sau này 3 nghề sẽ cần item rổ mới hái được — chưa làm.
- **Bảng tên** — Mỗi nghề có `bang_ten.lua` + `images/bang_ten.png` (ảnh item + tên nghề). Dựng vật thể `tr_prop_tr_planning_board_01a` cố định hướng, dán ảnh phủ mặt bảng bằng DrawSpritePoly cả hai mặt. Tọa độ: táo -1753.93, 2006.89 hướng 349.2 (đã xoay 180 theo yêu cầu); cà phê -1753.98, 1980.21; nho -1740.07, 1976.41. `debug = true` cho lệnh `/<resource>_bang` chỉnh vùng ảnh. Người dùng đã thấy bảng trong game (bản trước); bản dán ảnh chưa thử.
- **README** — `README.md` ở gốc repo hướng dẫn cài cho người khác hoặc AI: chép `[jobs]`, `ensure [jobs]`, thêm item và ảnh vào ox_inventory, `refresh`, chỉnh `config.lua`.
- **Tự động cập nhật server chính (2026-12-04)** — Claude làm, đã đưa lên `main`; script đã thử 11 tình huống trên Windows PowerShell 5.1 (đạt): workflow `.github/workflows/tu_dong_cap_nhat.yml` (kiểm cú pháp Lua bằng `luac5.4 -p` trên máy GitHub, rồi job trên self-hosted runner nhãn `gta-server` ở máy server chính, chỉ chạy khi biến repo `TU_DONG_CAP_NHAT = bat`), script `.github/scripts/cap_nhat_server.ps1` (fast-forward `[jobs]` theo `GTA_JOBS_DIR` trong `.env` của runner, tìm resource vừa đổi, tự quay về bản cũ khi nghề không bật được), resource `[he_thong]/tu_cap_nhat` (đọc `hang_doi.txt`, chạy `refresh` + `ensure`/`stop`, cần 3 dòng `add_ace resource.tu_cap_nhat command.*`). Hướng dẫn: `HUONG_DAN_TU_DONG_CAP_NHAT.md`. Chờ Codex review; chủ server chưa cài runner.
- **Kiểm tra chéo dự án** — Đang chờ Codex review `hai_nho`, `hai_ca_phe`, `hai_tao`. Máy không có trình kiểm cú pháp Lua; cà phê và nho người dùng đã thử trong game, hái táo chờ người dùng thử. Cần kiểm: cú pháp Lua, luồng ox_target → progressCircle → server cấp item, chặn hái khi xa/đang chờ/túi đầy/hủy giữa chừng.
- **GitHub** — Xem commit mới nhất trên `main`.
- **Bước tiếp theo** — Codex review cả 3 nghề (bản mới nhất trên `main`); người dùng thử hái táo trong game (`refresh` rồi `ensure hai_tao`).

## 7. Tổ chức thư mục nghề và file cơ chế

- Mỗi cơ chế có một file nguồn riêng với tên mô tả rõ việc nó làm. Dùng đuôi `.lua` khi phần đó viết bằng Lua. Dùng đuôi tương ứng với ngôn ngữ thực tế nếu dự án dùng công nghệ khác.
- Gom các nghề hoặc hoạt động cùng lĩnh vực vào một thư mục cấp nhóm dưới `Source-GTA5`. Các hoạt động trồng trọt và thu hoạch vào `nong_nghiep/`. Các hoạt động chăm sóc và lấy sản phẩm từ vật nuôi vào `chan_nuoi/`. Giữ file của từng cơ chế bên trong nhóm tương ứng.
- Nghề có nghiệp vụ riêng, chẳng hạn nhà hàng, có thể có thư mục riêng khi cần. Trước khi thêm nghề mới, kiểm tra xem đã có nhóm phù hợp chưa. Nếu dự án đã dùng `nong_trai/` cho trồng trọt, dùng lại thư mục đó. Mỗi nhóm chỉ có một thư mục đại diện.
- Khi thêm hoặc chuyển file cơ chế, cập nhật cấu hình nạp file, manifest hoặc import nếu có, rồi kiểm tra cơ chế vẫn chạy qua điểm vào thông thường. Ghi vị trí mới trong bàn giao. Giữ nguyên cấu trúc nạp bắt buộc của dự án.

### Ví dụ khi các cơ chế dùng Lua

| Nhóm | File tương đối từ `Source-GTA5` | Cơ chế |
|---|---|---|
| Nhà hàng | `nha_hang/nha_hang.lua` | Cơ chế nhà hàng |
| Nông nghiệp | `nong_nghiep/trong_ca_phe.lua` | Trồng cà phê |
| Nông nghiệp | `nong_nghiep/hai_thanh_long.lua` | Hái thanh long |
| Chăn nuôi | `chan_nuoi/vat_sua_bo.lua` | Vắt sữa bò |
| Chăn nuôi | `chan_nuoi/cho_lon_an.lua` | Cho lợn ăn |
| Chăn nuôi | `chan_nuoi/cho_ga_an.lua` | Cho gà ăn |
